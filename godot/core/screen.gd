class_name Screen
extends Node2D
## Base for every top-level screen (menu, game, game over...). The boot scene shows one at a time
## and switches when it asks.

signal change_requested(screen: Enums.Screen)

## Set by the boot scene before the screen enters the tree.
var run: RunResult = null
