class_name UpgradeData
extends Resource
## One pickup. One .tres per pickup in res://data/upgrades/.

@export var id := &""
@export var kind := Enums.Pickup.HOT_DOG_CANNON
## Seconds the upgrade lasts. 0 = instant or until used up.
@export var duration := 15.0
## Relative chance to be picked when an enemy drops something.
@export var drop_weight := 1.0
## HP healed, bombs given, etc., depending on the kind.
@export var amount := 0.0
