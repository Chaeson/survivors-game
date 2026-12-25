extends Translation
## English for a game written in Korean. Controls translate their text on their own, so the
## game keeps writing Korean; this turns each finished line into English when the language
## is English. A line is looked up whole, then as a pattern, then piece by piece.
const English = preload("res://scripts/lang_english.gd")
const AUTO := "auto"
const CHOICES := [AUTO, "ko", "en"]
const CHOICE_NAMES := {AUTO: "자동", "ko": "한국어", "en": "English"}

static var active: Translation
## Korean lines that reached the screen without an English version, for the tests.
static var misses := {}
var patterns: Array = []
var cache := {}
var hangul := RegEx.create_from_string("[가-힣]")
var separators := [RegEx.create_from_string("\\s+·\\s+"), RegEx.create_from_string("\\s+/(\\s+|$)")]
var specifier := RegEx.create_from_string("%0?\\d*[ds]")


## Switches the whole game to `choice`: "ko", "en", or "auto" to follow the device.
static func apply(choice: String) -> void:
	var locale := choice
	if not locale in ["ko", "en"]:
		locale = "ko" if OS.get_locale_language() == "ko" else "en"
	if active != null:
		TranslationServer.remove_translation(active)
		active = null
	if locale == "en":
		active = new()
		active.locale = "en"
		TranslationServer.add_translation(active)
	TranslationServer.set_locale(locale)


func _init() -> void:
	for source in English.LINES:
		# A bare "%s" would match every line.
		if specifier.search(source) != null and specifier.sub(source, "").strip_edges() != "":
			patterns.append(_pattern(source, English.LINES[source]))
	# Longer patterns are more specific, so they are tried first.
	patterns.sort_custom(func(a, b): return a.size > b.size)


func _pattern(source: String, english: String) -> Dictionary:
	var body := ""
	var last := 0
	for found in specifier.search_all(source):
		body += _escape(source.substr(last, found.get_start() - last))
		body += "(.+?)" if found.get_string().ends_with("s") else "(-?[\\d,]+)"
		last = found.get_end()
	body += _escape(source.substr(last))
	return {"match": RegEx.create_from_string("^" + body + "$"), "english": english, "size": source.length()}


static func _escape(text: String) -> String:
	var result := ""
	for letter in text:
		result += ("\\" + letter) if letter in "\\.^$*+?()[]{}|" else letter
	return result


func _get_message(source: StringName, _context: StringName) -> StringName:
	var text := String(source)
	if hangul.search(text) == null:
		return source
	if not cache.has(text):
		var lines := PackedStringArray()
		for line in text.split("\n"):
			lines.append(_line(line))
		cache[text] = "\n".join(lines)
	return StringName(cache[text])


## One line: whole, else its pieces around " · ", else those pieces around " / ".
## The separators and their spacing are kept as written.
func _line(line: String, level := 0) -> String:
	var core := line.strip_edges()
	if core.is_empty() or hangul.search(core) == null:
		return line
	var whole := _piece(core)
	if not whole.is_empty():
		return line.replace(core, whole)
	if level >= separators.size():
		misses[core] = true
		return line
	var result := ""
	var last := 0
	for found in separators[level].search_all(line):
		result += _line(line.substr(last, found.get_start() - last), level + 1) + found.get_string()
		last = found.get_end()
	return result + _line(line.substr(last), level + 1)


## Exact line, or a pattern whose captured names are translated in turn. "" when unknown.
func _piece(text: String) -> String:
	if English.LINES.has(text) and specifier.search(text) == null:
		return English.LINES[text]
	for pattern in patterns:
		var found: RegExMatch = pattern.match.search(text)
		if found == null:
			continue
		var english: String = pattern.english
		for index in range(1, found.get_group_count() + 1):
			var value := found.get_string(index)
			if hangul.search(value) != null:
				value = _line(value)
			var spot := specifier.search(english)
			english = english.substr(0, spot.get_start()) + value + english.substr(spot.get_end())
		return english
	return ""
