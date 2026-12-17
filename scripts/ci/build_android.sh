#!/usr/bin/env bash
# Compila o APK de debug do jogo Lay Lay (Godot 4.3) em um runner Linux (GitHub Actions).
# Uso: bash scripts/ci/build_android.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="${PROJECT_DIR:-$(cd "$SCRIPT_DIR/../.." && pwd)}"
GODOT_VERSION="${GODOT_VERSION:-4.3}"
GODOT_STATUS="${GODOT_STATUS:-stable}"
EXPORT_PRESET="${EXPORT_PRESET:-Android}"
APK_NAME="${APK_NAME:-LayLay-debug.apk}"
GODOT_BIN="${GODOT_BIN:-$HOME/godot/godot}"

log() { echo "==> $*"; }

# ---------------------------------------------------------------- Java 17
find_java17() {
	if [ -n "${JAVA_HOME_17_X64:-}" ] && [ -x "${JAVA_HOME_17_X64}/bin/java" ]; then
		echo "$JAVA_HOME_17_X64"; return 0
	fi
	for d in /usr/lib/jvm/*17*; do
		if [ -x "$d/bin/java" ]; then echo "$d"; return 0; fi
	done
	if [ -n "${JAVA_HOME:-}" ] && [ -x "${JAVA_HOME}/bin/java" ]; then
		echo "$JAVA_HOME"; return 0
	fi
	if command -v java >/dev/null 2>&1; then
		dirname "$(dirname "$(readlink -f "$(command -v java)")")"; return 0
	fi
	return 1
}

JAVA_HOME="$(find_java17)" || { echo "ERRO: Java 17 não encontrado."; exit 1; }
export JAVA_HOME
export PATH="$JAVA_HOME/bin:$PATH"
log "Java: $("$JAVA_HOME/bin/java" -version 2>&1 | head -1)"

# ---------------------------------------------------------------- Android SDK
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-/usr/local/lib/android/sdk}}"
export ANDROID_HOME="$ANDROID_SDK_ROOT"
SDKMANAGER="$(command -v sdkmanager || true)"
if [ -z "$SDKMANAGER" ] || [ ! -x "$SDKMANAGER" ]; then
	SDKMANAGER="$(find "$ANDROID_SDK_ROOT/cmdline-tools" -name sdkmanager -type f 2>/dev/null | head -1 || true)"
fi
if [ -z "$SDKMANAGER" ] || [ ! -x "$SDKMANAGER" ]; then
	echo "ERRO: sdkmanager não encontrado em $ANDROID_SDK_ROOT"; exit 1
fi
log "sdkmanager: $SDKMANAGER"
# "yes" recebe SIGPIPE quando o sdkmanager termina; desliga o pipefail nesse trecho.
set +o pipefail
yes | "$SDKMANAGER" --licenses >/dev/null 2>&1 || true
log "Instalando pacotes do Android SDK (platform 34 / build-tools 34)..."
yes | "$SDKMANAGER" --install "platform-tools" "platforms;android-34" "build-tools;34.0.0" >/dev/null
SDK_RC=$?
set -o pipefail
if [ "$SDK_RC" -ne 0 ]; then
	echo "ERRO: falha ao instalar pacotes do Android SDK (código $SDK_RC)."
	exit "$SDK_RC"
fi
ls "$ANDROID_SDK_ROOT/platforms" "$ANDROID_SDK_ROOT/build-tools"

# ---------------------------------------------------------------- Godot
GODOT_BASE="Godot_v${GODOT_VERSION}-${GODOT_STATUS}"
if [ ! -x "$GODOT_BIN" ]; then
	log "Baixando Godot ${GODOT_VERSION}..."
	mkdir -p "$(dirname "$GODOT_BIN")"
	curl -fsSL -o "$(dirname "$GODOT_BIN")/godot.zip" \
		"https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-${GODOT_STATUS}/${GODOT_BASE}_linux.x86_64.zip"
	unzip -q -o "$(dirname "$GODOT_BIN")/godot.zip" -d "$(dirname "$GODOT_BIN")"
	mv "$(dirname "$GODOT_BIN")/${GODOT_BASE}_linux.x86_64" "$GODOT_BIN"
	chmod +x "$GODOT_BIN"
	rm -f "$(dirname "$GODOT_BIN")/godot.zip"
fi
log "Godot: $("$GODOT_BIN" --version 2>&1 | tail -1)"

TPL_DIR="$HOME/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_STATUS}"
if [ ! -f "$TPL_DIR/android_debug.apk" ]; then
	log "Baixando templates de export do Godot..."
	mkdir -p "$TPL_DIR" "$HOME/godot/tpl"
	curl -fsSL -o "$HOME/godot/templates.tpz" \
		"https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-${GODOT_STATUS}/${GODOT_BASE}_export_templates.tpz"
	unzip -q -o "$HOME/godot/templates.tpz" \
		"templates/android_debug.apk" "templates/android_release.apk" "templates/version.txt" -d "$HOME/godot/tpl"
	cp "$HOME/godot/tpl/templates/"* "$TPL_DIR/"
	rm -rf "$HOME/godot/tpl" "$HOME/godot/templates.tpz"
fi
ls -la "$TPL_DIR"

# ---------------------------------------------------------------- Vosk PT model
if [ ! -d "$PROJECT_DIR/assets/vosk-model/pt" ]; then
	log "Baixando modelo Vosk PT (voz offline)..."
	mkdir -p "$PROJECT_DIR/assets/vosk-model"
	curl -fsSL -o /tmp/vosk-pt.zip "https://alphacephei.com/vosk/models/vosk-model-small-pt-0.3.zip"
	rm -rf /tmp/vosk-model-small-pt-0.3
	unzip -q -o /tmp/vosk-pt.zip -d /tmp
	rm -rf "$PROJECT_DIR/assets/vosk-model/pt"
	mv /tmp/vosk-model-small-pt-0.3 "$PROJECT_DIR/assets/vosk-model/pt"
	rm -f /tmp/vosk-pt.zip
fi

# ---------------------------------------------------------------- Keystore debug
KEYSTORE="${KEYSTORE:-$HOME/debug.keystore}"
if [ ! -f "$KEYSTORE" ]; then
	log "Criando keystore de debug..."
	keytool -genkeypair -v \
		-keystore "$KEYSTORE" \
		-storepass android \
		-alias androiddebugkey \
		-keypass android \
		-keyalg RSA -keysize 2048 -validity 10000 \
		-dname "CN=LayLay Debug,O=LayLay,C=BR" >/dev/null 2>&1
fi

# ---------------------------------------------------------------- Godot Android settings
log "Configurando editor settings do Godot..."
mkdir -p "$HOME/.config/godot"
cat > "$HOME/.config/godot/editor_settings-${GODOT_VERSION}.tres" <<TRES
[gd_resource type="EditorSettings" format=3]
[resource]
export/android/android_sdk_path = "$ANDROID_SDK_ROOT"
export/android/debug_keystore = "$KEYSTORE"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
export/android/java_sdk_path = "$JAVA_HOME"
TRES

# ---------------------------------------------------------------- Import + Export
cd "$PROJECT_DIR"
log "Importando o projeto..."
"$GODOT_BIN" --headless --import

log "Exportando APK de debug..."
mkdir -p build
"$GODOT_BIN" --headless --verbose --export-debug "$EXPORT_PRESET" "build/${APK_NAME}"
ls -lh build/
