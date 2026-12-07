@echo off
rem Opens the Space Dogs sound test: a button for every music track and sound effect.
set GODOT=C:\Godot\godot.exe
if not exist "%~dp0godot\.godot\imported" "%GODOT%" --headless --path "%~dp0godot" --import
start "" "%GODOT%" --path "%~dp0godot" res://tools/sound-test/sound_test.tscn
