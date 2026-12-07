@echo off
rem Starts Space Dogs. Expects Godot 4.7 at C:\Godot\godot.exe.
set GODOT=C:\Godot\godot.exe
rem A fresh clone has no import cache yet: build it once first.
if not exist "%~dp0godot\.godot\imported" "%GODOT%" --headless --path "%~dp0godot" --import
start "" "%GODOT%" --path "%~dp0godot"
