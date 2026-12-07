@tool
extends Node
## Loads every game data resource at boot and looks them up by id.

const ENEMY_FOLDER := "res://data/enemies/"
const UPGRADE_FOLDER := "res://data/upgrades/"
const STAGE_FOLDER := "res://data/stages/"
const BOSS_FOLDER := "res://data/bosses/"

var _enemies: Dictionary[StringName, EnemyData] = {}
var _upgrades: Dictionary[Enums.Pickup, UpgradeData] = {}
var _stages: Array[StageData] = []
var _bosses: Dictionary[StringName, BossData] = {}


func _ready() -> void:
	load_all()


func load_all() -> void:
	_enemies.clear()
	_upgrades.clear()
	_stages.clear()
	_bosses.clear()
	for resource in _load_folder(ENEMY_FOLDER):
		var enemy: EnemyData = resource
		_enemies[enemy.id] = enemy
	for resource in _load_folder(UPGRADE_FOLDER):
		var upgrade: UpgradeData = resource
		_upgrades[upgrade.kind] = upgrade
	for resource in _load_folder(STAGE_FOLDER):
		var stage: StageData = resource
		_stages.append(stage)
	_stages.sort_custom(func(a: StageData, b: StageData) -> bool: return a.number < b.number)
	for resource in _load_folder(BOSS_FOLDER):
		var boss: BossData = resource
		_bosses[boss.id] = boss


func enemy(id: StringName) -> EnemyData:
	assert(_enemies.has(id), "No enemy %s" % id)
	return _enemies[id]


func enemies() -> Array[EnemyData]:
	return _enemies.values()


func upgrade(kind: Enums.Pickup) -> UpgradeData:
	assert(_upgrades.has(kind), "No upgrade %s" % kind)
	return _upgrades[kind]


func upgrades() -> Array[UpgradeData]:
	return _upgrades.values()


## Stage by number, 1 to stage_count().
func stage(number: int) -> StageData:
	assert(number >= 1 and number <= _stages.size(), "No stage %d" % number)
	return _stages[number - 1]


func stage_count() -> int:
	return _stages.size()


func boss(id: StringName) -> BossData:
	assert(_bosses.has(id), "No boss %s" % id)
	return _bosses[id]


func bosses() -> Array[BossData]:
	return _bosses.values()


func _load_folder(folder: String) -> Array[Resource]:
	var resources: Array[Resource] = []
	for file in ResourceLoader.list_directory(folder):
		if not file.ends_with(".tres"):
			continue
		var resource := load(folder + file)
		if resource == null:
			YotesLog.error("Couldn't load %s" % (folder + file), "GameData")
			continue
		resources.append(resource)
	return resources
