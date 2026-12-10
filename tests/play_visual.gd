extends Node

## Visual interactive play harness: renders the REAL scenes/main.tscn into a 720x1600
## SubViewport, executes real taps/scrolls/navs on a persistent player save, and saves
## the resulting PNG screenshot so truly blind players experience the real phone UI.

var _buttons: Array = []


func _ready() -> void:
	var game: Node = get_node_or_null("/root/Game")
	if game == null:
		print("FATAL: no Game autoload")
		get_tree().quit(1)
		return
	if game.save_manager == null:
		game._ready()

	var out_path := "/tmp/life_players/screen.png"
	var cmds: Array[String] = []
	var fresh := false
	for raw in OS.get_cmdline_user_args():
		var arg := str(raw)
		if arg.begins_with("--out="):
			out_path = arg.substr(6)
		elif arg == "fresh":
			fresh = true
		else:
			cmds.append(arg)

	if fresh:
		game.reset_all_progress()

	var viewport := SubViewport.new()
	viewport.size = Vector2i(720, 1600)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.transparent_bg = false
	add_child(viewport)

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main: Control = main_scene.instantiate()
	viewport.add_child(main)
	await _settle()

	if game.has_save() and not fresh:
		main._on_continue_pressed()
		await _settle()
		if main._modal_open:
			var close_btn_text := _find_welcome_back(main)
			if not close_btn_text.is_empty():
				await _tap(main, close_btn_text)

	var away_minutes := 0
	for c in cmds:
		var parts := c.strip_edges().split(" ", false, 1)
		if parts.is_empty():
			continue
		var verb := str(parts[0]).to_lower()
		var arg := str(parts[1]) if parts.size() > 1 else ""
		match verb:
			"view":
				pass
			"tap":
				await _tap(main, arg)
			"nav":
				var tab_key := arg.to_lower()
				if main._nav_buttons.has(tab_key):
					var nb: Button = main._nav_buttons[tab_key]
					if nb.is_visible_in_tree() and not nb.disabled:
						nb.emit_signal("pressed")
						await _settle()
			"scroll":
				var sc: ScrollContainer = main._active_modal_scroll if main._modal_open else main._scroll
				if sc != null:
					sc.scroll_vertical = maxi(0, sc.scroll_vertical + int(arg))
					await _settle()
			"away":
				away_minutes = int(arg)

	await get_tree().create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	image.save_png(out_path)
	print("SCREEN_SAVED " + out_path)

	if game.session_active and game.state != null:
		if away_minutes > 0:
			game.state.clock()["last_tick_unix"] = int(game.state.clock().get("last_tick_unix", 0)) - away_minutes * 60
			game.save_manager.save_state(game.state)
		else:
			game.save_now()
	get_tree().quit(0)


func _settle() -> void:
	for i in 5:
		await get_tree().process_frame


func _tap(main: Control, needle: String) -> void:
	_buttons = []
	var scope := _scope(main)
	var nodes: Array = [scope]
	if main._shell_root != null and main._shell_root.visible and not main._modal_open and main._creation_layer == null:
		if main._dock_day_btn != null and is_instance_valid(main._dock_day_btn):
			nodes.append(main._dock_day_btn.get_parent())
		if main._header_panel != null and is_instance_valid(main._header_panel):
			nodes.append(main._header_panel)
	for n in nodes:
		_gather(n)
	var lower := needle.to_lower()
	for b in _buttons:
		var t := _btn_text(b).to_lower()
		if t.find(lower) != -1 and not b.disabled:
			b.emit_signal("pressed")
			print("TAPPED " + _btn_text(b))
			await _settle()
			return
	print("TAP_MISS " + needle)


func _scope(main: Control) -> Node:
	if main._modal_open:
		return main._overlay_layer
	if main._creation_layer != null and is_instance_valid(main._creation_layer):
		return main._creation_layer
	if main._shell_root != null and main._shell_root.visible:
		return main._content
	if main._title_layer != null and is_instance_valid(main._title_layer) and main._title_layer.visible:
		return main._title_layer
	return main


func _gather(node: Node) -> void:
	if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
		return
	if node is Control and not node.is_visible_in_tree():
		return
	if node is Button:
		_buttons.append(node)
		return
	for c in node.get_children():
		_gather(c)


func _btn_text(b: Button) -> String:
	var parts: Array[String] = []
	if not b.text.is_empty():
		parts.append(b.text)
	for t in _texts(b):
		parts.append(t)
	if parts.is_empty() and b.get_parent() != null:
		for t in _texts(b.get_parent()):
			parts.append(t)
	return " ".join(parts).replace("\n", " ").strip_edges()


func _find_welcome_back(main: Control) -> String:
	var texts := _texts(main._overlay_layer)
	for t in texts:
		if t.to_lower().find("welcome back") != -1:
			return "Leave in Vault"
	return ""


func _texts(node: Node) -> Array[String]:
	var out: Array[String] = []
	if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
		return out
	if node is Label and not node.text.is_empty():
		out.append(node.text)
	elif node is RichTextLabel and not node.text.is_empty():
		out.append(node.get_parsed_text() if node.has_method("get_parsed_text") else node.text)
	for c in node.get_children():
		out.append_array(_texts(c))
	return out
