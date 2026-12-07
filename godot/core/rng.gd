extends Node
## The one game RNG. Every random choice in gameplay goes through here, so a run can be replayed
## from its seed. No randf() / randi() anywhere else in game code.

var seed_value := 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	reseed(int(Time.get_unix_time_from_system()))


func reseed(value: int) -> void:
	seed_value = value
	_rng.seed = value
	YotesLog.info("Seed %d" % value, "Rng")


func randf() -> float:
	return _rng.randf()


func randf_range(from: float, to: float) -> float:
	return _rng.randf_range(from, to)


func randi_range(from: int, to: int) -> int:
	return _rng.randi_range(from, to)


## True with probability [param chance] (0 to 1).
func chance(probability: float) -> bool:
	return _rng.randf() < probability


func sign() -> float:
	return 1.0 if _rng.randf() < 0.5 else -1.0
