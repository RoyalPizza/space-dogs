extends SceneTree
## Data check: every game data resource loads, every path and id it names resolves, every wave
## layout is valid, and every translation key used by data or code exists.
## Run: godot_console --headless --path godot -s res://tools/launch.gd -- res://tests/data/data_check.gd
##   [--allow-missing]  boss scenes and intro cutscenes that don't exist yet are KNOWN, not FAIL.

const REPORT := preload("res://tests/common/test_report.gd")
const TEXT_FOLDER := "res://text/"
const MUSIC_FOLDER := "res://audio/music/"
const CODE_FOLDERS: PackedStringArray = ["res://boot", "res://core", "res://game", "res://entities", "res://ui", "res://cutscenes"]
const EXPECTED_STAGES := 5
const EMPTY_SLOT := "."

var _report := REPORT.new("data_check")
var _keys: Dictionary[String, bool] = {}
var _is_missing_allowed := false


func _initialize() -> void:
	_is_missing_allowed = OS.get_cmdline_user_args().slice(1).has("--allow-missing")
	_load_keys()
	_check_enemies()
	_check_upgrades()
	_check_bosses()
	_check_stages()
	_check_code_keys()
	_report.write()
	quit(0 if _report.is_ok() else 1)


func _check_enemies() -> void:
	var enemies := GameData.enemies()
	_report.check("enemies loaded", enemies.size() >= StageDirector.LAYOUT_IDS.size() + 1,
			"%d enemy files" % enemies.size())
	for enemy in enemies:
		var label := "enemy %s" % enemy.id
		_report.check(label + " id set", not String(enemy.id).is_empty())
		_report.check(label + " stats", enemy.hp > 0 and enemy.points > 0 and enemy.radius > 0.0,
				"hp %d points %d radius %.1f" % [enemy.hp, enemy.points, enemy.radius])
		_report.check(label + " scene exists", ResourceLoader.exists(enemy.scene_path), enemy.scene_path)
	for id: StringName in StageDirector.LAYOUT_IDS.values():
		_report.check("layout id %s has data" % id, _has_enemy(id))
	_report.check("hairball_mine has data", _has_enemy(&"hairball_mine"))


func _check_upgrades() -> void:
	for key: String in Enums.Pickup.keys():
		var kind: Enums.Pickup = Enums.Pickup[key]
		var found := false
		for upgrade in GameData.upgrades():
			if upgrade.kind == kind:
				found = true
				_report.check("upgrade %s drop weight" % key, upgrade.drop_weight > 0.0)
		_report.check("upgrade %s has data" % key, found)


func _check_bosses() -> void:
	for boss in GameData.bosses():
		var label := "boss %s" % boss.id
		_report.check(label + " stats", boss.hp > 0 and boss.points > 0)
		_check_key(label + " name", boss.name_key)
		_check_key(label + " pilot", boss.pilot_key)
		_report.check(label + " portrait exists", ResourceLoader.exists(boss.portrait_path), boss.portrait_path)
		_check_maybe_missing(label + " scene exists", boss.scene_path)
		_check_maybe_missing(label + " intro cutscene exists", boss.intro_path)


func _check_stages() -> void:
	_report.check("stage count", GameData.stage_count() == EXPECTED_STAGES,
			"%d stages" % GameData.stage_count())
	for number in range(1, GameData.stage_count() + 1):
		var stage := GameData.stage(number)
		var label := "stage %d" % number
		_report.check(label + " number", stage.number == number, "has %d" % stage.number)
		_check_key(label + " name", stage.name_key)
		_check_key(label + " intro", stage.intro_key)
		_report.check(label + " backdrop exists", ResourceLoader.exists(stage.backdrop_path), stage.backdrop_path)
		_report.check(label + " music exists", ResourceLoader.exists(MUSIC_FOLDER + stage.music + ".wav"),
				String(stage.music))
		_report.check(label + " boss exists", GameData.bosses().any(
				func(boss: BossData) -> bool: return boss.id == stage.boss_id), String(stage.boss_id))
		_report.check(label + " has waves", not stage.waves.is_empty())
		_report.check(label + " difficulty", stage.dive_interval > 0.0 and stage.aggression > 0.0)
		for w in stage.waves.size():
			_check_wave("%s wave %d" % [label, w + 1], stage.waves[w])


func _check_wave(label: String, wave: WaveData) -> void:
	if wave == null:
		_report.check(label + " loads", false)
		return
	var count := 0
	for row in wave.layout.size():
		var line := wave.layout[row]
		_report.check("%s row %d width" % [label, row + 1], line.length() <= Formation.COLUMNS,
				"%d columns" % line.length())
		for column in line.length():
			var char := line[column]
			if char == EMPTY_SLOT:
				continue
			if StageDirector.LAYOUT_IDS.has(char):
				count += 1
			else:
				_report.check("%s char '%s'" % [label, char], false, "row %d column %d" % [row + 1, column + 1])
	_report.check(label + " has enemies", count > 0 or wave.mines > 0, "%d enemies" % count)


func _check_code_keys() -> void:
	var pattern := RegEx.create_from_string(r'(?<![A-Za-z_])tr\("([^"]+)"\)')
	for folder in CODE_FOLDERS:
		for path in _gd_files(folder):
			var text := FileAccess.get_file_as_string(path)
			for found in pattern.search_all(text):
				_check_key("code key in %s" % path.get_file(), found.get_string(1))


func _check_key(label: String, key: String) -> void:
	_report.check(label + " key '%s'" % key, _keys.has(key), "missing from text/*.csv")


func _check_maybe_missing(label: String, path: String) -> void:
	if ResourceLoader.exists(path):
		_report.check(label, true)
	elif _is_missing_allowed:
		_report.add_known("%s: not built yet (%s)" % [label, path])
	else:
		_report.check(label, false, path)


func _load_keys() -> void:
	for file in DirAccess.get_files_at(TEXT_FOLDER):
		if not file.ends_with(".csv"):
			continue
		var csv := FileAccess.open(TEXT_FOLDER + file, FileAccess.READ)
		if csv == null:
			_report.check("read %s" % file, false)
			continue
		csv.get_csv_line()
		while not csv.eof_reached():
			var row := csv.get_csv_line()
			if row.size() > 0 and not row[0].is_empty():
				_keys[row[0]] = true
	_report.note("%d translation keys" % _keys.size())


func _gd_files(folder: String) -> PackedStringArray:
	var files := PackedStringArray()
	var dir := DirAccess.open(folder)
	if dir == null:
		return files
	for file in dir.get_files():
		if file.ends_with(".gd"):
			files.append(folder.path_join(file))
	for sub in dir.get_directories():
		files.append_array(_gd_files(folder.path_join(sub)))
	return files


func _has_enemy(id: StringName) -> bool:
	for enemy in GameData.enemies():
		if enemy.id == id:
			return true
	return false
