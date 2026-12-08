extends Node

## Development-only offscreen UI capture at the exact reference resolution.
## Usage:
##   .tools/godot/godot --path . res://tests/capture_scene.tscn -- --demo --tab=life --out=/tmp/ui.png


func _ready() -> void:
	var width := 720
	var height := 1280
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--width="):
			width = int(str(arg).substr(8))
		if str(arg).begins_with("--height="):
			height = int(str(arg).substr(9))
	var viewport := SubViewport.new()
	viewport.size = Vector2i(width, height)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.transparent_bg = false
	add_child(viewport)
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var instance := main_scene.instantiate()
	viewport.add_child(instance)
	await get_tree().create_timer(1.2).timeout
	if OS.get_cmdline_user_args().has("--debug-ui") and instance.has_method("_debug_sizes"):
		instance._debug_sizes()
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--scroll="):
			var s := int(str(arg).substr(9))
			if instance.get("_scroll") != null:
				instance._scroll.set_deferred("scroll_vertical", s)
	await get_tree().create_timer(0.2).timeout
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	var out := "/tmp/ui_capture.png"
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--out="):
			out = str(arg).substr(6)
	image.save_png(out)
	print("CAPTURED " + out + " " + str(image.get_size()))
	get_tree().quit()
