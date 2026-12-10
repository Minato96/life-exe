extends SceneTree

## Headless deterministic regression suite for LIFE.EXE.
## Run: .tools/godot/godot --headless --path . --script res://tests/test_runner.gd

var passed := 0
var failed := 0
var failures: Array[String] = []
var db: ContentDB
var now_base := 1_700_000_000
var test_root := "user://test_saves"


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	print("== LIFE.EXE tests ==")
	db = ContentDB.load_default()
	_test_content()
	_test_new_life()
	_test_economy_validation()
	_test_actions_and_energy()
	_test_career_and_skills()
	_test_businesses()
	_test_all_business_types()
	_test_offline_cap_and_idempotency()
	_test_savings_and_properties()
	_test_relationships()
	_test_events_and_determinism()
	_test_goals_and_achievements()
	_test_saves()
	_test_clock_rollback()
	_test_currency_and_offline_event()
	_test_goal_reset()
	_test_bounded_ledger()
	_test_advance_day()
	_test_iteration1_retention()
	_test_iteration2_polish()
	_test_iteration2_progressive_ux()
	print("")
	if failed == 0:
		print("RESULT: PASS — %d checks passed" % passed)
	else:
		print("RESULT: FAIL — %d passed, %d failed" % [passed, failed])
		for f in failures:
			print("  FAILED: " + f)
	quit(0 if failed == 0 else 1)


func _new_engine(seed_value: int = 1234) -> Dictionary:
	var econ := EconomyService.new(db)
	var sim := SimulationEngine.new(db, econ)
	var state := sim.create_life("Test Player", "middle_class", seed_value, now_base)
	db.balance["events"]["chance_bps"] = 0
	return {"econ": econ, "sim": sim, "state": state}


func _test_content() -> void:
	_check(db.errors.is_empty(), "content validates without errors: " + " | ".join(db.errors))
	_check(db.skills.size() == 8, "8 skills loaded")
	_check(db.career_path_order.size() == 6, "6 career paths")
	_check(db.careers.size() == 18, "18 career roles")
	_check(db.businesses.size() == 3, "3 businesses")
	_check(db.events.size() == 32, "32 events")
	_check(db.achievements.size() >= 10, "at least 10 achievements")
	_check(db.achievements.size() == 14, "14 achievements")
	_check(db.backgrounds.size() == 4, "4 starting origins")
	_check(db.goals.get("daily", []).size() == 3 and db.goals.get("weekly", []).size() == 3, "daily and weekly goals")
	_check(db.relationship.get("actions", []).size() == 4, "4 relationship actions")
	_check(db.properties.size() == 5, "5 property tiers")
	_check(db.employees.size() == 10, "10 employee roles")
	_check(db.skill_by_id.has("leadership"), "leadership skill exists")
	_check(db.relationship.get("stage_names", []).size() == 4, "relationship stages present")


func _test_new_life() -> void:
	var t := _new_engine(42)
	var state: GameState = t["state"]
	_check(state.run()["cash_paise"] == 2500000, "middle-class starting cash is 2,500,000 paise")
	_check(int(state.run()["energy_milli"]) == t["sim"].max_energy_milli(), "starting energy full")
	_check(state.run()["skills"].size() == 8, "all skills initialized")
	_check(int(state.run()["seed"]) == 42, "seed persisted")
	_check(state.run()["businesses"].size() == 3, "business slots initialized")
	_check(state.run()["properties"].size() == 5, "property slots initialized")


func _test_economy_validation() -> void:
	var t := _new_engine()
	var econ: EconomyService = t["econ"]
	var state: GameState = t["state"]
	var before := econ.cash(state)
	econ.earn_cash(state, 100000, "test income")
	_check(econ.cash(state) == before + 100000, "earn credits exactly once")
	_check(econ.spend_cash(state, 50000, "test expense"), "valid spend accepted")
	_check(econ.cash(state) == before + 50000, "spend debits exactly once")
	var after := econ.cash(state)
	_check(not econ.spend_cash(state, after + 1, "too much"), "overspend rejected")
	_check(econ.cash(state) == after, "failed spend changes nothing")
	_check(not econ.spend_cash(state, -5, "negative"), "negative spend rejected")
	_check(econ.deposit_savings(state, 1000), "deposit accepted")
	_check(econ.withdraw_savings(state, 1000), "withdraw accepted")
	_check(econ.cash(state) == after, "deposit/withdraw round trip neutral")


func _test_actions_and_energy() -> void:
	var t := _new_engine()
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	state.run()["energy_milli"] = 20000
	var cash := int(state.run()["cash_paise"])
	var res := sim.perform_action("side_hustle", now_base)
	_check(res["ok"], "side hustle succeeds with energy")
	_check(int(state.run()["cash_paise"]) == cash + 50000, "side hustle pays ₹500")
	_check(int(state.run()["energy_milli"]) == 5000, "side hustle spends 15 energy")
	_check(int(state.run()["actions_taken"]) == 1, "action count increments")
	state.run()["energy_milli"] = 0
	var res2 := sim.perform_action("side_hustle", now_base)
	_check(not res2["ok"], "action blocked at zero energy")
	state.run()["energy_milli"] = 100000
	state.run()["cash_paise"] = 0
	var res3 := sim.perform_action("network", now_base)
	_check(not res3["ok"], "cash-cost action blocked when broke")


func _test_career_and_skills() -> void:
	var t := _new_engine()
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	var no_job := sim.work_shift(now_base)
	_check(not no_job["ok"], "cannot work without a job")
	var job := sim.take_job("service_barista")
	_check(job["ok"], "barista job accepted")
	state.run()["energy_milli"] = 100000
	var cash := int(state.run()["cash_paise"])
	var shift := sim.work_shift(now_base)
	_check(shift["ok"], "work shift succeeds")
	_check(int(state.run()["cash_paise"]) >= cash + 70000, "barista salary at least ₹700")
	_check(int(state.run()["career"]["career_xp"]) == 5, "career XP awarded")
	_check(int(state.run()["work_shifts"]) == 1, "work shift counted")
	var senior := sim.take_job("tech_senior")
	_check(not senior["ok"], "senior developer gated by skills/XP")
	state.run()["attributes"]["intelligence"] = 100
	state.run()["skills"]["programming"] = 100
	state.run()["career"]["career_xp"] = 500
	var senior2 := sim.take_job("tech_senior")
	_check(senior2["ok"], "senior developer accepted when requirements met")
	state.run()["energy_milli"] = 100000
	var train := sim.train_skill("communication", now_base)
	_check(train["ok"], "skill course succeeds")
	_check(int(state.run()["skills"]["communication"]) >= 6, "communication skill increased")


func _test_businesses() -> void:
	var t := _new_engine()
	var econ: EconomyService = t["econ"]
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	var buy := econ.buy_business(state, "freelance_agency")
	_check(buy["ok"], "business purchased with starting cash")
	_check(not econ.buy_business(state, "freelance_agency")["ok"], "duplicate purchase rejected")
	var rate := econ.passive_per_day(state)
	_check(rate == 270000, "agency net rate is ₹2,700/day at 10 reputation, got %d" % rate)
	state.run()["cash_paise"] = 10000000
	state.run()["savings_paise"] = 0
	var up := sim.upgrade_business("freelance_agency", now_base)
	_check(up["ok"], "business upgrade succeeds")
	_check(int(state.run()["businesses"]["freelance_agency"]["upgrade_level"]) == 1, "upgrade level incremented")
	state.run()["cash_paise"] = 10000000
	var hire := sim.hire_employee("freelance_agency", "junior_freelancer")
	_check(hire["ok"], "employee hired")
	_check(int(state.run()["businesses"]["freelance_agency"]["employees"].size()) == 1, "employee stored")
	var rate2 := econ.passive_per_day(state)
	_check(rate2 > rate, "upgrade and employee increase passive profit")
	_check(not sim.hire_employee("freelance_agency", "junior_freelancer")["ok"], "duplicate role rejected")
	var nw := econ.net_worth(state)
	_check(nw > econ.cash(state), "business contributes to net worth")
	# Offline/passive accrual.
	state.clock()["last_tick_unix"] = now_base
	state.run()["pending_income_paise"] = 0
	state.clock()["income_remainder"] = 0
	state.clock()["last_interest_day"] = 0
	var summary := sim.advance_to(now_base + 3600)
	_check(int(summary["elapsed_real_seconds"]) == 3600, "one real hour settled")
	_check(econ.pending(state) > 0, "business earns while away")
	_check(int(summary["business_revenue_paise"]) > int(summary["business_operating_paise"]), "revenue exceeds operating cost")
	_check(int(summary["wages_paise"]) > 0, "wages are simulated")


func _test_all_business_types() -> void:
	db.balance["events"]["chance_bps"] = 0
	var t := _new_engine()
	var econ: EconomyService = t["econ"]
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	state.run()["cash_paise"] = 200000000
	for biz in db.businesses:
		var biz_id := str(biz.get("id", ""))
		var buy := econ.buy_business(state, biz_id)
		_check(buy["ok"], "can acquire " + biz_id)
		var upgrade := sim.upgrade_business(biz_id, now_base)
		_check(upgrade["ok"], "can upgrade " + biz_id)
		var emp_id := str(biz.get("employee_ids", [""])[0])
		var hire := sim.hire_employee(biz_id, emp_id)
		_check(hire["ok"], "can hire for " + biz_id)
		_check(econ.business_net_for(biz, state.run()["businesses"][biz_id]) > 0, "positive net profit for " + biz_id)
	_check(econ.owned_business_count(state) == 3, "all three business types can be owned")
	_check(econ.employee_count(state) >= 3, "employees hired across businesses")


func _test_currency_and_offline_event() -> void:
	db.balance["events"]["chance_bps"] = 0
	var t := _new_engine()
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	state.meta()["currency"] = "USD"
	var formatted := sim.format_inr(100000)
	_check(formatted.begins_with("$"), "currency display switches to USD: " + formatted)
	state.meta()["currency"] = "INR"
	var t2 := _new_engine(808)
	db.balance["events"]["chance_bps"] = 10000
	var sim2: SimulationEngine = t2["sim"]
	var state2: GameState = t2["state"]
	state2.clock()["last_tick_unix"] = now_base
	sim2.advance_to(now_base + 3600)
	_check(not state2.world()["pending_event"].is_empty(), "an eligible event can queue on offline return")
	db.balance["events"]["chance_bps"] = 0


func _test_goal_reset() -> void:
	db.balance["events"]["chance_bps"] = 0
	var t := _new_engine()
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	state.run()["energy_milli"] = 100000
	sim.perform_action("side_hustle", now_base)
	var before := sim.goal_views(now_base)
	_check(int(before["daily"][0]["progress"]) == 1, "daily actions progress is tracked")
	var after := sim.goal_views(now_base + 86400)
	_check(int(after["daily"][0]["progress"]) == 0, "daily directives reset at UTC day boundary")


func _test_offline_cap_and_idempotency() -> void:
	var t := _new_engine()
	var econ: EconomyService = t["econ"]
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	econ.buy_business(state, "freelance_agency")
	state.clock()["last_tick_unix"] = now_base
	state.run()["pending_income_paise"] = 0
	var s1 := sim.advance_to(now_base + 86400 * 2)
	_check(bool(s1["capped"]), "48h offline capped at 6h")
	_check(int(s1["elapsed_real_seconds"]) == 6 * 3600, "offline cap settles exactly 6 real hours")
	_check(sim.life_days() == 0, "offline gap adds 0 silent aging days")
	var pending1 := econ.pending(state)
	_check(pending1 > 0, "capped offline pays once")
	var s2 := sim.advance_to(now_base + 86400 * 2)
	_check(int(s2["elapsed_real_seconds"]) == 0, "same timestamp settles zero")
	_check(econ.pending(state) == pending1, "reopening does not duplicate payout")
	var t2 := _new_engine()
	var econ2: EconomyService = t2["econ"]
	var sim2: SimulationEngine = t2["sim"]
	var state2: GameState = t2["state"]
	econ2.buy_business(state2, "freelance_agency")
	state2.clock()["last_tick_unix"] = now_base
	state2.run()["pending_income_paise"] = 0
	var s3 := sim2.advance_to(now_base + 86400 * 3)
	_check(s3["capped"], "over-cap interval flagged")
	_check(econ2.pending(state2) == pending1, "cap produces deterministic identical payout")
	# Employed offline stipend when owning 0 businesses
	var t3 := _new_engine()
	var sim3: SimulationEngine = t3["sim"]
	var state3: GameState = t3["state"]
	sim3.take_job("service_barista")
	state3.clock()["last_tick_unix"] = now_base
	state3.run()["pending_income_paise"] = 0
	var s4 := sim3.advance_to(now_base + 36000) # 10h away
	_check(sim3.life_days() == 0, "10h sleep adds 0 aging days")
	_check(int(s4["offline_stipend_paise"]) == 147000, "Barista 6h @ 35%% stipend is ₹1,470, got %d" % int(s4["offline_stipend_paise"]))
	_check(bool(s4["offline_relevant"]), "Welcome Back triggers after 10h sleep with stipend")


func _test_savings_and_properties() -> void:
	var t := _new_engine()
	var econ: EconomyService = t["econ"]
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	state.run()["savings_paise"] = 10000000
	state.clock()["last_tick_unix"] = now_base
	state.clock()["last_interest_day"] = 0
	state.world()["sim_seconds"] = 365 * SimulationEngine.DAY_SECONDS
	econ.accrue_passive(state, SimulationEngine.DAY_SECONDS)
	_check(econ.pending(state) >= 790000, "one year of 8%% savings interest accrued, got %d" % econ.pending(state))
	state.run()["cash_paise"] = 100000000
	var prop := sim.buy_property("studio")
	_check(prop["ok"], "property purchased")
	_check(econ.property_count(state) == 1, "property count increments")
	_check(not sim.buy_property("studio")["ok"], "duplicate property rejected")
	var nw := econ.net_worth(state)
	_check(nw >= 10000000, "property contributes to net worth")


func _test_relationships() -> void:
	var t := _new_engine(777)
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	var meet := sim.relationship_action("meet", now_base)
	_check(meet["ok"], "meet relationship action succeeds")
	_check(bool(state.run()["relationship"]["active"]), "relationship active")
	var partner_name := str(state.run()["relationship"]["name"])
	_check(not partner_name.is_empty(), "partner named")
	for i in 12:
		state.run()["energy_milli"] = 100000
		state.run()["cash_paise"] = 10000000
		sim.relationship_action("spend_time", now_base)
	var stage1 := sim.relationship_action("commit", now_base)
	_check(stage1["ok"], "commit to Friend succeeds at threshold")
	_check(int(state.run()["relationship"]["stage"]) == 1, "stage 1 reached")
	for i in 20:
		state.run()["energy_milli"] = 100000
		state.run()["cash_paise"] = 10000000
		sim.relationship_action("spend_time", now_base)
	var stage2 := sim.relationship_action("commit", now_base)
	_check(stage2["ok"], "commit to Dating succeeds")
	_check(int(state.run()["relationship"]["stage"]) == 2, "stage 2 reached")
	_check(bool(state.run()["achievements"].has("romance")), "romance achievement unlocked")


func _test_events_and_determinism() -> void:
	var t := _new_engine(2024)
	db.balance["events"]["chance_bps"] = 10000
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	state.run()["energy_milli"] = 100000
	sim.perform_action("side_hustle", now_base)
	var view := sim.pending_event_view()
	_check(not view.is_empty(), "event triggered deterministically")
	if not view.is_empty():
		var resolve := sim.resolve_event(0, now_base)
		_check(resolve["ok"], "event choice resolves")
		_check(int(state.run()["event_count"]) == 1, "event count increments")
		_check(state.world()["pending_event"].is_empty(), "event modal cleared")
	# Same seed + same actions => same hash.
	db.balance["events"]["chance_bps"] = 0
	var a := _new_engine(99)
	var b := _new_engine(99)
	var sa: GameState = a["state"]
	var sb: GameState = b["state"]
	for i in 3:
		sa.run()["energy_milli"] = 100000
		sb.run()["energy_milli"] = 100000
		a["sim"].perform_action("side_hustle", now_base + i)
		b["sim"].perform_action("side_hustle", now_base + i)
	_check(sa.state_hash() == sb.state_hash(), "identical seed/actions produce identical state hash")


func _test_goals_and_achievements() -> void:
	db.balance["events"]["chance_bps"] = 0
	var t := _new_engine(555)
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	sim.take_job("service_barista")
	state.run()["energy_milli"] = 100000
	sim.work_shift(now_base)
	_check(bool(state.run()["achievements"].has("first_job")), "first job achievement")
	_check(bool(state.run()["achievements"].has("first_salary")), "first salary achievement")
	var before_reward := int(state.run()["cash_paise"])
	var unlocked := sim._evaluate_achievements(state)
	_check(unlocked.is_empty(), "achievements do not re-unlock")
	_check(int(state.run()["cash_paise"]) >= before_reward, "achievement reward not double-credited")
	for i in 5:
		state.run()["energy_milli"] = 100000
		sim.perform_action("side_hustle", now_base + i)
	var goals := sim.goal_views(now_base + 10)
	var daily: Array = goals["daily"]
	var action_goal := {}
	for g in daily:
		if g["id"] == "daily_actions":
			action_goal = g
	_check(not action_goal.is_empty() and bool(action_goal["claimed"]), "daily actions goal completes")
	var reward_goal := sim._record_goal_metric(state, "actions", 5, now_base + 10)
	_check(reward_goal.is_empty(), "completed goal reward is not paid twice")


func _test_saves() -> void:
	_clean_test_dir()
	var t := _new_engine(31415)
	var state: GameState = t["state"]
	t["econ"].buy_business(state, "freelance_agency")
	var sm := SaveManager.new(test_root, "slot")
	var save1 := sm.save(state, now_base)
	_check(save1["ok"], "save writes")
	var hash := state.state_hash()
	var save_size := FileAccess.get_file_as_bytes(sm.primary_path()).size()
	_check(save_size < 262144, "save remains below 256 KB (%d bytes)" % save_size)
	var loaded := sm.load_state()
	_check(loaded["ok"], "save loads")
	var state2: GameState = loaded["state"]
	_check(state2.state_hash() == hash, "save/load checksum and content identical")
	# Rotate backups, then corrupt primary.
	var save2 := sm.save(state, now_base + 10)
	_check(save2["ok"], "second save writes and rotates backup")
	var primary := sm.primary_path()
	var f := FileAccess.open(primary, FileAccess.WRITE)
	f.store_string("{not valid json")
	f.close()
	var recovered := sm.load_state()
	_check(recovered["ok"], "corrupt primary falls back to backup")
	_check(bool(recovered.get("recovered", false)), "backup recovery flagged")
	# Migration from v0.
	_clean_test_dir()
	var old_state := state.duplicate_data()
	old_state["run"].erase("skills")
	old_state["run"].erase("savings_paise")
	old_state["run"].erase("relationship")
	old_state["meta"].erase("goals")
	old_state["clock"].erase("energy_remainder")
	var envelope := {
		"format": SaveManager.FORMAT,
		"schema_version": 0,
		"saved_at_unix": now_base,
		"state": old_state,
		"checksum": GameState.checksum_data(old_state),
	}
	var dir := DirAccess.open("user://")
	if dir != null and not dir.dir_exists("test_saves"):
		dir.make_dir_recursive("test_saves")
	var old_path := test_root.path_join("slot.json")
	var of := FileAccess.open(old_path, FileAccess.WRITE)
	of.store_string(JSON.stringify(envelope))
	of.close()
	var migrated := sm.load_state()
	_check(migrated["ok"], "v0 save migrates")
	if migrated["ok"]:
		var ms: GameState = migrated["state"]
		_check(ms.run().has("skills"), "migration adds skills")
		_check(ms.meta().has("goals"), "migration adds goals")
	_clean_test_dir()


func _test_clock_rollback() -> void:
	var t := _new_engine()
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	state.clock()["last_tick_unix"] = now_base
	state.world()["sim_seconds"] = 0
	var summary := sim.advance_to(now_base - 500)
	_check(bool(summary["clock_anomaly"]), "clock rollback flagged")
	_check(t["econ"].pending(state) == 0, "clock rollback pays nothing")
	_check(int(state.clock()["anomalies"]) == 1, "clock anomaly counted")
	var future := sim.advance_to(now_base + 5)
	_check(int(future["elapsed_real_seconds"]) == 505, "recovery after rollback uses safe delta")


func _test_bounded_ledger() -> void:
	var t := _new_engine()
	var econ: EconomyService = t["econ"]
	var state: GameState = t["state"]
	for i in 150:
		econ.earn_cash(state, 100, "bounded test")
	_check(state.meta()["ledger"].size() <= EconomyService.LEDGER_LIMIT, "ledger is bounded")
	_check(state.run()["feed"].size() <= SimulationEngine.MAX_FEED, "feed is bounded")


func _test_advance_day() -> void:
	var t := _new_engine()
	var econ: EconomyService = t["econ"]
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	state.run()["cash_paise"] = 5000000
	econ.buy_business(state, "freelance_agency")
	state.run()["energy_milli"] = 5000
	state.run()["pending_income_paise"] = 0
	var day_before := int(state.world().get("sim_seconds", 0)) / SimulationEngine.DAY_SECONDS
	var hp_before := int(state.run().get("attributes", {}).get("health", 80))
	var mood_before := int(state.run().get("attributes", {}).get("happiness", 80))
	var res := sim.advance_day(now_base)
	_check(bool(res.get("ok", false)), "advance_day succeeds")
	var day_after := int(state.world().get("sim_seconds", 0)) / SimulationEngine.DAY_SECONDS
	_check(day_after == day_before + 1, "advance_day increments simulated day by 1")
	_check(int(state.run().get("energy_milli", 0)) > 50000, "advance_day restores significant energy")
	_check(int(state.run().get("attributes", {}).get("health", 80)) < hp_before, "advance_day applies realistic health decay")
	_check(int(state.run().get("attributes", {}).get("happiness", 80)) < mood_before, "advance_day applies realistic mood decay")
	_check(econ.pending(state) > 0, "advance_day accrues 1 day of passive business income")
	_check(not state.run().get("feed", []).is_empty(), "advance_day logs a chronicle entry")

	# Verify breakup works and lets you meet someone new
	var meet_res := sim.relationship_action("meet", now_base)
	_check(bool(meet_res.get("ok", false)) and bool(state.run()["relationship"]["active"]), "can meet partner before breakup")
	var break_res := sim.relationship_action("breakup", now_base)
	_check(bool(break_res.get("ok", false)) and not bool(state.run()["relationship"]["active"]), "breakup ends active relationship cleanly")
	var remeet_res := sim.relationship_action("meet", now_base)
	_check(bool(remeet_res.get("ok", false)) and bool(state.run()["relationship"]["active"]), "can meet someone new after breakup")

	# Verify Life Rank, Next Milestone, and Game Over + Legacy Scorecard
	_check(int(sim.life_rank().get("tier", 0)) >= 2, "life_rank computes tier >= 2 with business")
	_check(not sim.next_milestone().is_empty(), "next_milestone returns visible objective")
	# Health Collapse: 1st day at 0 triggers ER warning; 2nd day at 0 ends life
	state.run()["attributes"]["health"] = 0
	sim.advance_day(now_base + 60)
	_check(not sim.is_life_over(), "first day at 0 health triggers ER grace warning instead of instant death")
	state.run()["attributes"]["health"] = 0
	var collapse_res := sim.advance_day(now_base + 120)
	_check(bool(collapse_res.get("life_over", false)) and sim.is_life_over(), "second day at 0 health triggers Game Over")
	var legacy := sim.legacy_report()
	_check(["S", "A", "B", "C", "F"].has(str(legacy.get("grade", ""))), "legacy_report assigns valid S-F grade")


func _test_iteration1_retention() -> void:
	# 1. Legacy Points prestige carryover & permanent earnings multiplier
	var t := _new_engine(501)
	var econ: EconomyService = t["econ"]
	var sim: SimulationEngine = t["sim"]
	var state: GameState = t["state"]
	state.run()["cash_paise"] = 10000000 # ₹1L
	sim.retire_now()
	var rep := sim.legacy_report()
	_check(int(rep.get("lp_earned", 0)) >= 1, "retiring awards >= 1 Legacy Point")
	var carried_meta := state.meta().duplicate(true)
	var state2 := sim.create_life("Heir", "ordinary", 502, now_base, carried_meta)
	var lp := int(state2.meta().get("legacy", {}).get("legacy_points", 0))
	_check(lp == int(rep.get("total_lp", 0)) and lp >= 1, "Legacy Points persist into new_life")
	sim.take_job("service_barista")
	var before_cash := econ.cash(state2)
	sim.work_shift(now_base)
	var earned := econ.cash(state2) - before_cash
	var expected_min := 70000 * (100 + lp * 5) / 100
	_check(earned >= expected_min, "Legacy bonus boosts Barista shift pay (+%d%%): got %d" % [lp * 5, earned])

	# 2. Career -> Business +20% synergy & Income-Scaled Goals (1.5x / 3x)
	var t2 := _new_engine(503)
	var econ2: EconomyService = t2["econ"]
	var sim2: SimulationEngine = t2["sim"]
	var s2: GameState = t2["state"]
	s2.run()["cash_paise"] = 50000000
	econ2.buy_business(s2, "freelance_agency")
	var base_net := econ2.business_net_for(db.business_by_id["freelance_agency"], s2.run()["businesses"]["freelance_agency"], s2)
	s2.run()["career"]["job_id"] = "creative_junior"
	_check(econ2.has_career_synergy(s2, "freelance_agency"), "creative job grants Freelance Agency synergy")
	var syn_net := econ2.business_net_for(db.business_by_id["freelance_agency"], s2.run()["businesses"]["freelance_agency"], s2)
	_check(syn_net == base_net * 120 / 100, "career synergy adds exactly +20%% business net (%d -> %d)" % [base_net, syn_net])
	var gv := sim2.goal_views(now_base)
	var daily_r := int(gv["daily"][0]["reward_paise"])
	var weekly_r := int(gv["weekly"][0]["reward_paise"])
	_check(daily_r >= sim2.daily_income_reference() * 15 / 10, "daily goal reward scales to 1.5x daily income")
	_check(weekly_r >= sim2.daily_income_reference() * 3, "weekly goal reward scales to 3.0x daily income")

	# 3. Event pity timer, FTUE action #2 trigger, pool recycling & Reigns affects tags
	var t3 := _new_engine(504)
	var sim3: SimulationEngine = t3["sim"]
	var s3: GameState = t3["state"]
	db.balance["events"]["chance_bps"] = 3000
	s3.run()["energy_milli"] = 100000
	sim3.perform_action("self_study", now_base)
	s3.run()["energy_milli"] = 100000
	sim3.perform_action("self_study", now_base)
	var pev := sim3.pending_event_view()
	_check(not pev.is_empty(), "FTUE guarantees first Turning Point by action #2")
	_check(pev.get("choices", [])[0].has("affects"), "Turning Point choice exposes Reigns-style affects tags")
	db.balance["events"]["chance_bps"] = 0


func _test_iteration2_polish() -> void:
	# 1. preview_legacy_points() read-only preview
	var t := _new_engine(601)
	var econ: EconomyService = t["econ"]
	var sim: SimulationEngine = t["sim"]
	var s: GameState = t["state"]
	s.run()["cash_paise"] = 15000000 # ₹1.5L
	var prev := sim.preview_legacy_points()
	_check(int(prev.get("lp_earned", 0)) >= 1 and not sim.is_life_over(), "preview_legacy_points returns >=1 LP without ending life")

	# 2. Savings auto-covers daily living bills (0 debt, 0 broke_days)
	var t2 := _new_engine(602)
	var econ2: EconomyService = t2["econ"]
	var sim2: SimulationEngine = t2["sim"]
	var s2: GameState = t2["state"]
	s2.run()["cash_paise"] = 0
	s2.run()["savings_paise"] = 500000 # ₹5,000 in savings
	var adv := sim2.advance_day(now_base + 60)
	_check(int(s2.run().get("liabilities_paise", 0)) == 0, "savings auto-covers daily bills with 0 debt")
	_check(int(s2.run().get("broke_days", 0)) == 0, "savings auto-cover keeps broke_days at 0")
	_check(econ2.savings(s2) == 485000, "savings deducted ₹150 living cost cleanly")
	_check(str(adv.get("message", "")).find("Auto-covered") != -1, "morning note reports auto-covered savings")

	# 3. buy_business() completes onboarding_step = 3
	var t3 := _new_engine(603)
	var sim3: SimulationEngine = t3["sim"]
	var s3: GameState = t3["state"]
	s3.world()["onboarding_step"] = 1
	s3.run()["cash_paise"] = 5000000
	var bres := sim3.buy_business("freelance_agency")
	_check(bool(bres.get("ok", false)) and int(s3.world().get("onboarding_step", 0)) == 3, "buy_business auto-completes onboarding_step to 3")

	# 4. (Trait) vs (Skill) disambiguation in requirements_for_job()
	var t4 := _new_engine(604)
	var sim4: SimulationEngine = t4["sim"]
	var s4: GameState = t4["state"]
	s4.run()["attributes"]["creativity"] = 10
	s4.run()["skills"]["creativity"] = 5
	var req := sim4.requirements_for_job("creative_director")
	var req_str := ", ".join(req.get("missing", []))
	_check(req_str.find("Creativity (Trait)") != -1 and req_str.find("Creativity (Skill)") != -1, "requirements_for_job disambiguates Creativity (Trait) vs (Skill): " + req_str)

	# 5. partner_dialogue() context-aware quotes
	var t5 := _new_engine(605)
	var sim5: SimulationEngine = t5["sim"]
	var s5: GameState = t5["state"]
	sim5.relationship_action("meet", now_base)
	var q_fresh := sim5.partner_dialogue()
	_check(not q_fresh.is_empty(), "partner_dialogue returns warm stage quote")
	s5.world()["sim_seconds"] = SimulationEngine.DAY_SECONDS * 3
	s5.run()["relationship"]["last_interaction_day"] = 0
	var q_neglect := sim5.partner_dialogue()
	_check(not q_neglect.is_empty() and q_neglect != q_fresh, "partner_dialogue shifts on neglect")

	# 6. Executive Dividend (+15% of passive_per_day) on Work Shift when owning >= 1 business
	var t6 := _new_engine(606)
	var econ6: EconomyService = t6["econ"]
	var sim6: SimulationEngine = t6["sim"]
	var s6: GameState = t6["state"]
	s6.run()["cash_paise"] = 5000000
	sim6.take_job("service_barista")
	var pay_no_biz := int(sim6.effective_shift_pay_paise().get("total", 0))
	sim6.buy_business("freelance_agency")
	var pay_with_biz := sim6.effective_shift_pay_paise()
	var expected_exec := econ6.passive_per_day(s6) * 15 / 100
	_check(int(pay_with_biz.get("exec_bonus", 0)) == expected_exec and expected_exec > 0, "Executive Dividend adds +15%% passive_per_day (%d)" % expected_exec)
	_check(int(pay_with_biz.get("total", 0)) == pay_no_biz + expected_exec, "total shift pay includes Executive Dividend")

	# 7. Progressive disclosure unlock_stage() progression 0 -> 1 -> 2 -> 3 -> 4
	var t7 := _new_engine(607)
	var sim7: SimulationEngine = t7["sim"]
	var s7: GameState = t7["state"]
	s7.run()["cash_paise"] = 100000 # ₹1,000 (ordinary start)
	_check(sim7.unlock_stage() == 0, "fresh Day 1 starts at unlock_stage 0")
	sim7.perform_action("side_hustle", now_base)
	_check(sim7.unlock_stage() == 1, "first action unlocks stage 1 (+ DAY)")
	sim7.advance_day(now_base + 60)
	_check(sim7.unlock_stage() == 2, "Day 2 unlocks stage 2 (Workout, Self-Study & Career)")
	sim7.advance_day(now_base + 120)
	_check(sim7.unlock_stage() == 3, "Day 3 unlocks stage 3 (Empire & NEXT GOAL)")
	sim7.advance_day(now_base + 180)
	_check(sim7.unlock_stage() == 4, "Day 4 unlocks stage 4 (full game)")
	s7.meta()["legacy"]["lives_completed"] = 1
	var s8 := sim7.create_life("Veteran", "ordinary", 608, now_base, s7.meta())
	_check(sim7.unlock_stage() == 4 and s8 != null, "reborn Life #2+ skips directly to unlock_stage 4")


func _test_iteration2_progressive_ux() -> void:
	# 1. Welcome Back 5-minute threshold & meaningful reward gate
	var t := _new_engine(701)
	var sim: SimulationEngine = t["sim"]
	var s: GameState = t["state"]
	s.run()["cash_paise"] = 100000
	var s1m := sim.advance_to(now_base + 60, 60)
	_check(not bool(s1m.get("offline_relevant", true)), "1-minute gap never triggers Welcome Back modal")
	var s4m := sim.advance_to(now_base + 60 + 240, 300)
	_check(not bool(s4m.get("offline_relevant", true)), "4-minute gap stays below 5-min Welcome Back threshold")
	var s5m_small := sim.advance_to(now_base + 60 + 240 + 300, 300)
	_check(not bool(s5m_small.get("offline_relevant", true)), "5-minute gap with tiny stipend (< ₹50) does not pop Welcome Back")
	var s10m := sim.advance_to(now_base + 60 + 240 + 300 + 600, 300)
	_check(bool(s10m.get("offline_relevant", false)), "10-minute gap triggers Welcome Back modal")

	# 2. Stage-aware Chapter 1 / 2 / 3 milestones + opening feed badges
	var t2 := _new_engine(702)
	var sim2: SimulationEngine = t2["sim"]
	var s2: GameState = t2["state"]
	s2.run()["cash_paise"] = 100000
	var m0 := sim2.next_milestone()
	_check(str(m0.get("overline", "")) == "CHAPTER 1 · FIRST PAYCHECK", "Stage 0 milestone shows Chapter 1 First Paycheck")
	var feed0: Array = s2.run().get("feed", [])
	_check(feed0.size() >= 1 and not (feed0[0].get("badges", []) as Array).is_empty(), "create_life seeds arrival beat with inline badges")
	sim2.apply_intro_choice("barista", now_base)
	var feed_intro: Array = s2.run().get("feed", [])
	_check(feed_intro.size() >= 2 and not (feed_intro[feed_intro.size() - 1].get("badges", []) as Array).is_empty(), "Day 1 intro choice appends second feed beat with badges")
	sim2.work_shift(now_base)
	var m1 := sim2.next_milestone()
	_check(str(m1.get("overline", "")) == "CHAPTER 2 · UNLOCK TOMORROW" and bool(m1.get("ready", false)), "Stage 1 milestone shows gold Chapter 2 Unlock Tomorrow")
	sim2.advance_day(now_base + 60)
	var m2 := sim2.next_milestone()
	_check(str(m2.get("overline", "")) == "CHAPTER 3 · BUILD YOUR EMPIRE", "Stage 2 milestone shows Chapter 3 Build Your Empire")

	# 3. Guaranteed early narrative cadence: Day 1 Action #2, Day 2, and Day 3
	var t3 := _new_engine(703)
	var sim3: SimulationEngine = t3["sim"]
	var s3: GameState = t3["state"]
	s3.run()["cash_paise"] = 500000
	db.balance["events"]["chance_bps"] = 3000
	sim3.take_job("service_barista")
	sim3.work_shift(now_base)
	if not sim3.pending_event_view().is_empty():
		sim3.resolve_event(0, now_base)
		s3.run()["event_count"] = 0
		s3.world()["event_cooldown"] = 0
	s3.run()["energy_milli"] = 100000
	sim3.work_shift(now_base)
	var ev_d1 := sim3.pending_event_view()
	_check(not ev_d1.is_empty() and SimulationEngine.EARLY_EVENT_IDS.has(str(ev_d1.get("id", ""))), "Day 1 Shift #2 triggers relatable early event (%s)" % str(ev_d1.get("id", "")))
	sim3.resolve_event(0, now_base)
	# Force cooldown high to prove Day 2 bypasses event_cooldown
	s3.world()["event_cooldown"] = 3
	var d2_res := sim3.advance_day(now_base + 60)
	var ev_d2: Dictionary = d2_res.get("event", {})
	_check(not ev_d2.is_empty() and SimulationEngine.EARLY_EVENT_IDS.has(str(ev_d2.get("id", ""))), "Day 2 force-triggers unseen early event bypassing cooldown (%s)" % str(ev_d2.get("id", "")))
	sim3.resolve_event(0, now_base + 60)
	s3.world()["event_cooldown"] = 3
	var d3_res := sim3.advance_day(now_base + 120)
	var ev_d3: Dictionary = d3_res.get("event", {})
	_check(not ev_d3.is_empty() and SimulationEngine.EARLY_EVENT_IDS.has(str(ev_d3.get("id", ""))) and str(ev_d3.get("id", "")) != str(ev_d2.get("id", "")), "Day 3 force-triggers distinct unseen early event (%s)" % str(ev_d3.get("id", "")))
	db.balance["events"]["chance_bps"] = 0


func _clean_test_dir() -> void:
	var absolute := ProjectSettings.globalize_path(test_root)
	if DirAccess.dir_exists_absolute(absolute):
		for file in DirAccess.get_files_at(absolute):
			DirAccess.remove_absolute(absolute.path_join(file))
		DirAccess.remove_absolute(absolute)


func _check(condition: bool, message: String) -> void:
	if condition:
		passed += 1
		print("  ok  " + message)
	else:
		failed += 1
		failures.append(message)
		print("  FAIL " + message)
