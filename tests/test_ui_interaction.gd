extends SceneTree

## Headless UI integration & Android touch-scroll regression tests for LIFE.EXE.
## Run: .tools/godot/godot --headless --path . --script res://tests/test_ui_interaction.gd

var passed := 0
var failed := 0
var failures: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	print("== LIFE.EXE UI & touch-scroll tests ==")
	var game_node: GameService = root.get_node_or_null("/root/Game")
	_check(game_node != null, "Game autoload available")
	if game_node == null:
		_finish()
		return
	if game_node.save_manager == null:
		game_node._ready()

	var scene: PackedScene = load("res://scenes/main.tscn")
	_check(scene != null, "main.tscn loads cleanly")
	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	# 1. Start a new life and verify auto-save + preview
	game_node.content.balance["events"]["chance_bps"] = 0
	var res: Dictionary = game_node.new_life("Alex", "ordinary")
	_check(bool(res.get("ok", false)), "new_life succeeds")
	_check(game_node.has_save(), "auto-save writes immediately on new_life")
	var preview: Dictionary = game_node.get_save_preview()
	_check(str(preview.get("name", "")) == "Alex", "save preview exposes character name")
	_check(int(preview.get("day", 0)) >= 1, "save preview exposes day number")

	# 2. Show game shell and inspect all tabs for Android touch-scroll safety
	main._show_game_shell()
	await process_frame
	if main._modal_open:
		main._close_modal()
		await process_frame

	_check(main._scroll != null and main._scroll.scroll_deadzone >= 10, "main ScrollContainer sets scroll_deadzone >= 10")
	_check(main._dock_day_btn != null, "iconic center +DAY button is mounted in the 5-slot dock")
	var intro_res := game_node.resolve_intro_choice("gig")
	_check(bool(intro_res.get("ok", false)) and not intro_res.get("deltas", []).is_empty(), "3-click playable intro choice applies state and returns impact deltas")
	for tab_id in ["life", "career", "business", "wealth", "relationships"]:
		main._switch_tab(tab_id)
		await process_frame
		var blockers := _find_scroll_blockers(main._content)
		_check(blockers.is_empty(), "tab '%s' has zero touch-scroll MOUSE_FILTER_STOP blockers (found %d)" % [tab_id, blockers.size()])

	# Career Skills subtab
	main._switch_tab("career")
	main._career_subtab = "skills"
	main._refresh_tab()
	await process_frame
	var skill_blockers := _find_scroll_blockers(main._content)
	_check(skill_blockers.is_empty(), "career skills subtab has zero scroll blockers (found %d)" % skill_blockers.size())

	# 3. Check Modals (Settings, Help, Business HQ)
	for modal_name in ["settings", "help", "hq"]:
		match modal_name:
			"settings": main._open_settings()
			"help": main._show_help_modal()
			"hq": main._show_business_hq("freelance_agency")
		await process_frame
		_check(main._active_modal_scroll != null and main._active_modal_scroll.scroll_deadzone >= 10, "modal '%s' sets scroll_deadzone >= 10" % modal_name)
		var m_blockers := _find_scroll_blockers(main._active_modal_content)
		_check(m_blockers.is_empty(), "modal '%s' has zero scroll blockers (found %d)" % [modal_name, m_blockers.size()])
		main._close_modal()
		await process_frame

	# 4. Check Origin Creation scroll safety
	main._show_creation(false)
	await process_frame
	var creation_blockers := _find_scroll_blockers(main._creation_page)
	_check(creation_blockers.is_empty(), "creation page has zero scroll blockers (found %d)" % creation_blockers.size())
	main._close_creation()
	await process_frame

	# 5. End-to-end active gameplay loop (Side Hustle -> Next Day -> Take Job -> Work Shift)
	main._show_game_shell()
	if main._modal_open:
		main._close_modal()
	await process_frame

	var cash_before := int(game_node.state.run().get("cash_paise", 0))
	var en_before := int(game_node.state.run().get("energy_milli", 0))
	var hustle := game_node.perform_action("side_hustle")
	main._after_result(hustle, "cash")
	await process_frame
	_check(bool(hustle.get("ok", false)), "side_hustle succeeds")
	_check(int(game_node.state.run().get("cash_paise", 0)) > cash_before, "side_hustle increases cash")
	_check(int(game_node.state.run().get("energy_milli", 0)) < en_before, "side_hustle spends energy")

	var day_before := game_node.get_life_days()
	var en_low := int(game_node.state.run().get("energy_milli", 0))
	var next_d := game_node.next_day()
	main._after_result(next_d, "success")
	await process_frame
	_check(bool(next_d.get("ok", false)), "next_day succeeds")
	_check(game_node.get_life_days() == day_before + 1, "next_day advances day counter")
	_check(int(game_node.state.run().get("energy_milli", 0)) > en_low, "next_day restores energy")

	var job_res := game_node.take_job("service_barista")
	main._after_result(job_res, "success")
	await process_frame
	_check(bool(job_res.get("ok", false)), "new player can take Barista job immediately")
	var cash_pre_shift := int(game_node.state.run().get("cash_paise", 0))
	var shift_res := game_node.work_shift()
	main._after_result(shift_res, "cash")
	await process_frame
	_check(bool(shift_res.get("ok", false)), "work_shift succeeds after taking job")
	_check(int(game_node.state.run().get("cash_paise", 0)) > cash_pre_shift, "work_shift pays salary")

	# Clean up test save so repo/user dir stays clean
	game_node.reset_all_progress()
	main.queue_free()
	await process_frame
	_finish()


func _find_scroll_blockers(node: Node) -> Array[String]:
	var bad: Array[String] = []
	if node == null:
		return bad
	if node is Control:
		if node.mouse_filter == Control.MOUSE_FILTER_STOP:
			bad.append("%s (%s)" % [node.name, node.get_class()])
	for child in node.get_children():
		bad.append_array(_find_scroll_blockers(child))
	return bad


func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("  ok  " + message)
	else:
		failed += 1
		failures.append(message)
		print("  FAIL " + message)


func _finish() -> void:
	print("")
	if failed == 0:
		print("RESULT: PASS — %d UI checks passed" % passed)
	else:
		print("RESULT: FAIL — %d passed, %d failed" % [passed, failed])
		for f in failures:
			print("  FAILED: " + f)
	quit(0 if failed == 0 else 1)
