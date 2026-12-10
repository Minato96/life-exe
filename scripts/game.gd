class_name GameService
extends Node

## Autoload facade and session owner. UI calls intents here; all rules live in
## SimulationEngine and all money lives in EconomyService. One GameState is held.

signal state_changed
signal tick_changed
signal life_started
signal offline_settled(payload: Dictionary)
signal event_opened(view: Dictionary)
signal achievement_unlocked(def: Dictionary)
signal goal_completed(goal: Dictionary)
signal toast(text: String, kind: String)
signal save_status(ok: bool, text: String)
signal life_ended(report: Dictionary)

var content: ContentDB
var state: GameState
var economy: EconomyService
var simulation: SimulationEngine
var save_manager: SaveManager
var session_active := false
var content_ok := false

var _tick_accum := 0.0
var _autosave_accum := 0.0
var _paused := false
var _processing_summary := false


func _ready() -> void:
	randomize()
	content = ContentDB.load_default()
	content_ok = content.errors.is_empty()
	economy = EconomyService.new(content)
	simulation = SimulationEngine.new(content, economy)
	save_manager = SaveManager.new()
	set_process(true)
	if not content_ok:
		push_error("LIFE.EXE content validation failed: " + " | ".join(content.errors))


func _process(delta: float) -> void:
	if not session_active or state == null or simulation.is_life_over():
		return
	_tick_accum += delta
	_autosave_accum += delta
	if _tick_accum >= 1.0:
		_tick_accum = 0.0
		tick(now_unix())
		tick_changed.emit()
	if _autosave_accum >= 15.0:
		_autosave_accum = 0.0
		save_now()


func _notification(what: int) -> void:
	# Application lifecycle. Save eagerly on any Android/desktop background, back, or close transition.
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if session_active:
			_paused = true
			save_now()
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if session_active and _paused:
			_paused = false
			resume_from_background()


func now_unix() -> int:
	return int(Time.get_unix_time_from_system())


func get_state() -> GameState:
	return state


func get_content() -> ContentDB:
	return content


func has_save() -> bool:
	return save_manager.has_save()


func get_save_preview() -> Dictionary:
	if not save_manager.has_save():
		return {}
	var loaded := save_manager.load_state()
	if not loaded.get("ok", false):
		return {}
	var s: GameState = loaded["state"]
	var run := s.run()
	var sim_sec := int(s.world().get("sim_seconds", 0))
	var days := sim_sec / SimulationEngine.DAY_SECONDS
	var start_age := int(content.balance.get("starting_age", 18))
	return {
		"name": str(run.get("name", "Alex")),
		"age": "%dy %dm" % [start_age + days / 365, (days % 365) / 30],
		"day": days + 1,
		"cash_paise": int(run.get("cash_paise", 0)),
		"currency": str(s.meta().get("currency", "INR")),
	}


func has_active_session() -> bool:
	return session_active and state != null


func get_legacy_info() -> Dictionary:
	var leg: Dictionary = {}
	if state != null:
		leg = state.meta().get("legacy", {})
	elif save_manager.has_save():
		var loaded := save_manager.load_state()
		if loaded.get("ok", false):
			var s: GameState = loaded["state"]
			leg = s.meta().get("legacy", {})
	var lp := int(leg.get("legacy_points", 0))
	return {
		"legacy_points": lp,
		"legacy_bonus_pct": mini(500, lp * 5),
		"lives_completed": int(leg.get("lives_completed", 0)),
		"best_grade": str(leg.get("best_grade", "")),
	}


func new_life(player_name: String, background_id: String) -> Dictionary:
	var prev_meta: Dictionary = {}
	if state != null:
		prev_meta = state.meta().duplicate(true)
	elif save_manager.has_save():
		var loaded := save_manager.load_state()
		if loaded.get("ok", false):
			var prev_state: GameState = loaded["state"]
			prev_meta = prev_state.meta().duplicate(true)
	var seed_value := int(Time.get_unix_time_from_system()) ^ int(Time.get_ticks_usec()) ^ randi()
	state = simulation.create_life(player_name, background_id, seed_value, now_unix(), prev_meta)
	session_active = true
	_paused = false
	_tick_accum = 0.0
	_autosave_accum = 0.0
	state_change_begin()
	life_started.emit()
	save_now()
	return {"ok": true, "message": "Life started."}


func continue_session() -> Dictionary:
	var loaded := save_manager.load_state()
	if not loaded.get("ok", false):
		return {"ok": false, "message": str(loaded.get("error", "No valid save."))}
	state = loaded["state"]
	simulation.state = state
	simulation.economy = economy
	simulation.ensure_defaults(state)
	session_active = true
	_paused = false
	var summary := simulation.advance_to(now_unix(), 300)
	# Persist the advanced clock and settled pending bucket before the UI can
	# display the summary. This is the core of idempotent offline progression.
	var save_result := save_manager.save(state, now_unix())
	if not save_result.get("ok", false):
		save_status.emit(false, str(save_result.get("error", "Save failed")))
	var payload := _offline_payload(summary)
	if loaded.get("recovered", false):
		toast.emit("Recovered a backup save.", "warning")
	session_active = true
	session_started_emit()
	if bool(summary.get("offline_relevant", false)):
		offline_settled.emit(payload)
	var pev := simulation.pending_event_view()
	if not pev.is_empty():
		event_opened.emit(pev)
	return {"ok": true, "message": "Life loaded.", "summary": payload}


func resume_from_background() -> void:
	if not session_active or state == null:
		return
	var summary := simulation.advance_to(now_unix(), 300)
	var save_result := save_manager.save(state, now_unix())
	if not save_result.get("ok", false):
		save_status.emit(false, str(save_result.get("error", "Save failed")))
	_emit_summary_side_effects(summary)
	state_changed.emit()
	if bool(summary.get("offline_relevant", false)):
		offline_settled.emit(_offline_payload(summary))
	var pev := simulation.pending_event_view()
	if not pev.is_empty():
		event_opened.emit(pev)


func tick(now_unix_value: int = -1) -> Dictionary:
	if not session_active or state == null:
		return {}
	var now := now_unix_value if now_unix_value >= 0 else now_unix()
	var summary := simulation.advance_to(now, 300)
	_emit_summary_side_effects(summary)
	return summary


func save_now() -> bool:
	if state == null:
		return false
	# Settle to the current instant before writing, so the persisted tick and
	# pending bucket match the snapshot. advance_to is idempotent for this now.
	var now := now_unix()
	simulation.advance_to(now, 600)
	state.meta()["save_count"] = int(state.meta().get("save_count", 0)) + 1
	var result := save_manager.save(state, now)
	var ok := bool(result.get("ok", false))
	save_status.emit(ok, "Saved" if ok else str(result.get("error", "Save failed")))
	if not ok:
		toast.emit("Save failed: " + str(result.get("error", "unknown error")), "error")
	return ok


func perform_action(action_id: String) -> Dictionary:
	return _run_intent(func(): return simulation.perform_action(action_id, now_unix()))


func next_day() -> Dictionary:
	return _run_intent(func(): return simulation.advance_day(now_unix()))


func work_shift() -> Dictionary:
	return _run_intent(func(): return simulation.work_shift(now_unix()))


func train_skill(skill_id: String) -> Dictionary:
	return _run_intent(func(): return simulation.train_skill(skill_id, now_unix()))


func take_job(job_id: String) -> Dictionary:
	return _run_intent(func(): return simulation.take_job(job_id))


func buy_business(biz_id: String) -> Dictionary:
	return _run_intent(func(): return simulation.buy_business(biz_id))


func upgrade_business(biz_id: String) -> Dictionary:
	return _run_intent(func(): return simulation.upgrade_business(biz_id, now_unix()))


func hire_employee(biz_id: String, employee_id: String) -> Dictionary:
	return _run_intent(func(): return simulation.hire_employee(biz_id, employee_id))


func buy_property(prop_id: String) -> Dictionary:
	return _run_intent(func(): return simulation.buy_property(prop_id))


func collect_pending() -> Dictionary:
	return _run_intent(func(): return simulation.collect_pending(now_unix()))


func deposit_savings(amount_paise: int) -> Dictionary:
	return _run_intent(func(): return simulation.deposit_savings(amount_paise))


func withdraw_savings(amount_paise: int) -> Dictionary:
	return _run_intent(func(): return simulation.withdraw_savings(amount_paise))


func relationship_action(action_id: String) -> Dictionary:
	return _run_intent(func(): return simulation.relationship_action(action_id, now_unix()))


func resolve_event(choice_index: int) -> Dictionary:
	var outcome := simulation.resolve_event(choice_index, now_unix())
	_handle_outcome(outcome)
	save_now()
	return outcome


func set_setting(key: String, value: Variant) -> bool:
	if simulation.set_setting(key, value):
		save_now()
		state_changed.emit()
		return true
	return false


func mark_tutorial_seen() -> void:
	simulation.mark_tutorial_seen()
	save_now()
	state_changed.emit()


func resolve_intro_choice(choice_id: String) -> Dictionary:
	var outcome := simulation.apply_intro_choice(choice_id, now_unix())
	_handle_outcome(outcome)
	save_now()
	return outcome


func pending_event_view() -> Dictionary:
	if state == null:
		return {}
	return simulation.pending_event_view()


func goal_views() -> Dictionary:
	if state == null:
		return {"daily": [], "weekly": []}
	return simulation.goal_views(now_unix())


func get_age_string() -> String:
	return simulation.age_string() if state != null else "18y 0m"


func get_life_days() -> int:
	return simulation.life_days() if state != null else 0


func max_energy_milli() -> int:
	return simulation.max_energy_milli() if state != null else 100000


func get_unlock_stage() -> int:
	return simulation.unlock_stage() if state != null else 4


func get_life_rank() -> Dictionary:
	return simulation.life_rank() if state != null else {"tier": 1, "title": "Broke Teen", "next_title": "Hustler"}


func get_next_milestone() -> Dictionary:
	return simulation.next_milestone() if state != null else {}


func append_feed(text: String, kind: String, badges: Array = []) -> void:
	if state == null:
		return
	simulation.append_feed(text, kind, badges)


func get_danger_warning() -> Dictionary:
	return simulation.danger_warning() if state != null else {}


func is_life_over() -> bool:
	return simulation.is_life_over() if state != null else false


func get_legacy_report() -> Dictionary:
	return simulation.legacy_report() if state != null else {}


func preview_legacy_points() -> Dictionary:
	return simulation.preview_legacy_points() if state != null else {}


func partner_dialogue() -> String:
	return simulation.partner_dialogue() if state != null else ""


func effective_shift_pay_paise() -> Dictionary:
	return simulation.effective_shift_pay_paise() if state != null else {"base_pay": 0, "exec_bonus": 0, "total": 0}


func complete_onboarding() -> void:
	if state == null:
		return
	simulation.complete_onboarding()
	save_now()


func retire_now() -> Dictionary:
	if not session_active:
		return {"ok": false, "message": "No active life."}
	var res := simulation.retire_now()
	if res.get("life_over", false):
		save_now()
		state_changed.emit()
		life_ended.emit(res.get("legacy", {}))
	return res


func reset_all_progress() -> bool:
	var result := save_manager.delete_all()
	if result:
		session_active = false
		state = null
		simulation.state = null
		state_changed.emit()
	return result


func _run_intent(intent: Callable) -> Dictionary:
	if not session_active or state == null:
		return {"ok": false, "message": "No active life.", "event": {}, "achievements": [], "goals": []}
	if simulation.is_life_over():
		life_ended.emit(simulation.legacy_report())
		return {"ok": false, "message": "This life has ended.", "life_over": true, "event": {}, "achievements": [], "goals": []}
	# Bring time up to date before a player decision. This does not trigger
	# random events; only player efforts do.
	var summary := simulation.advance_to(now_unix(), 600)
	_emit_summary_side_effects(summary)
	var outcome: Dictionary = intent.call()
	_handle_outcome(outcome)
	save_now()
	return outcome


func _handle_outcome(outcome: Dictionary) -> void:
	if not outcome.get("ok", false):
		var pev := simulation.pending_event_view()
		if not pev.is_empty():
			event_opened.emit(pev)
			state_changed.emit()
			return
		toast.emit(str(outcome.get("message", "Action unavailable.")), "error")
		state_changed.emit()
		return
	for def in outcome.get("achievements", []):
		achievement_unlocked.emit(def)
	for goal in outcome.get("goals", []):
		goal_completed.emit(goal)
	if bool(outcome.get("life_over", false)):
		life_ended.emit(outcome.get("legacy", simulation.legacy_report()))
	if not (outcome.get("event", {}) if outcome.get("event") is Dictionary else {}).is_empty():
		var view := simulation.pending_event_view()
		if not view.is_empty():
			event_opened.emit(view)
	state_changed.emit()


func _emit_summary_side_effects(summary: Dictionary) -> void:
	if summary.is_empty():
		return
	for def in summary.get("achievements", []):
		achievement_unlocked.emit(def)
	for note in summary.get("delayed_notes", []):
		toast.emit(str(note), "event")


func _offline_payload(summary: Dictionary) -> Dictionary:
	return {
		"summary": summary,
		"pending_paise": economy.pending(state),
		"cash_paise": economy.cash(state),
		"savings_paise": economy.savings(state),
		"net_worth_paise": economy.net_worth(state),
		"passive_per_day": economy.passive_per_day(state),
	}


func state_change_begin() -> void:
	# Reserved for future lifecycle bookkeeping; kept explicit for integration.
	_autosave_accum = 0.0


func session_started_emit() -> void:
	state_changed.emit()
