extends SceneTree

## Text play harness: drives the REAL main scene (real Buttons, real scroll containers,
## real modals) one command-batch per process and prints a faithful text rendering of what
## a player would see. State persists through the normal save file (per-player XDG dir).
## Usage: tools/play.sh <player_id> "tap Work Shift" "nav career" "scroll 600" "view"
## Commands: view | tap <text or #n> | nav <life|career|business|relationships>
##           scroll <px> | name <text> | away <minutes> | fresh (delete save)

var _buttons: Array = []
var _log: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var game: Node = root.get_node_or_null("/root/Game")
	if game == null:
		print("FATAL: no Game autoload")
		quit(1)
		return
	if game.save_manager == null:
		game._ready()
	var cmds: Array = OS.get_cmdline_user_args()
	if cmds.has("fresh") or (cmds.size() > 0 and str(cmds[0]) == "fresh"):
		game.reset_all_progress()
		cmds = cmds.filter(func(c): return str(c) != "fresh")
	var scene: PackedScene = load("res://scenes/main.tscn")
	var main: Control = scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	if game.has_save():
		main._on_continue_pressed()
		await process_frame
		await process_frame
	var away_minutes := 0
	for c in cmds:
		var parts := str(c).strip_edges().split(" ", false, 1)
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
				if main._nav_buttons.has(arg):
					main._nav_buttons[arg].emit_signal("pressed")
					await _settle()
				else:
					_log.append("(no such tab '%s')" % arg)
			"scroll":
				var sc: ScrollContainer = main._active_modal_scroll if main._modal_open else main._scroll
				if sc != null:
					sc.scroll_vertical = maxi(0, sc.scroll_vertical + int(arg))
					await _settle()
					_log.append("(scrolled to %d)" % sc.scroll_vertical)
			"name":
				if main._creation_name_edit != null and is_instance_valid(main._creation_name_edit):
					main._creation_name_edit.text = arg
					_log.append("(typed name '%s')" % arg)
			"away":
				away_minutes = int(arg)
			_:
				_log.append("(unknown command '%s')" % verb)
	await _settle()
	_render(main, game)
	if game.session_active and game.state != null:
		if away_minutes > 0:
			var backdated := int(game.state.clock().get("last_tick_unix", game.now_unix())) - away_minutes * 60
			game.state.clock()["last_tick_unix"] = backdated
			print("(player closes the app and comes back in %d minutes)" % away_minutes)
			game.save_manager.save(game.state, backdated)
		else:
			game.save_now()
	quit(0)


func _settle() -> void:
	for i in 4:
		await process_frame


func _tap(main: Control, needle: String) -> void:
	_collect_buttons(main)
	var target: Button = null
	if needle.begins_with("#"):
		var idx := int(needle.substr(1)) - 1
		if idx >= 0 and idx < _buttons.size():
			target = _buttons[idx]
	else:
		var lower := needle.to_lower()
		for b in _buttons:
			if _btn_text(b).to_lower().find(lower) != -1:
				target = b
				break
	if target == null:
		_log.append("(nothing on screen matches '%s')" % needle)
		return
	if target.disabled:
		_log.append("(that button is greyed out: %s)" % _btn_text(target))
		return
	var label := _btn_text(target)
	target.emit_signal("pressed")
	_log.append("(tapped: %s)" % label)
	await _settle()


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


func _collect_buttons(main: Control) -> void:
	_buttons = []
	var nodes: Array = [_scope(main)]
	if main._shell_root != null and main._shell_root.visible and not main._modal_open and main._creation_layer == null:
		if main._dock_day_btn != null:
			nodes.append(main._dock_day_btn.get_parent())
	for n in nodes:
		_gather_buttons(n)


func _gather_buttons(node: Node) -> void:
	if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
		return
	if node is Control and not node.is_visible_in_tree():
		return
	if node is Button:
		_buttons.append(node)
		return
	for c in node.get_children():
		_gather_buttons(c)


func _btn_text(b: Button) -> String:
	var parts: Array[String] = []
	if not b.text.is_empty():
		parts.append(b.text)
	for t in _texts(b):
		parts.append(t)
	return " ".join(parts).replace("\n", " ").strip_edges()


func _texts(node: Node) -> Array[String]:
	var out: Array[String] = []
	if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
		return out
	if node is Control and not node.is_visible_in_tree() and node.get_parent() != null:
		return out
	if node is Label and not node.text.is_empty():
		out.append(node.text)
	elif node is RichTextLabel and not node.text.is_empty():
		out.append(node.get_parsed_text() if node.has_method("get_parsed_text") else node.text)
	for c in node.get_children():
		out.append_array(_texts(c))
	return out


func _render(main: Control, game: Node) -> void:
	print("=========== SCREEN ===========")
	for l in _log:
		print(l)
	if game.session_active and game.state != null:
		var hud := "HUD: "
		if main._header_cash != null and is_instance_valid(main._header_cash):
			var age_txt: String = str(main._header_age.text) if (main._header_age != null and is_instance_valid(main._header_age)) else ("Age %s · Day %d" % [game.get_age_string(), game.get_life_days() + 1])
			var en_txt: String = str(main._header_energy_label.text) if (main._header_energy_label != null and is_instance_valid(main._header_energy_label)) else "?"
			hud += "Cash %s | %s | Energy %s" % [str(main._header_cash.text), age_txt, en_txt]
		print(hud)
	var view_h: float = root.get_visible_rect().size.y
	var scope := _scope(main)
	var tab := str(main._active_tab) if scope == main._content else ""
	if tab != "":
		print("[tab: %s]" % tab)
	_buttons = []
	var counter := [0]
	var fold_state := [false]
	_walk(scope, view_h, counter, fold_state, scope == main._content)
	if scope == main._content and main._dock_day_btn != null:
		print("---- bottom bar (always visible) ----")
		_walk(main._dock_day_btn.get_parent(), view_h, counter, fold_state, false)
	var toasts: Array[String] = _texts(main._toast_box)
	if not toasts.is_empty():
		print("TOASTS: " + " | ".join(toasts))
	var fx: Array[String] = _texts(main._fx_layer)
	if not fx.is_empty():
		print("FLOATING: " + " | ".join(fx))
	print("=========== END ===========")


func _walk(node: Node, view_h: float, counter: Array, fold_state: Array, use_fold: bool) -> void:
	if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
		return
	if node is Control and not node.is_visible_in_tree():
		return
	if use_folds(node, use_fold) and node is Control and not fold_state[0]:
		if node.get_global_rect().position.y > view_h - 190.0 and (node is Button or node is Label or node is RichTextLabel):
			fold_state[0] = true
			print("   ~~~~~ below the fold: you must SCROLL to see what follows ~~~~~")
	if node is Button:
		counter[0] += 1
		_buttons.append(node)
		print("  [#%d] %s%s" % [counter[0], _btn_text(node), "  (greyed out)" if node.disabled else ""])
		return
	if node is ProgressBar:
		print("      (bar %d/%d)" % [int(node.value), int(node.max_value)])
		return
	if node is Label and not node.text.is_empty():
		print("  " + node.text)
	elif node is RichTextLabel and not node.text.is_empty():
		print("  " + (node.get_parsed_text() if node.has_method("get_parsed_text") else node.text))
	for c in node.get_children():
		_walk(c, view_h, counter, fold_state, use_fold)


func use_folds(_node: Node, flag: bool) -> bool:
	return flag
