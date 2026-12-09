extends SceneTree

## Interactive Live Playtest Simulator for LIFE.EXE
## Actually instantiates scenes/main.tscn, clicks real UI Buttons, scrolls real
## ScrollContainers, resolves live Events/Modals, and logs the full turn-by-turn
## player experience for 3 distinct player personas.

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var game_node: GameService = root.get_node_or_null("/root/Game")
	if game_node == null:
		print("FATAL: Game autoload missing")
		quit(1)
		return
	if game_node.save_manager == null:
		game_node._ready()

	var scene: PackedScene = load("res://scenes/main.tscn")
	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	print("============================================================")
	print("LIVE PLAYTEST 1: IMPATIENT SPEED-TAPPER (Launch -> Day 6 -> Collapse)")
	print("============================================================")
	await _play_impatient_tapper(main, game_node)

	print("\n============================================================")
	print("LIVE PLAYTEST 2: CURIOUS EXPLORER (All Tabs, Events, Dating, Breakup)")
	print("============================================================")
	await _play_curious_explorer(main, game_node)

	print("\n============================================================")
	print("LIVE PLAYTEST 3: TYCOON GRINDER (Day 1 -> Agency -> Upgrade -> Hire -> Legacy)")
	print("============================================================")
	await _play_tycoon_grinder(main, game_node)

	game_node.reset_all_progress()
	main.queue_free()
	await process_frame
	quit(0)


func _play_impatient_tapper(main: Control, game_node: GameService) -> void:
	game_node.reset_all_progress()
	game_node.content.balance["events"]["chance_bps"] = 4500
	# Tap "Begin a New Life" on Title Screen
	await _click_by_text(main, "Begin a New Life", "Title")
	await _click_by_text(main, "Begin Life", "Origin")
	print("  [After Begin Life] modal_open=%s kind=%s" % [main._modal_open, main._modal_kind])
	# Tap Day-1 Intro Choice: Take the Barista Job
	await _click_by_text(main, "Take the Barista Job", "Day1 Intro")
	_log_hud(main, game_node, "Landed on Life Tab (Day 1)")

	# Spam Work Shift 6 times without resting to see what happens!
	for i in 6:
		var clicked := await _click_by_text(main, "Work Shift", "Spam #%d" % (i + 1))
		if not clicked:
			print("  [STUCK?] Could not find Work Shift button!")
		await _resolve_any_event(main, 0)
		_log_hud(main, game_node, "After Work Shift #%d" % (i + 1))

	# Now tap + DAY 5 times without exercising to see decay, streaks, events, warnings
	for d in 5:
		await _click_by_text(main, "+ DAY", "Advance Day #%d" % (d + 1))
		await _resolve_any_event(main, 0)
		_log_hud(main, game_node, "Morning of Day %d" % (game_node.get_life_days() + 1))

	# Test Health Collapse Game Over by simulating neglected health
	game_node.state.run()["attributes"]["health"] = 1
	await _click_by_text(main, "+ DAY", "Low Health Day")
	await _resolve_any_event(main, 0)
	_log_hud(main, game_node, "After hitting 0 Health (ER Grace)")
	game_node.state.run()["attributes"]["health"] = 1
	await _click_by_text(main, "+ DAY", "Fatal Collapse Day")
	print("  [Game Over Check] is_life_over=%s modal_open=%s kind=%s" % [game_node.is_life_over(), main._modal_open, main._modal_kind])
	if main._modal_open and main._modal_kind == "gameover":
		var texts := _collect_texts(main._active_modal_content)
		print("  [Game Over Screen Text]: " + " | ".join(texts.slice(0, 8)))
		await _click_by_text(main, "Live Another Life", "Replay CTA")
		print("  [After Replay] creation_open=%s" % (main._creation_layer != null))


func _play_curious_explorer(main: Control, game_node: GameService) -> void:
	game_node.reset_all_progress()
	game_node.content.balance["events"]["chance_bps"] = 5000
	game_node.new_life("Riya", "struggling")
	main._show_game_shell()
	await process_frame
	await _click_by_text(main, "Grab the Freelance Gig", "Day1 Gig")
	_log_hud(main, game_node, "Explorer Day 1 (Struggling + Gig)")

	# Try each main Life action once
	for act in ["Self-Study", "Workout", "Socialize", "Side Hustle", "Volunteer"]:
		await _click_by_text(main, act, "Life Action")
		await _resolve_any_event(main, 0)
	_log_hud(main, game_node, "After trying all Life actions")

	# Explore Career tab + scroll + All Skills (8)
	await _click_nav(main, "career")
	var career_scroll_max := _test_scroll(main._scroll, "Career Tab")
	print("  [Career Tab] visible_buttons=%s" % str(_visible_button_labels(main._content).slice(0, 8)))
	await _click_by_text(main, "All Skills", "Switch to Skills")
	print("  [Career Skills] visible_buttons=%s" % str(_visible_button_labels(main._content).slice(0, 8)))
	await _click_by_text(main, "Career Tracks", "Back to Tracks")
	await _click_by_text(main, "Apply", "Apply for first eligible job")
	_log_hud(main, game_node, "After applying in Career")

	# Explore Empire tab + Properties & Bank
	await _click_nav(main, "business")
	_test_scroll(main._scroll, "Empire Tab")
	await _click_by_text(main, "Properties & Bank", "Switch to Wealth")
	_test_scroll(main._scroll, "Properties & Bank")
	print("  [Wealth] visible_buttons=%s" % str(_visible_button_labels(main._content).slice(0, 6)))

	# Explore People tab: Meet -> Spend Time -> try Make It Official (locked) -> Break Up -> Meet again
	await _click_nav(main, "relationships")
	await _click_by_text(main, "Meet Someone New", "Meet Partner")
	await _resolve_any_event(main, 0)
	var partner := str(game_node.state.run().get("relationship", {}).get("name", ""))
	print("  [People] Met %s | buttons=%s" % [partner, str(_visible_button_labels(main._content))])
	await _click_by_text(main, "Spend Time", "Date")
	await _resolve_any_event(main, 0)
	var official_locked := _is_button_disabled(main._content, "Make It Official")
	print("  [People] Make It Official disabled before threshold? %s" % official_locked)
	await _click_by_text(main, "Part Ways with", "Part Ways tap")
	await _click_by_text(main, "Part Ways", "Confirm Part Ways")
	print("  [People] Active after part ways? %s" % bool(game_node.state.run().get("relationship", {}).get("active", false)))


func _play_tycoon_grinder(main: Control, game_node: GameService) -> void:
	game_node.reset_all_progress()
	game_node.content.balance["events"]["chance_bps"] = 3500
	game_node.new_life("Vikram", "middle_class")
	main._show_game_shell()
	await process_frame
	await _click_by_text(main, "Take the Barista Job", "Day1 Barista")

	# Play 6 days: work 2 shifts/day + advance day -> check streak & agency purchase
	var events_seen := 0
	for d in 6:
		await _click_nav(main, "life")
		await _click_by_text(main, "Work Shift", "Day %d Shift 1" % (d + 1))
		if await _resolve_any_event(main, 0):
			events_seen += 1
		await _click_by_text(main, "Work Shift", "Day %d Shift 2" % (d + 1))
		if await _resolve_any_event(main, 0):
			events_seen += 1
		await _click_by_text(main, "+ DAY", "End Day %d" % (d + 1))
		if await _resolve_any_event(main, 0):
			events_seen += 1

	_log_hud(main, game_node, "After 6-day grind (events_seen=%d)" % events_seen)

	# Go to Empire, 1-tap Buy Freelance Agency (or Inspect -> Buy)
	await _click_nav(main, "business")
	await _click_by_text(main, "Your Block", "Your Block")
	var bought_1tap := await _click_by_text(main, "Buy · ", "1-Tap Buy Freelance Agency")
	if not bought_1tap:
		await _click_by_text(main, "Inspect", "Inspect Agency")
		await _click_by_text(main, "Buy", "Buy Freelance Agency")
	if main._modal_open:
		main._close_modal()
		await process_frame
	print("  [Empire] Owned businesses=%d | Next Goal=%s" % [
		game_node.economy.owned_business_count(game_node.state),
		str(game_node.get_next_milestone().get("label", "")),
	])

	# Advance 2 days to accrue vault cash, then Collect!
	await _click_by_text(main, "+ DAY", "Accrue Day 1")
	await _resolve_any_event(main, 0)
	await _click_by_text(main, "+ DAY", "Accrue Day 2")
	await _resolve_any_event(main, 0)
	await _click_nav(main, "business")
	print("  [Vault before Collect] pending=%d" % game_node.economy.pending(game_node.state))
	await _click_by_text(main, "Collect", "Collect Vault")
	print("  [Vault after Collect] pending=%d cash=%d" % [game_node.economy.pending(game_node.state), game_node.economy.cash(game_node.state)])

	# Retire via Settings to experience end-of-run
	main._open_settings()
	await process_frame
	await _click_by_text(main, "Retire & Score Legacy", "Settings Retire")
	await _click_by_text(main, "Retire Now", "Confirm Retire")
	var rep := game_node.get_legacy_report()
	print("  [Legacy Result] Grade=%s Score=%d Ribbon=%s PeakNW=%d" % [rep.get("grade"), rep.get("score"), rep.get("ribbon"), rep.get("peak_net_worth_paise")])


func _resolve_any_event(main: Control, choice_idx: int) -> bool:
	if main._modal_open and main._modal_kind == "event":
		var texts := _collect_texts(main._active_modal_content)
		print("  [EVENT POPPED] %s" % " | ".join(texts.slice(0, 3)))
		var btns := _find_buttons(main._active_modal_content)
		var picked := false
		for b in btns:
			if not b.disabled:
				b.emit_signal("pressed")
				picked = true
				break
		await process_frame
		if main._modal_open and main._modal_kind == "event_outcome":
			var out_texts := _collect_texts(main._active_modal_content)
			print("  [EVENT OUTCOME] %s" % " | ".join(out_texts.slice(0, 5)))
			await _click_by_text(main, "Continue", "Event Outcome Continue")
		return picked
	return false


func _click_nav(main: Control, tab_id: String) -> void:
	if main._nav_buttons.has(tab_id):
		var btn: Button = main._nav_buttons[tab_id]
		btn.emit_signal("pressed")
		await process_frame


func _click_by_text(root_node: Node, needle: String, label: String) -> bool:
	var search_root: Node = root_node
	if root_node is Control and root_node.get("_modal_open") and root_node.get("_overlay_layer") != null:
		search_root = root_node.get("_overlay_layer")
	elif root_node is Control and root_node.get("_creation_layer") != null:
		search_root = root_node.get("_creation_layer")
	var btns := _find_buttons(search_root)
	for b in btns:
		if not b.is_visible_in_tree():
			continue
		var txt := _button_full_text(b)
		if txt.to_lower().find(needle.to_lower()) != -1:
			if b.disabled:
				print("  [TAP %s] '%s' is DISABLED" % [label, txt.strip_edges().replace("\n", " ")])
				return false
			b.emit_signal("pressed")
			await process_frame
			return true
	print("  [TAP %s] NOT FOUND: '%s'" % [label, needle])
	return false


func _is_button_disabled(node: Node, needle: String) -> bool:
	for b in _find_buttons(node):
		if _button_full_text(b).to_lower().find(needle.to_lower()) != -1:
			return b.disabled
	return false


func _test_scroll(scroll: ScrollContainer, name_str: String) -> int:
	if scroll == null:
		return 0
	scroll.scroll_vertical = 400
	var after := scroll.scroll_vertical
	scroll.scroll_vertical = 0
	print("  [Scroll %s] deadzone=%d scrolled_to=%d" % [name_str, scroll.scroll_deadzone, after])
	return after


func _log_hud(main: Control, game_node: GameService, stage: String) -> void:
	var run := game_node.state.run()
	var attrs: Dictionary = run.get("attributes", {})
	var feed: Array = run.get("feed", [])
	var last_story := str(feed[feed.size() - 1].get("text", "")) if not feed.is_empty() else ""
	var toasts := _collect_texts(main._toast_box)
	var milestone := game_node.get_next_milestone()
	var danger := game_node.get_danger_warning()
	print("  [%s] Day %d | Cash=%s | EN=%s | HP=%d Mood=%d Rep=%d | Streak=%d | Rank=%s | Goal='%s'" % [
		stage,
		game_node.get_life_days() + 1,
		main._header_cash.text if main._header_cash != null else "?",
		main._header_energy_label.text if main._header_energy_label != null else "?",
		int(attrs.get("health", 0)),
		int(attrs.get("happiness", 0)),
		int(attrs.get("reputation", 0)),
		int(run.get("streak_days", 0)),
		str(game_node.get_life_rank().get("title", "")),
		str(milestone.get("label", "")),
	])
	if not last_story.is_empty():
		print("      Story: \"%s\"" % last_story)
	if not danger.is_empty():
		print("      DANGER: %s" % str(danger.get("text", "")))
	if not toasts.is_empty():
		print("      Toasts: %s" % " | ".join(toasts))


func _find_buttons(node: Node) -> Array[Button]:
	var out: Array[Button] = []
	if node == null:
		return out
	if node is Button:
		out.append(node)
	for c in node.get_children():
		out.append_array(_find_buttons(c))
	return out


func _button_full_text(btn: Button) -> String:
	var parts: Array[String] = []
	if not btn.text.is_empty():
		parts.append(btn.text)
	for t in _collect_texts(btn):
		parts.append(t)
	return " ".join(parts)


func _visible_button_labels(node: Node) -> Array[String]:
	var out: Array[String] = []
	for b in _find_buttons(node):
		if b.is_visible_in_tree():
			var t := _button_full_text(b).strip_edges().replace("\n", " ")
			if not t.is_empty():
				out.append(t + (" [DISABLED]" if b.disabled else ""))
	return out


func _collect_texts(node: Node) -> Array[String]:
	var out: Array[String] = []
	if node == null:
		return out
	if node is Label and not node.text.is_empty():
		out.append(node.text)
	elif node is RichTextLabel and not node.text.is_empty():
		out.append(node.text)
	for c in node.get_children():
		out.append_array(_collect_texts(c))
	return out
