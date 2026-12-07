extends RefCounted
## Collects test checks and writes build/test_results/<stamp>/<name>.md + .json.
## FAIL lines fail the run; KNOWN lines are reported but don't.

const RESULTS_FOLDER := "res://../build/test_results"

var name := ""
var passed := 0
var failures := PackedStringArray()
var known := PackedStringArray()
var notes := PackedStringArray()
var _lines := PackedStringArray()


func _init(test_name: String) -> void:
	name = test_name


func check(label: String, is_ok: bool, detail: String = "") -> bool:
	if is_ok:
		passed += 1
		_lines.append("- PASS %s" % label)
	else:
		var line := label if detail.is_empty() else "%s: %s" % [label, detail]
		failures.append(line)
		_lines.append("- FAIL %s" % line)
		YotesLog.info("FAIL %s" % line, name)
	return is_ok


## A finding we know about and accept for now (content still being built).
func add_known(text: String) -> void:
	known.append(text)
	_lines.append("- KNOWN %s" % text)


func note(text: String) -> void:
	notes.append(text)


func is_ok() -> bool:
	return failures.is_empty()


## Writes the report. Returns the folder it went to.
func write(extra: Dictionary = {}) -> String:
	var stamp := Time.get_datetime_string_from_system().replace(":", "-")
	var folder := ProjectSettings.globalize_path("res://").path_join("../build/test_results").simplify_path()
	folder = folder.path_join(stamp)
	DirAccess.make_dir_recursive_absolute(folder)

	var md := PackedStringArray()
	md.append("# %s: %s" % [name, "PASS" if is_ok() else "FAIL"])
	md.append("")
	md.append("%d passed, %d failed, %d known" % [passed, failures.size(), known.size()])
	md.append("")
	for line in notes:
		md.append("> %s" % line)
	if not notes.is_empty():
		md.append("")
	md.append_array(_lines)
	var md_file := FileAccess.open(folder.path_join(name + ".md"), FileAccess.WRITE)
	if md_file != null:
		md_file.store_string("\n".join(md) + "\n")

	var data := {
		"name": name,
		"ok": is_ok(),
		"passed": passed,
		"failures": failures,
		"known": known,
		"notes": notes,
	}
	data.merge(extra)
	var json_file := FileAccess.open(folder.path_join(name + ".json"), FileAccess.WRITE)
	if json_file != null:
		json_file.store_string(JSON.stringify(data, "  "))

	var summary := "%s: %s (%d passed, %d failed, %d known) -> %s" % [
		name, "PASS" if is_ok() else "FAIL", passed, failures.size(), known.size(), folder,
	]
	YotesLog.info(summary, "Tests")
	return folder
