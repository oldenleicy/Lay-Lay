package com.oldenleicy.laylay.voice;

import android.app.Activity;
import android.util.Log;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;

import java.util.HashSet;
import java.util.Set;

// Skeleton for a Godot 4 Android plugin that bridges Vosk offline speech recognition.
// To complete: add Vosk initialization, microphone capture, and model loading from assets.
public class LayLayVoicePlugin extends GodotPlugin {
    private static final String TAG = "LayLayVoice";
    private final Activity activity;

    public LayLayVoicePlugin(Godot godot) {
        super(godot);
        this.activity = godot.getActivity();
    }

    @Override
    public String getPluginName() {
        return "LayLayVoice";
    }

    @Override
    public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> signals = new HashSet<>();
        signals.add(new SignalInfo("on_final_result", String.class));
        signals.add(new SignalInfo("on_partial_result", String.class));
        signals.add(new SignalInfo("on_error", String.class));
        signals.add(new SignalInfo("on_ready"));
        return signals;
    }

    @UsedByGodot
    public void startListening(String language, String modelPath) {
        Log.i(TAG, "startListening called. language=" + language + " modelPath=" + modelPath);
        // TODO: initialize Vosk model and start SpeechService
        // emitSignal("on_ready");
        // emitSignal("on_partial_result", "...");
        // emitSignal("on_final_result", "lay lay pula");
        emitSignal("on_error", "Plugin Vosk ainda não compilado neste APK. Use o campo de texto.");
    }

    @UsedByGodot
    public void stopListening() {
        Log.i(TAG, "stopListening called");
        // TODO: stop SpeechService
    }

    @UsedByGodot
    public boolean isListening() {
        return false;
    }
}
