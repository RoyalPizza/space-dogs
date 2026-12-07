extends SceneTree
## Renders an art page to a PNG so the art can be reviewed without opening the editor.
## Runs windowed (not headless) through launch.gd:
##   godot_console --path godot --resolution 1920x1080 -s res://tools/launch.gd --
##     res://tools/art_shot.gd <page .gd or .tscn> <out .png> [seconds]
## [seconds] is how long the page animates before the shot (default 0.5).

const DEFAULT_SECONDS := 0.5
const ENVIRONMENT: Environment = preload("res://art/neon_environment.tres")

var _out_path := ""
var _seconds_left := DEFAULT_SECONDS
var _is_done := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args().slice(1)
	if args.size() < 2:
		YotesLog.error("Usage: art_shot.gd <page> <out.png> [seconds]", "ArtShot")
		quit(1)
		return

	var page := _make_page(args[0])
	if page == null:
		quit(1)
		return

	_out_path = args[1]
	if args.size() > 2:
		_seconds_left = args[2].to_float()

	var world := WorldEnvironment.new()
	world.environment = ENVIRONMENT
	root.add_child(world)
	root.add_child(page)


func _process(delta: float) -> bool:
	if _is_done:
		return false

	_seconds_left -= delta
	if _seconds_left > 0.0:
		return false

	_is_done = true
	# With HDR 2D the viewport holds linear colour. Convert so the PNG looks like the screen.
	# Convert at float precision first, or dark gradients band.
	var image := root.get_texture().get_image()
	if image.get_format() == Image.FORMAT_RGBA8:
		image.linear_to_srgb()
	else:
		_linear_to_srgb_float(image)
	var error := image.save_png(_out_path)
	if error != OK:
		YotesLog.error("Couldn't save %s (%s)" % [_out_path, error_string(error)], "ArtShot")
		quit(1)
		return false

	YotesLog.info("Saved %s" % _out_path, "ArtShot")
	quit(0)
	return false


func _linear_to_srgb_float(image: Image) -> void:
	image.convert(Image.FORMAT_RGBAF)
	for y in image.get_height():
		for x in image.get_width():
			var color := image.get_pixel(x, y)
			image.set_pixel(x, y, color.clamp().linear_to_srgb())
	image.convert(Image.FORMAT_RGBA8)


func _make_page(path: String) -> Node:
	if not ResourceLoader.exists(path):
		YotesLog.error("No page at %s" % path, "ArtShot")
		return null

	if path.ends_with(".tscn"):
		var scene: PackedScene = load(path)
		return scene.instantiate()

	var script: Script = load(path)
	if script == null or not script.can_instantiate():
		YotesLog.error("Page script doesn't compile: %s" % path, "ArtShot")
		return null

	var node := Node2D.new()
	node.set_script(script)
	return node
