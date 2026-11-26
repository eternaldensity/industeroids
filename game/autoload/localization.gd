extends Node

# Runtime localization loader. Reads the CSV pipeline directly so the game can
# run without editor-imported .translation resources, then registers a
# Translation for each language and selects the OS language when available.

const DIR := "res://data/localization"
const LANGS := ["en", "de", "fr", "es", "pt", "ru", "zh", "ja", "ko"]

func _ready() -> void:
    for lang in LANGS:
        _load_language(lang)
    var os_lang := OS.get_locale_language()
    if LANGS.has(os_lang):
        TranslationServer.set_locale(os_lang)
    else:
        TranslationServer.set_locale("en")

func _load_language(lang: String) -> void:
    var path := "%s/%s.csv" % [DIR, lang]
    if not FileAccess.file_exists(path):
        return
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return
    var t := Translation.new()
    t.locale = lang
    var first := true
    while not file.eof_reached():
        var line := file.get_line()
        if first:
            first = false
            continue
        if line.strip_edges().is_empty():
            continue
        var parts := _split_csv(line)
        if parts.size() >= 2:
            t.add_message(parts[0], parts[1])
    file.close()
    TranslationServer.add_translation(t)

func _split_csv(line: String) -> PackedStringArray:
    var out := PackedStringArray()
    var cur := ""
    var quoted := false
    for i in range(line.length()):
        var ch := line[i]
        if ch == '"':
            quoted = not quoted
        elif ch == "," and not quoted:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    out.append(cur)
    return out
