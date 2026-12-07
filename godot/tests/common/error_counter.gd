extends Logger
## Counts errors and warnings logged anywhere in the engine while a test runs. Registered with
## OS.add_logger(). Called from any thread, so it locks.

## Messages containing any of these are expected and not counted (engine noise at exit).
const IGNORED: PackedStringArray = [
	"leaked at exit",
	"still in use at exit",
	"ObjectDB instances",
	"RID allocations",
]
const MAX_KEPT := 40

var errors := PackedStringArray()
var warnings := PackedStringArray()
var _mutex := Mutex.new()


func _log_error(
		function: String,
		file: String,
		line: int,
		code: String,
		rationale: String,
		_editor_notify: bool,
		error_type: int,
		_script_backtraces: Array[ScriptBacktrace],
) -> void:
	var text := rationale if not rationale.is_empty() else code
	for ignored in IGNORED:
		if text.contains(ignored):
			return
	var entry := "%s (%s:%d %s)" % [text, file, line, function]
	_mutex.lock()
	if error_type == ERROR_TYPE_WARNING:
		if warnings.size() < MAX_KEPT:
			warnings.append(entry)
	elif errors.size() < MAX_KEPT:
		errors.append(entry)
	_mutex.unlock()


func _log_message(_message: String, _is_error: bool) -> void:
	pass


func error_count() -> int:
	_mutex.lock()
	var count := errors.size()
	_mutex.unlock()
	return count


func snapshot_errors() -> PackedStringArray:
	_mutex.lock()
	var copy := errors.duplicate()
	_mutex.unlock()
	return copy


func snapshot_warnings() -> PackedStringArray:
	_mutex.lock()
	var copy := warnings.duplicate()
	_mutex.unlock()
	return copy
