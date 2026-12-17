extends RefCounted
class_name CommandRouter

const WAKE_VARIANTS := [
	"lay lay",
	"lei lei",
	"leyley",
	"ley ley",
	"lai lai",
	"laylay",
	"leilei"
]

static func normalize_text(text: String) -> String:
	var s := text.to_lower().strip_edges()
	# remove common punctuation
	for ch in [",", ".", "!", "?", ":", ";", "\"", "'", "(", ")", "[", "]", "-"]:
		s = s.replace(ch, " ")
	# normalize accents (Portuguese)
	var replacements := {
		"á": "a", "à": "a", "ã": "a", "â": "a", "ä": "a",
		"é": "e", "ê": "e", "è": "e", "ë": "e",
		"í": "i", "ì": "i", "î": "i", "ï": "i",
		"ó": "o", "ô": "o", "õ": "o", "ò": "o", "ö": "o",
		"ú": "u", "ù": "u", "û": "u", "ü": "u",
		"ç": "c"
	}
	for k in replacements.keys():
		s = s.replace(k, replacements[k])
	# collapse spaces
	while s.find("  ") != -1:
		s = s.replace("  ", " ")
	return s.strip_edges()

static func has_wake_word(normalized: String) -> bool:
	for w in WAKE_VARIANTS:
		if normalized == w or normalized.begins_with(w + " ") or normalized.find(" " + w + " ") != -1 or normalized.find(w) != -1:
			return true
	return false

static func strip_wake_word(normalized: String) -> String:
	var s := normalized
	for w in WAKE_VARIANTS:
		if s.begins_with(w + " "):
			s = s.substr(w.length()).strip_edges()
			return s
		if s == w:
			return ""
		# also remove if in middle/start loosely
		var idx := s.find(w)
		if idx != -1:
			var before := s.substr(0, idx).strip_edges()
			var after := s.substr(idx + w.length()).strip_edges()
			s = (before + " " + after).strip_edges()
			return s
	return s

static func parse(raw_text: String) -> Dictionary:
	var normalized := normalize_text(raw_text)
	var had_wake := has_wake_word(normalized)
	var command_text := strip_wake_word(normalized) if had_wake else normalized
	if command_text == "":
		# Just called her name
		return {
			"action": "greet",
			"raw": raw_text,
			"normalized": normalized,
			"command_text": command_text,
			"had_wake": had_wake,
			"known": true
		}

	var action := _match_action(command_text)
	return {
		"action": action,
		"raw": raw_text,
		"normalized": normalized,
		"command_text": command_text,
		"had_wake": had_wake,
		"known": action != "unknown"
	}

static func _contains_any(text: String, words: Array) -> bool:
	for w in words:
		if text.find(str(w)) != -1:
			return true
	return false

static func _match_action(text: String) -> String:
	# Order matters (more specific first)

	# go to court / bedroom
	if _contains_any(text, ["quadra", "basquete", "basket"]):
		if _contains_any(text, ["vai", "vamos", "ir", "leva", "quarto pra", "para a", "pra"]):
			return "go_court"
		# "lay lay quadra" / direct
		if _contains_any(text, ["vai", "vamos", "ir", "troca", "muda"]):
			return "go_court"
		# if mentions court explicitly as destination
		if text.find("quadra") != -1:
			return "go_court"

	if _contains_any(text, ["quarto"]):
		if _contains_any(text, ["vai", "vamos", "ir", "volta", "troca", "muda", "leva"]):
			return "go_bedroom"

	# dunk / enterrar (can include "pega na bola..." in same sentence)
	if _contains_any(text, ["dunk", "enterrada", "enterra", "enterrar", "cesta", "arremessa", "arremessar"]):
		# if it's "arremessa" alone without ball context, still dunk action in court/room
		return "dunk"

	# pick ball
	if _contains_any(text, ["bola"]):
		if _contains_any(text, ["pega", "pegue", "apanha", "apanhe", "pegar", "segura", "agarrar"]):
			return "pick_ball"
		# "bola" mentioned but no action verb - be helpful
		return "pick_ball"

	# jump
	if _contains_any(text, ["pula", "pule", "salta", "salte", "pular", "saltar", "pulo"]):
		return "jump"

	# dance
	if _contains_any(text, ["danca", "dance", "dancar", "rebola", "requebra"]):
		return "dance"

	# greet / chat
	if _contains_any(text, ["oi", "ola", "hello", "hey", "eai", "e ai", "bom dia", "boa tarde", "boa noite", "tudo bem", "como voce esta"]):
		return "greet"

	# fallback small talk
	if _contains_any(text, ["nome", "quem e voce"]):
		return "greet"

	return "unknown"
