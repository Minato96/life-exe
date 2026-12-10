class_name SimulationEngine
extends RefCounted

## Deterministic, headless life + economy simulation. All time is injected;
## all money goes through EconomyService; all content comes from ContentDB.
## UI must not duplicate or override any rule in this file.

const DAY_SECONDS := 86400
const MAX_FEED := 30
const MAX_EVENT_HISTORY := 8
const EARLY_EVENT_IDS := ["chai_stall_tip", "freelance_gig", "mentor_coffee", "old_friend", "street_festival", "gym_bro_bet"]

var content: ContentDB
var economy: EconomyService
var state: GameState


func _init(content_db: ContentDB, economy_service: EconomyService) -> void:
	content = content_db
	economy = economy_service


# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

func create_life(player_name: String, background_id: String, seed: int, now_unix: int, prev_meta: Dictionary = {}) -> GameState:
	var bg: Dictionary = content.background_by_id.get(background_id, {})
	if bg.is_empty():
		bg = content.backgrounds[0]
		background_id = str(bg.get("id", "ordinary"))
	var clean_name := player_name.strip_edges()
	if clean_name.is_empty():
		clean_name = "Alex"
	if clean_name.length() > 24:
		clean_name = clean_name.substr(0, 24)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var attrs: Dictionary = {}
	for attr in ContentDB.REQUIRED_ATTRIBUTES:
		var pair: Array = bg.get("attribute_ranges", {}).get(attr, [50, 50])
		attrs[attr] = rng.randi_range(int(pair[0]), int(pair[1]))
	var skills: Dictionary = {}
	for skill in content.skills:
		skills[str(skill.get("id", ""))] = 0
	for skill_id in bg.get("starting_skills", {}):
		skills[str(skill_id)] = clampi(int(bg["starting_skills"][skill_id]), 0, 100)
	var businesses: Dictionary = {}
	for biz in content.businesses:
		businesses[str(biz.get("id", ""))] = {
			"owned": false, "upgrade_level": 0, "employees": [],
			"book_value_paise": 0, "reputation": 0,
		}
	var properties: Dictionary = {}
	for prop in content.properties:
		properties[str(prop.get("id", ""))] = {
			"owned": false, "purchase_price_paise": 0, "purchased_sim_second": 0,
		}
	var data := {
		"run": {
			"name": clean_name,
			"background_id": background_id,
			"seed": seed,
			"attributes": attrs,
			"skills": skills,
			"cash_paise": int(bg.get("cash_paise", 0)),
			"savings_paise": 0,
			"pending_income_paise": 0,
			"pending_source": "",
			"energy_milli": 0,
			"career": {"job_id": "", "career_xp": 0, "total_shifts": 0, "total_earnings_paise": 0},
			"businesses": businesses,
			"properties": properties,
			"relationship": {
				"active": false, "name": "", "affection": 0, "trust": 0,
				"compatibility": 0, "stage": 0, "met_sim_second": 0,
			},
			"achievements": [],
			"actions_taken": 0,
			"work_shifts": 0,
			"shifts_today": 0,
			"upgrade_count": 0,
			"event_count": 0,
			"lifetime_earned_paise": 0,
			"lifetime_spent_paise": 0,
			"liabilities_paise": 0,
			"streak_days": 0,
			"last_day_actions": 0,
			"life_over": false,
			"end_reason": "",
			"end_headline": "",
			"end_summary": "",
			"broke_days": 0,
			"critical_health_days": 0,
			"peak_net_worth_paise": int(bg.get("cash_paise", 0)),
			"peak_job_title": "",
			"highest_rank_tier": 1,
			"lp_awarded": false,
			"lp_earned_this_life": 0,
			"feed": [],
		},
		"world": {
			"sim_seconds": 0,
			"started_at_unix": now_unix,
			"delayed_effects": [],
			"event_history": [],
			"event_attempt": 0,
			"event_cooldown": 0,
			"event_miss_streak": 0,
			"pending_event": {},
			"tutorial_seen": false,
			"onboarding_step": 0,
		},
		"meta": {
			"currency": str(prev_meta.get("currency", "INR")),
			"sound": bool(prev_meta.get("sound", true)),
			"music": bool(prev_meta.get("music", true)),
			"haptics": bool(prev_meta.get("haptics", true)),
			"reduced_motion": bool(prev_meta.get("reduced_motion", false)),
			"ledger": [],
			"created_at_unix": now_unix,
			"save_count": 0,
			"goals": _new_goals(now_unix),
			"legacy": _normalized_legacy(prev_meta.get("legacy", {})),
		},
		"clock": {
			"last_tick_unix": now_unix,
			"income_remainder": 0,
			"last_interest_day": 0,
			"interest_remainder": 0,
			"energy_remainder": 0,
			"anomalies": 0,
		},
	}
	state = GameState.new(data)
	var run := state.run()
	run["energy_milli"] = max_energy_milli(state)
	_update_peaks(true)
	var start_cash := int(bg.get("cash_paise", 0))
	_feed(
		"Age 18 · %s — Stepping out with %s and a point to prove." % [str(bg.get("name", "Ordinary")), format_inr(start_cash)],
		"system",
		[{"text": "Age 18", "kind": "system"}, {"text": format_inr(start_cash), "kind": "wealth"}]
	)
	return state


func ensure_defaults(target: GameState) -> void:
	state = target
	var run := state.run()
	var world := state.world()
	var meta := state.meta()
	var clock := state.clock()
	if run.is_empty():
		run["attributes"] = {}
		run["skills"] = {}
		run["cash_paise"] = 0
		run["savings_paise"] = 0
		run["pending_income_paise"] = 0
		run["name"] = "Alex"
		run["background_id"] = "ordinary"
		run["seed"] = 1
		run["career"] = {"job_id": "", "career_xp": 0, "total_shifts": 0, "total_earnings_paise": 0}
		run["businesses"] = {}
		run["properties"] = {}
		run["achievements"] = []
		run["feed"] = []
		run["relationship"] = {"active": false, "name": "", "affection": 0, "trust": 0, "compatibility": 0, "stage": 0, "met_sim_second": 0}
		run["energy_milli"] = 0
		run["actions_taken"] = 0
		run["work_shifts"] = 0
		run["upgrade_count"] = 0
		run["event_count"] = 0
		run["lifetime_earned_paise"] = 0
		run["lifetime_spent_paise"] = 0
		run["liabilities_paise"] = 0
	if not (run.get("attributes") is Dictionary):
		run["attributes"] = {}
	for attr in ContentDB.REQUIRED_ATTRIBUTES:
		if not run["attributes"].has(attr):
			run["attributes"][attr] = 50
	if not (run.get("skills") is Dictionary):
		run["skills"] = {}
	for skill in ContentDB.REQUIRED_SKILLS:
		if not run["skills"].has(skill):
			run["skills"][skill] = 0
	if not run.has("cash_paise"):
		run["cash_paise"] = 0
	if not run.has("savings_paise"):
		run["savings_paise"] = 0
	if not run.has("pending_income_paise"):
		run["pending_income_paise"] = 0
	if not (run.get("career") is Dictionary):
		run["career"] = {"job_id": "", "career_xp": 0, "total_shifts": 0, "total_earnings_paise": 0}
	if not (run.get("businesses") is Dictionary):
		run["businesses"] = {}
	for biz in content.businesses:
		var biz_id := str(biz.get("id", ""))
		if not run["businesses"].has(biz_id):
			run["businesses"][biz_id] = {"owned": false, "upgrade_level": 0, "employees": [], "book_value_paise": 0, "reputation": 0}
		else:
			var biz_state: Dictionary = run["businesses"][biz_id]
			if not biz_state.has("employees"):
				biz_state["employees"] = []
			if not biz_state.has("book_value_paise"):
				biz_state["book_value_paise"] = int(biz.get("cost_paise", 0)) if bool(biz_state.get("owned", false)) else 0
			if not biz_state.has("reputation"):
				biz_state["reputation"] = int(biz.get("base_reputation", 0)) if bool(biz_state.get("owned", false)) else 0
	if not (run.get("properties") is Dictionary):
		run["properties"] = {}
	for prop in content.properties:
		var prop_id := str(prop.get("id", ""))
		if not run["properties"].has(prop_id):
			run["properties"][prop_id] = {"owned": false, "purchase_price_paise": 0, "purchased_sim_second": 0}
	if not (run.get("relationship") is Dictionary):
		run["relationship"] = {"active": false, "name": "", "affection": 0, "trust": 0, "compatibility": 0, "stage": 0, "met_sim_second": 0}
	if not run["relationship"].has("compatibility"):
		run["relationship"]["compatibility"] = 0
	if not (run.get("achievements") is Array):
		run["achievements"] = []
	if not (run.get("feed") is Array):
		run["feed"] = []
	for key in ["actions_taken", "work_shifts", "upgrade_count", "event_count", "lifetime_earned_paise", "lifetime_spent_paise", "liabilities_paise", "streak_days", "last_day_actions", "broke_days", "critical_health_days", "peak_net_worth_paise"]:
		if not run.has(key):
			run[key] = 0
	if not run.has("highest_rank_tier"):
		run["highest_rank_tier"] = 1
	if not run.has("lp_awarded"):
		run["lp_awarded"] = false
	if not run.has("lp_earned_this_life"):
		run["lp_earned_this_life"] = 0
	if not run.has("shifts_today"):
		run["shifts_today"] = 0
	if not run.has("life_over"):
		run["life_over"] = false
	for skey in ["end_reason", "end_headline", "end_summary", "peak_job_title"]:
		if not run.has(skey):
			run[skey] = ""
	if world.is_empty():
		world["sim_seconds"] = 0
		world["started_at_unix"] = int(Time.get_unix_time_from_system())
	if not world.has("delayed_effects"):
		world["delayed_effects"] = []
	if not world.has("event_history"):
		world["event_history"] = []
	if not world.has("pending_event"):
		world["pending_event"] = {}
	for key in ["event_attempt", "event_cooldown", "event_miss_streak", "sim_seconds"]:
		if not world.has(key):
			world[key] = 0
	if not world.has("onboarding_step"):
		world["onboarding_step"] = 3 if (int(run.get("actions_taken", 0)) >= 2 or int(world.get("sim_seconds", 0)) >= DAY_SECONDS * 2) else 0
	if meta.is_empty():
		meta["currency"] = "INR"
		meta["sound"] = true
		meta["music"] = true
		meta["haptics"] = true
		meta["reduced_motion"] = false
	if not meta.has("ledger"):
		meta["ledger"] = []
	if not meta.has("goals"):
		meta["goals"] = _new_goals(int(Time.get_unix_time_from_system()))
	meta["legacy"] = _normalized_legacy(meta.get("legacy", {}))
	if clock.is_empty():
		clock["last_tick_unix"] = int(Time.get_unix_time_from_system())
	for key in ["income_remainder", "last_interest_day", "interest_remainder", "energy_remainder", "anomalies"]:
		if not clock.has(key):
			clock[key] = 0
	if not clock.has("last_tick_unix") or int(clock["last_tick_unix"]) <= 0:
		clock["last_tick_unix"] = int(Time.get_unix_time_from_system())
	run["energy_milli"] = clampi(int(run.get("energy_milli", max_energy_milli(state))), 0, max_energy_milli(state))


# ---------------------------------------------------------------------------
# Clock, offline progression, age
# ---------------------------------------------------------------------------

func max_energy_milli(target: GameState = null) -> int:
	var s := target if target != null else state
	var base := int(content.balance.get("energy", {}).get("max_milli", 100000))
	var health := int(s.run().get("attributes", {}).get("health", 100))
	return maxi(10000, base * (700 + health * 3) / 1000)


func advance_to(now_unix: int, summary_threshold_seconds: int = 300) -> Dictionary:
	## Settle all elapsed time mathematically. This function is idempotent for
	## the same `now_unix`: calling it twice cannot pay the interval twice.
	if state == null:
		return {}
	ensure_defaults(state)
	_ensure_goal_period(state, now_unix)
	var clock := state.clock()
	var world := state.world()
	var run := state.run()
	var last_tick := int(clock.get("last_tick_unix", now_unix))
	var elapsed := now_unix - last_tick
	var anomaly := false
	var capped := false
	var delayed_notes: Array = []
	var achievements: Array = []
	var cap_hours := int(content.balance.get("offline_cap_hours", 6))
	var eff_bps := int(content.balance.get("offline_efficiency_bps", 3500))
	var summary := {
		"elapsed_real_seconds": 0,
		"elapsed_game_days": 0.0,
		"capped": false,
		"clock_anomaly": false,
		"business_revenue_paise": 0,
		"business_operating_paise": 0,
		"wages_paise": 0,
		"property_rent_paise": 0,
		"property_maintenance_paise": 0,
		"savings_interest_paise": 0,
		"offline_stipend_paise": 0,
		"offline_stipend_label": "",
		"offline_cap_hours": cap_hours,
		"offline_efficiency_pct": eff_bps / 100,
		"net_pending_paise": 0,
		"energy_gained_milli": 0,
		"delayed_notes": [],
		"achievements": [],
		"age": age_string(),
		"offline_relevant": false,
	}
	if elapsed < 0:
		anomaly = true
		elapsed = 0
		clock["anomalies"] = int(clock.get("anomalies", 0)) + 1
		clock["last_tick_unix"] = now_unix
		_feed("Clock moved backwards. No progress was granted for this interval.", "warning")
		summary["clock_anomaly"] = true
		summary["age"] = age_string()
		return summary
	if elapsed == 0:
		clock["last_tick_unix"] = now_unix
		return summary

	var is_offline_gap := elapsed >= 60
	var cap_seconds := cap_hours * 3600
	if elapsed > cap_seconds:
		capped = true
		elapsed = cap_seconds

	var old_energy := int(run.get("energy_milli", 0))
	var max_energy := max_energy_milli(state)
	var game_seconds := 0

	if not is_offline_gap:
		# Active foreground tick: normal live clock, 100% passive accrual, normal energy regen.
		var seconds_per_day := maxi(1, int(content.balance.get("seconds_per_game_day", 60)))
		game_seconds = int(elapsed) * DAY_SECONDS / seconds_per_day
		world["sim_seconds"] = int(world.get("sim_seconds", 0)) + game_seconds
		var health := int(run.get("attributes", {}).get("health", 50))
		var regen_base := int(content.balance.get("energy", {}).get("regen_base_milli_per_day", 8000))
		var regen_health := int(content.balance.get("energy", {}).get("regen_per_health_milli", 40))
		var regen_per_day: int = regen_base + regen_health * health
		var energy_num: int = regen_per_day * game_seconds + int(clock.get("energy_remainder", 0))
		var energy_gain: int = energy_num / DAY_SECONDS
		clock["energy_remainder"] = energy_num % DAY_SECONDS
		run["energy_milli"] = mini(max_energy, old_energy + energy_gain)
		summary["energy_gained_milli"] = int(run["energy_milli"]) - old_energy

		var passive := economy.accrue_passive(state, game_seconds)
		summary["business_revenue_paise"] = int(passive.get("business_revenue", 0))
		summary["business_operating_paise"] = int(passive.get("business_operating", 0))
		summary["wages_paise"] = int(passive.get("wages", 0))
		summary["property_rent_paise"] = int(passive.get("property_rent", 0))
		summary["property_maintenance_paise"] = int(passive.get("property_maintenance", 0))
		summary["savings_interest_paise"] = int(passive.get("savings_interest", 0))
		summary["net_pending_paise"] = int(passive.get("net", 0))
	else:
		# Decoupled Offline Vault: ZERO silent aging (0 sim_seconds added!),
		# full energy recharge in 30 real min, 6h @ 35% vault accrual + employed/hustle stipend.
		var offline_energy_gain := max_energy * elapsed / 1800
		run["energy_milli"] = mini(max_energy, old_energy + offline_energy_gain)
		summary["energy_gained_milli"] = int(run["energy_milli"]) - old_energy

		var offline_sec_per_day := maxi(60, int(content.balance.get("offline_seconds_per_game_day", 900)))
		var vault_game_seconds: int = int(elapsed) * DAY_SECONDS * eff_bps / (offline_sec_per_day * 10000)
		var passive := economy.accrue_passive(state, vault_game_seconds)
		summary["business_revenue_paise"] = int(passive.get("business_revenue", 0))
		summary["business_operating_paise"] = int(passive.get("business_operating", 0))
		summary["wages_paise"] = int(passive.get("wages", 0))
		summary["property_rent_paise"] = int(passive.get("property_rent", 0))
		summary["property_maintenance_paise"] = int(passive.get("property_maintenance", 0))
		summary["savings_interest_paise"] = int(passive.get("savings_interest", 0))
		var net_total := int(passive.get("net", 0))

		if economy.owned_business_count(state) == 0:
			var job := current_job()
			var stipend := 0
			var stipend_label := ""
			if not job.is_empty():
				stipend = int(job.get("salary_paise_per_day", 0)) * eff_bps * elapsed / (10000 * 3600)
				stipend_label = "Auto-Shift Stipend"
			else:
				var hr_rate := int(content.balance.get("offline_unemployed_stipend_paise_per_hour", 10000))
				stipend = hr_rate * elapsed / 3600
				stipend_label = "Side-Hustle Tips"
			var lp_pct := legacy_bonus_pct()
			if stipend > 0 and lp_pct > 0:
				stipend = stipend * (100 + lp_pct) / 100
			if stipend > 0:
				economy.add_pending(state, stipend, stipend_label)
				summary["offline_stipend_paise"] = stipend
				summary["offline_stipend_label"] = stipend_label
				net_total += stipend
		summary["net_pending_paise"] = net_total

	delayed_notes = _process_delayed_effects(state)
	if elapsed >= maxi(60, summary_threshold_seconds) and state.world().get("pending_event", {}).is_empty() and int(state.world().get("event_cooldown", 0)) <= 0:
		var offline_event := _roll_event()
		if not offline_event.is_empty():
			summary["event_triggered"] = offline_event.get("id", "")
	achievements = _evaluate_achievements(state)
	clock["last_tick_unix"] = now_unix
	summary["elapsed_real_seconds"] = elapsed
	summary["elapsed_game_days"] = float(game_seconds) / float(DAY_SECONDS)
	summary["capped"] = capped
	summary["clock_anomaly"] = anomaly
	summary["delayed_notes"] = delayed_notes
	summary["achievements"] = achievements
	summary["age"] = age_string()
	var min_show := maxi(300, int(content.balance.get("offline_summary_min_seconds", 300)))
	var meaningful := int(summary["net_pending_paise"]) >= 5000 or elapsed >= 600 or not delayed_notes.is_empty()
	summary["offline_relevant"] = is_offline_gap and elapsed >= min_show and meaningful
	return summary


func advance_day(now_unix: int) -> Dictionary:
	## Active player-triggered "+ DAY" turn (BitLife-style day lever).
	## Advances 1 full game day, restores overnight energy, applies real daily
	## living costs & stat decay, updates momentum streak, checks Game Over / warnings,
	## accrues passive income, and rolls for high-impact life events.
	if state == null:
		return {"ok": false, "message": "No active life.", "event": {}, "achievements": [], "goals": []}
	ensure_defaults(state)
	if is_life_over():
		return _failure("This life has ended. View your legacy to start a new life.")
	_ensure_goal_period(state, now_unix)
	if not state.world().get("pending_event", {}).is_empty():
		return {"ok": false, "message": "Resolve the active life event first.", "event": {}, "achievements": [], "goals": []}

	var world := state.world()
	var run := state.run()
	var clock := state.clock()
	world["sim_seconds"] = int(world.get("sim_seconds", 0)) + DAY_SECONDS
	clock["last_tick_unix"] = now_unix
	run["shifts_today"] = 0
	if int(world.get("onboarding_step", 0)) <= 1:
		world["onboarding_step"] = 2

	# 1. Momentum Streak (+5%/day pay bonus + 5-day cash milestone!)
	var actions_now := int(run.get("actions_taken", 0))
	var last_day_actions := int(run.get("last_day_actions", 0))
	var streak_bonus_cash := 0
	if actions_now > last_day_actions:
		run["streak_days"] = int(run.get("streak_days", 0)) + 1
		var st := int(run["streak_days"])
		if st > 0 and st % 5 == 0:
			streak_bonus_cash = mini(250000, 50000 * (st / 5))
			economy.earn_cash(state, streak_bonus_cash, "%d-day streak bonus" % st)
			_change_attribute(state, "happiness", 3)
	else:
		run["streak_days"] = 0
	run["last_day_actions"] = actions_now

	# 2. Overnight Rest & Burnout Check (only if pushed below 10 EN!)
	var old_energy := int(run.get("energy_milli", 0))
	var max_e := max_energy_milli(state)
	var overworked := old_energy < 10000 and actions_now > last_day_actions
	var rest_gain := maxi(50000, max_e * 65 / 100)
	run["energy_milli"] = mini(max_e, old_energy + rest_gain)
	var energy_gained := int(run["energy_milli"]) - old_energy

	# 3. Daily Living Costs & Realistic Stat Decay (Real tension!)
	var day_notes: Array[String] = []
	var living_cost := 15000 # ₹150/day baseline living cost
	if economy.cash(state) >= living_cost:
		economy.spend_cash(state, living_cost, "Daily living expenses")
		run["broke_days"] = 0
	elif economy.savings(state) >= living_cost:
		economy.withdraw_savings(state, living_cost)
		economy.spend_cash(state, living_cost, "Daily living expenses (auto-covered from Savings)")
		run["broke_days"] = 0
		day_notes.append("Auto-covered %s bills from Savings" % format_inr(living_cost))
	else:
		run["liabilities_paise"] = int(run.get("liabilities_paise", 0)) + living_cost
		run["broke_days"] = int(run.get("broke_days", 0)) + 1
		_change_attribute(state, "happiness", -3)
		day_notes.append("Unpaid daily bills added to debt (-3 Mood)")

	# Health & Mood decay
	var health_delta := -1
	var mood_delta := -2
	if overworked:
		health_delta -= 2
		mood_delta -= 2
		day_notes.append("Pushed past your limit — burnout hit (-3 Health, -4 Mood)")
	_change_attribute(state, "health", health_delta)

	# Partner support vs loneliness / neglect
	var rel: Dictionary = run.get("relationship", {})
	if bool(rel.get("active", false)):
		var days_since_rel := life_days() - int(rel.get("last_interaction_day", life_days()))
		if days_since_rel >= 2:
			rel["affection"] = clampi(int(rel.get("affection", 0)) - 3, 0, 100)
			rel["trust"] = clampi(int(rel.get("trust", 0)) - 1, 0, 100)
			run["relationship"] = rel
			day_notes.append("%s felt ignored (-3 Affection)" % str(rel.get("name", "Partner")))
		elif int(rel.get("stage", 0)) >= 2 and int(rel.get("affection", 0)) >= 55:
			mood_delta += 2
	_change_attribute(state, "happiness", mood_delta)

	# Reputation fades slowly if unemployed & idle
	var has_job := not str(run.get("career", {}).get("job_id", "")).is_empty()
	if not has_job and economy.owned_business_count(state) == 0 and life_days() % 2 == 0:
		_change_attribute(state, "reputation", -1)

	# 4. Passive Income & Delayed Consequences
	var passive := economy.accrue_passive(state, DAY_SECONDS)
	var net_passive := int(passive.get("net", 0))
	var delayed_notes := _process_delayed_effects(state)

	# 5. Check Game Over / Life-Ending Stakes (Fair warnings first!)
	var ended_now := _evaluate_life_end_conditions(day_notes)

	# 6. Roll for a Life Event (Slot-machine anticipation — boosted on +DAY!)
	var event_view := {}
	if not ended_now:
		if int(world.get("event_cooldown", 0)) > 0:
			world["event_cooldown"] = maxi(0, int(world.get("event_cooldown", 0)) - 1)
		var cur_day := life_days()
		if (cur_day == 1 or cur_day == 2) and world.get("pending_event", {}).is_empty():
			var early_ev := _trigger_early_event(true)
			if not early_ev.is_empty():
				event_view = pending_event_view()
		elif world.get("pending_event", {}).is_empty() and int(world.get("event_cooldown", 0)) <= 0:
			var ev := _roll_event(4000)
			if not ev.is_empty():
				event_view = pending_event_view()

	var rank_up := _update_peaks()
	var achievements := _evaluate_achievements(state)
	var goals: Array = []
	var day_num := life_days() + 1
	var streak := int(run.get("streak_days", 0))
	var msg := ("Day %d — Woke up refreshed (+%d Energy, -₹150 living)." % [day_num, energy_gained / 1000]) if energy_gained > 0 else ("Day %d — A fresh morning begins (-₹150 living)." % day_num)
	if streak_bonus_cash > 0:
		msg = "Day %d — 🔥 %d-day streak bonus +%s!" % [day_num, streak, format_inr(streak_bonus_cash)]
	elif net_passive > 0:
		msg = "Day %d — Your block earned +%s overnight." % [day_num, format_inr(net_passive)]
	if not day_notes.is_empty():
		msg = "Day %d — %s." % [day_num, str(day_notes[0])]
	var day_badges: Array = [{"text": "Day %d" % day_num, "kind": "system"}]
	if streak_bonus_cash > 0:
		day_badges.append({"text": "+" + format_inr(streak_bonus_cash), "kind": "wealth"})
	elif net_passive > 0:
		day_badges.append({"text": "+" + format_inr(net_passive), "kind": "wealth"})
	_feed(msg, "warning" if not day_notes.is_empty() else "system", day_badges)
	return {
		"ok": true,
		"message": msg,
		"energy_gained_milli": energy_gained,
		"net_pending_paise": net_passive,
		"streak_days": streak,
		"streak_bonus_cash": streak_bonus_cash,
		"rank_up": rank_up,
		"life_over": ended_now,
		"legacy": legacy_report() if ended_now else {},
		"day_notes": day_notes,
		"delayed_notes": delayed_notes,
		"event": event_view,
		"achievements": achievements,
		"goals": goals,
	}


func life_days() -> int:
	return int(state.world().get("sim_seconds", 0)) / DAY_SECONDS


func age_years() -> int:
	var start_age := int(content.balance.get("starting_age", 18))
	return start_age + life_days() / 365


func age_string() -> String:
	var start_age := int(content.balance.get("starting_age", 18))
	var days := life_days()
	return "%dy %dm" % [start_age + days / 365, (days % 365) / 30]


# ---------------------------------------------------------------------------
# Player actions
# ---------------------------------------------------------------------------

func can_perform_action(action_id: String) -> Dictionary:
	if not state.world().get("pending_event", {}).is_empty():
		return {"ok": false, "message": "Resolve the current life event first."}
	var def: Dictionary = content.action_by_id.get(action_id, {})
	if def.is_empty():
		return {"ok": false, "message": "Unknown action."}
	var energy_cost := int(def.get("energy_milli", 0))
	if int(state.run().get("energy_milli", 0)) < energy_cost:
		return {"ok": false, "message": "Not enough energy. Let time pass or try again later."}
	var cash_cost := int(def.get("cost_paise", 0))
	if cash_cost > 0 and economy.cash(state) < cash_cost:
		return {"ok": false, "message": "Not enough cash."}
	return {"ok": true, "message": ""}


func perform_action(action_id: String, now_unix: int) -> Dictionary:
	var check := can_perform_action(action_id)
	if not check.get("ok", false):
		return _failure(check.get("message", "Action unavailable."))
	var def: Dictionary = content.action_by_id[action_id]
	_ensure_goal_period(state, now_unix)
	var cost := int(def.get("energy_milli", 0))
	var cash_cost := int(def.get("cost_paise", 0))
	state.run()["energy_milli"] = int(state.run().get("energy_milli", 0)) - cost
	if cash_cost > 0:
		economy.spend_cash(state, cash_cost, str(def.get("title", action_id)))
	var earn := int(def.get("earn_paise", 0))
	var lucky_break := false
	if earn > 0:
		var s_pct := streak_bonus_pct()
		if s_pct > 0:
			earn = earn * (100 + s_pct) / 100
		var lp_pct := legacy_bonus_pct()
		if lp_pct > 0:
			earn = earn * (100 + lp_pct) / 100
		if int(state.run().get("actions_taken", 0)) >= 1 and _roll_lucky_break(14 + mini(10, int(state.run().get("streak_days", 0)) * 2)):
			earn = earn * 2
			lucky_break = true
		economy.earn_cash(state, earn, ("Lucky Break: " if lucky_break else "") + str(def.get("title", action_id)))
	var notes := _apply_effects(state, def.get("effects", {}), str(def.get("title", action_id)))
	if int(state.world().get("onboarding_step", 0)) == 0:
		state.world()["onboarding_step"] = 1
	var feed_label := _action_flavor(action_id, earn, lucky_break)
	var action_badges: Array = []
	if earn > 0:
		action_badges.append({"text": "+" + format_inr(earn), "kind": "wealth"})
	if lucky_break:
		action_badges.append({"text": "Lucky Break!", "kind": "achievement"})
	var act_eff: Dictionary = def.get("effects", {})
	if act_eff.get("attributes") is Dictionary:
		for ak in act_eff["attributes"]:
			var av := int(act_eff["attributes"][ak])
			if av > 0 and action_badges.size() < 2:
				action_badges.append({"text": "+%d %s" % [av, _pretty_key(str(ak))], "kind": "action"})
	var outcome := _complete_effort(state, now_unix, feed_label, {"actions": 1}, action_badges)
	var rank_up := _update_peaks()
	var result := {
		"ok": true,
		"lucky_break": lucky_break,
		"rank_up": rank_up,
		"message": ("LUCKY BREAK! " if lucky_break else "") + _build_action_message(def, earn, cash_cost, notes),
		"event": outcome.get("event", {}),
		"achievements": outcome.get("achievements", []),
		"goals": outcome.get("goals", []),
	}
	return result


func effective_shift_pay_paise() -> Dictionary:
	var job := current_job()
	if job.is_empty():
		return {"base_pay": 0, "exec_bonus": 0, "total": 0}
	var salary := int(job.get("salary_paise_per_day", 0))
	var s_pct := streak_bonus_pct()
	if s_pct > 0:
		salary = salary * (100 + s_pct) / 100
	var lp_pct := legacy_bonus_pct()
	if lp_pct > 0:
		salary = salary * (100 + lp_pct) / 100
	var exec_bonus := 0
	if economy.owned_business_count(state) >= 1:
		exec_bonus = economy.passive_per_day(state) * 15 / 100
	return {"base_pay": salary, "exec_bonus": exec_bonus, "total": salary + exec_bonus}


func work_shift(now_unix: int) -> Dictionary:
	if not state.world().get("pending_event", {}).is_empty():
		return _failure("Resolve the current life event first.")
	var job_id := str(state.run().get("career", {}).get("job_id", ""))
	if job_id.is_empty():
		return _failure("You do not have a job yet.")
	var job: Dictionary = content.career_by_id.get(job_id, {})
	if job.is_empty():
		return _failure("Your job record is missing. Choose a new role.")
	var cost := int(job.get("energy_cost_milli", 18000))
	if int(state.run().get("shifts_today", 0)) >= 3:
		return _failure("You've completed 3 shifts today. Rest (+ DAY) or try another activity!")
	if int(state.run().get("energy_milli", 0)) < cost:
		return _failure("Not enough energy for a shift.")
	state.run()["energy_milli"] = int(state.run().get("energy_milli", 0)) - cost
	state.run()["shifts_today"] = int(state.run().get("shifts_today", 0)) + 1
	var pay_info := effective_shift_pay_paise()
	var salary := int(pay_info["total"])
	var exec_bonus := int(pay_info["exec_bonus"])
	var lucky_break := int(state.run().get("work_shifts", 0)) >= 1 and _roll_lucky_break(14 + mini(10, int(state.run().get("streak_days", 0)) * 2))
	if lucky_break:
		salary = salary * 3 / 2
	economy.earn_cash(state, salary, ("Bonus Shift: " if lucky_break else "Work shift: ") + str(job.get("title", "Job")))
	if int(state.world().get("onboarding_step", 0)) == 0:
		state.world()["onboarding_step"] = 1
	state.run()["work_shifts"] = int(state.run().get("work_shifts", 0)) + 1
	var career: Dictionary = state.run()["career"]
	career["career_xp"] = int(career.get("career_xp", 0)) + int(job.get("xp_gain", 0))
	career["total_shifts"] = int(career.get("total_shifts", 0)) + 1
	career["total_earnings_paise"] = int(career.get("total_earnings_paise", 0)) + salary
	state.run()["career"] = career
	for skill_id in job.get("skill_gains", {}):
		_change_skill(state, str(skill_id), int(job["skill_gains"][skill_id]))
	_change_attribute(state, "reputation", int(content.balance.get("employment", {}).get("work_reputation_gain", 1)))
	var satisfaction := int(job.get("satisfaction", 50))
	var workload := int(job.get("workload", 0))
	var mood_delta := 0
	if satisfaction >= 70:
		mood_delta += 1
	if workload >= 4:
		mood_delta -= 1
	if mood_delta != 0:
		_change_attribute(state, "happiness", mood_delta)
	_ensure_goal_period(state, now_unix)
	var exec_note := (" (incl. +%s Exec Bonus)" % format_inr(exec_bonus)) if exec_bonus > 0 else ""
	var shift_badges: Array = [
		{"text": "+" + format_inr(salary), "kind": "wealth"},
		{"text": "+%d XP" % int(job.get("xp_gain", 0)), "kind": "career"},
	]
	if lucky_break:
		shift_badges.append({"text": "Bonus!", "kind": "achievement"})
	var outcome := _complete_effort(state, now_unix, ("%sWorked as %s · +%s%s" % ["BONUS! " if lucky_break else "", str(job.get("title", "employee")), format_inr(salary), exec_note]), {"actions": 1, "work_shifts": 1}, shift_badges)
	return {
		"ok": true,
		"lucky_break": lucky_break,
		"exec_bonus_paise": exec_bonus,
		"message": ("%sShift complete. +" % ("BONUS SHIFT! " if lucky_break else "")) + format_inr(salary) + exec_note + " · +%d career XP." % int(job.get("xp_gain", 0)),
		"event": outcome.get("event", {}),
		"achievements": outcome.get("achievements", []),
		"goals": outcome.get("goals", []),
	}


func train_skill(skill_id: String, now_unix: int) -> Dictionary:
	if not state.world().get("pending_event", {}).is_empty():
		return _failure("Resolve the current life event first.")
	var def: Dictionary = content.skill_by_id.get(skill_id, {})
	if def.is_empty():
		return _failure("Unknown skill.")
	if int(state.run().get("skills", {}).get(skill_id, 0)) >= 100:
		return _failure("That skill is already at its maximum.")
	var cash_cost := int(def.get("course_cost_paise", 0))
	var energy_cost := int(def.get("course_energy_milli", 0))
	if economy.cash(state) < cash_cost:
		return _failure("Not enough cash for the course.")
	if int(state.run().get("energy_milli", 0)) < energy_cost:
		return _failure("Not enough energy for the course.")
	economy.spend_cash(state, cash_cost, "Course: " + str(def.get("name", skill_id)))
	state.run()["energy_milli"] = int(state.run().get("energy_milli", 0)) - energy_cost
	var gain := int(def.get("course_gain", 5))
	var primary := str(def.get("primary_attribute", "intelligence"))
	if int(state.run().get("attributes", {}).get(primary, 0)) >= 60:
		gain += 1
	_change_skill(state, skill_id, gain)
	_ensure_goal_period(state, now_unix)
	var outcome := _complete_effort(state, now_unix, "Completed a course in %s · +%d" % [str(def.get("name", skill_id)), gain], {"actions": 1, "courses": 1})
	return {
		"ok": true,
		"message": "%s +%d. New level: %d." % [str(def.get("name", skill_id)), gain, int(state.run()["skills"][skill_id])],
		"event": outcome.get("event", {}),
		"achievements": outcome.get("achievements", []),
		"goals": outcome.get("goals", []),
	}


func take_job(job_id: String) -> Dictionary:
	if not state.world().get("pending_event", {}).is_empty():
		return _failure("Resolve the current life event first.")
	var job: Dictionary = content.career_by_id.get(job_id, {})
	if job.is_empty():
		return _failure("Unknown job.")
	var status := requirements_for_job(job_id)
	if not status.get("ok", false):
		return _failure("Not qualified yet: " + ", ".join(status.get("missing", [])))
	state.run()["career"]["job_id"] = job_id
	var job_sal := int(job.get("salary_paise_per_day", 0))
	_feed(
		"Hired as %s · %s/day." % [str(job.get("title", job_id)), format_inr(job_sal)],
		"career",
		[{"text": "Hired", "kind": "career"}, {"text": format_inr(job_sal) + "/day", "kind": "wealth"}]
	)
	var achievements := _evaluate_achievements(state)
	return {"ok": true, "message": "You are now a %s." % str(job.get("title", job_id)), "achievements": achievements, "goals": [], "event": {}}


func requirements_for_job(job_id: String) -> Dictionary:
	var job: Dictionary = content.career_by_id.get(job_id, {})
	if job.is_empty():
		return {"ok": false, "missing": ["Unknown job"]}
	var missing: Array[String] = []
	var req: Dictionary = job.get("requirements", {})
	for key in req.keys():
		if key == "skills":
			for skill_id in req["skills"]:
				var needed := int(req["skills"][skill_id])
				var current := int(state.run().get("skills", {}).get(skill_id, 0))
				if current < needed:
					var skill_def: Dictionary = content.skill_by_id.get(skill_id, {})
					var sk_name := str(skill_def.get("name", skill_id))
					if ContentDB.REQUIRED_ATTRIBUTES.has(str(skill_id)):
						missing.append("%s (Skill) %d/%d" % [sk_name, current, needed])
					else:
						missing.append("%s %d/%d" % [sk_name, current, needed])
		elif key == "min_experience":
			var xp := int(state.run().get("career", {}).get("career_xp", 0))
			if xp < int(req[key]):
				missing.append("Career XP %d/%d" % [xp, int(req[key])])
		else:
			var current_attr := int(state.run().get("attributes", {}).get(key, 0))
			if current_attr < int(req[key]):
				if content.skill_by_id.has(str(key)):
					missing.append("%s (Trait) %d/%d" % [_pretty_key(key), current_attr, int(req[key])])
				else:
					missing.append("%s %d/%d" % [_pretty_key(key), current_attr, int(req[key])])
	return {"ok": missing.is_empty(), "missing": missing}


# ---------------------------------------------------------------------------
# Relationships
# ---------------------------------------------------------------------------

func relationship_action(action_id: String, now_unix: int) -> Dictionary:
	if not state.world().get("pending_event", {}).is_empty():
		return _failure("Resolve the current life event first.")
	var rel: Dictionary = state.run().get("relationship", {})
	if action_id == "breakup":
		if not bool(rel.get("active", false)):
			return _failure("You are not in a relationship.")
		var ex_name := str(rel.get("name", "your partner"))
		var ex_stage := int(rel.get("stage", 0))
		state.run()["relationship"] = {
			"active": false,
			"name": "",
			"affection": 0,
			"trust": 0,
			"compatibility": 0,
			"stage": 0,
			"met_sim_second": 0,
			"last_interaction_day": 0,
		}
		var mood_hit := -6 if ex_stage >= 2 else -2
		_change_attribute(state, "happiness", mood_hit)
		_feed("Broke up with %s. Time for a fresh start." % ex_name, "relationship")
		return {
			"ok": true,
			"message": "You ended things with %s." % ex_name,
			"event": {},
			"achievements": [],
			"goals": [],
		}
	var def: Dictionary = content.relationship_actions_by_id.get(action_id, {})
	if def.is_empty():
		return _failure("Unknown relationship action.")
	var is_meet := action_id == "meet"
	if not is_meet and not bool(rel.get("active", false)):
		return _failure("Meet someone first.")
	if is_meet and bool(rel.get("active", false)):
		return _failure("You are already building a relationship.")
	if action_id == "commit":
		var stage := int(rel.get("stage", 0))
		if stage >= 3:
			return _failure("You are already life partners.")
		var thresholds: Array = content.relationship.get("commit_thresholds", [20, 50, 80])
		var threshold := int(thresholds[mini(stage, thresholds.size() - 1)])
		if int(rel.get("affection", 0)) < threshold or int(rel.get("trust", 0)) < threshold:
			return _failure("Not ready yet. Both Affection and Trust need %d." % threshold)
	var energy_cost := int(def.get("energy_milli", 0))
	var cash_cost := int(def.get("cost_paise", 0))
	if int(state.run().get("energy_milli", 0)) < energy_cost:
		return _failure("Not enough energy.")
	if economy.cash(state) < cash_cost:
		return _failure("Not enough cash.")
	state.run()["energy_milli"] = int(state.run().get("energy_milli", 0)) - energy_cost
	if cash_cost > 0:
		economy.spend_cash(state, cash_cost, str(def.get("title", action_id)))
	if is_meet:
		var rng := RandomNumberGenerator.new()
		rng.seed = int(state.run().get("seed", 1)) + int(state.run().get("actions_taken", 0)) * 17 + 991
		var names: Array = content.relationship.get("names", ["Maya"])
		var compat_range: Array = content.relationship.get("compatibility_range", [35, 90])
		rel = {
			"active": true,
			"name": str(names[rng.randi_range(0, names.size() - 1)]),
			"affection": 0,
			"trust": 0,
			"compatibility": rng.randi_range(int(compat_range[0]), int(compat_range[1])),
			"stage": 0,
			"met_sim_second": int(state.world().get("sim_seconds", 0)),
		}
	var gain_bonus := 1 + int(rel.get("compatibility", 0)) / 30
	rel["affection"] = clampi(int(rel.get("affection", 0)) + int(def.get("affection", 0)) + gain_bonus, 0, 100)
	rel["trust"] = clampi(int(rel.get("trust", 0)) + int(def.get("trust", 0)) + gain_bonus, 0, 100)
	if int(def.get("happiness", 0)) != 0:
		_change_attribute(state, "happiness", int(def.get("happiness", 0)))
	if action_id == "commit":
		rel["stage"] = int(rel.get("stage", 0)) + 1
		var stage_names: Array = content.relationship.get("stage_names", ["Acquaintance", "Friend", "Dating", "Partner"])
		_feed("Relationship milestone: %s." % str(stage_names[mini(int(rel["stage"]), stage_names.size() - 1)]), "relationship")
	rel["last_interaction_day"] = life_days()
	state.run()["relationship"] = rel
	_ensure_goal_period(state, now_unix)
	var event_outcome := _complete_effort(state, now_unix, _rel_flavor(action_id, str(rel.get("name", "someone"))), {"actions": 1})
	return {
		"ok": true,
		"message": "%s · Affection %d · Trust %d" % [str(def.get("title", action_id)), int(rel["affection"]), int(rel["trust"])],
		"event": event_outcome.get("event", {}),
		"achievements": event_outcome.get("achievements", []),
		"goals": event_outcome.get("goals", []),
	}


# ---------------------------------------------------------------------------
# Businesses, wealth, collection
# ---------------------------------------------------------------------------

func buy_business(biz_id: String) -> Dictionary:
	if not _guard_event():
		return _failure("Resolve the current life event first.")
	var res := economy.buy_business(state, biz_id)
	if res.get("ok", false):
		state.world()["onboarding_step"] = 3
		_feed(str(res.get("message", "Business acquired.")), "business")
		res["achievements"] = _evaluate_achievements(state)
		res["goals"] = []
		return res
	return _failure(str(res.get("message", "Purchase failed.")))


func upgrade_business(biz_id: String, now_unix: int) -> Dictionary:
	if not _guard_event():
		return _failure("Resolve the current life event first.")
	var res := economy.upgrade_business(state, biz_id)
	if res.get("ok", false):
		state.run()["upgrade_count"] = int(state.run().get("upgrade_count", 0)) + 1
		_feed(str(res.get("message", "Business upgraded.")), "business")
		_ensure_goal_period(state, now_unix)
		var goals := _record_goal_metric(state, "upgrades", 1, now_unix)
		res["goals"] = goals
		res["achievements"] = _evaluate_achievements(state)
		return res
	return _failure(str(res.get("message", "Upgrade failed.")))


func hire_employee(biz_id: String, employee_id: String) -> Dictionary:
	if not _guard_event():
		return _failure("Resolve the current life event first.")
	var res := economy.hire_employee(state, biz_id, employee_id)
	if res.get("ok", false):
		_feed(str(res.get("message", "Employee hired.")), "business")
		res["achievements"] = _evaluate_achievements(state)
		res["goals"] = []
		return res
	return _failure(str(res.get("message", "Hiring failed.")))


func buy_property(prop_id: String) -> Dictionary:
	if not _guard_event():
		return _failure("Resolve the current life event first.")
	var res := economy.buy_property(state, prop_id)
	if res.get("ok", false):
		_feed(str(res.get("message", "Property acquired.")), "wealth")
		res["achievements"] = _evaluate_achievements(state)
		res["goals"] = []
		return res
	return _failure(str(res.get("message", "Purchase failed.")))


func collect_pending(now_unix: int) -> Dictionary:
	var before := economy.pending(state)
	if before <= 0:
		return _failure("Nothing to collect yet.")
	var collected := economy.collect_pending(state)
	if collected > 0:
		_feed("Collected %s in passive income." % format_inr(collected), "wealth")
		_ensure_goal_period(state, now_unix)
		var goals := _record_goal_metric(state, "collections", 1, now_unix)
		return {
			"ok": true,
			"message": "Collected " + format_inr(collected) + ".",
			"amount_paise": collected,
			"achievements": _evaluate_achievements(state),
			"goals": goals,
			"event": {},
		}
	return _failure("Nothing to collect yet.")


func deposit_savings(amount_paise: int) -> Dictionary:
	if not _guard_event():
		return _failure("Resolve the current life event first.")
	var amount := mini(amount_paise, economy.cash(state))
	if amount <= 0:
		return _failure("No cash available to deposit.")
	if not economy.deposit_savings(state, amount):
		return _failure("Deposit failed.")
	_feed("Moved %s to savings." % format_inr(amount), "wealth")
	return {"ok": true, "message": "Deposited " + format_inr(amount) + ".", "goals": [], "achievements": [], "event": {}}


func withdraw_savings(amount_paise: int) -> Dictionary:
	if not _guard_event():
		return _failure("Resolve the current life event first.")
	var amount := mini(amount_paise, economy.savings(state))
	if amount <= 0:
		return _failure("No savings available to withdraw.")
	if not economy.withdraw_savings(state, amount):
		return _failure("Withdrawal failed.")
	_feed("Withdrew %s from savings." % format_inr(amount), "wealth")
	return {"ok": true, "message": "Withdrew " + format_inr(amount) + ".", "goals": [], "achievements": [], "event": {}}


# ---------------------------------------------------------------------------
# Events
# ---------------------------------------------------------------------------

func pending_event_view() -> Dictionary:
	var pending: Dictionary = state.world().get("pending_event", {})
	if pending.is_empty():
		return {}
	var event_id := str(pending.get("id", ""))
	var def: Dictionary = content.event_by_id.get(event_id, {})
	if def.is_empty():
		return {}
	var choices: Array = []
	var raw_choices: Array = def.get("choices", [])
	for i in raw_choices.size():
		var choice: Dictionary = raw_choices[i]
		var req := _choice_availability(choice)
		choices.append({
			"index": i,
			"text": str(choice.get("text", "Choose")),
			"description": str(choice.get("description", "")),
			"available": bool(req.get("ok", false)),
			"reasons": req.get("reasons", []),
			"affects": _choice_affects_tags(choice),
		})
	return {"id": event_id, "title": str(def.get("title", "Life Event")), "body": str(def.get("body", "")), "icon": str(def.get("icon", "spark")), "choices": choices}


func _choice_affects_tags(choice: Dictionary) -> Array[String]:
	var tags: Array[String] = []
	var effects: Dictionary = choice.get("effects", {})
	if effects.is_empty():
		return tags
	if effects.has("cash_paise"):
		tags.append("Cash")
	if effects.has("energy_milli"):
		tags.append("Energy")
	if effects.has("career_xp"):
		tags.append("Career")
	if effects.has("business_reputation"):
		tags.append("Business")
	if effects.has("affection") or effects.has("trust"):
		tags.append("Love")
	var attrs: Dictionary = effects.get("attributes", {}) if effects.get("attributes") is Dictionary else {}
	if attrs.has("health") or effects.has("health"):
		tags.append("Health")
	if attrs.has("happiness") or effects.has("happiness"):
		tags.append("Mood")
	if attrs.has("reputation") or effects.has("reputation"):
		tags.append("Rep")
	for a in ["intelligence", "charisma", "discipline", "creativity"]:
		if attrs.has(a) or effects.has(a):
			if not tags.has("Traits"):
				tags.append("Traits")
			break
	if effects.get("skills") is Dictionary and not (effects["skills"] as Dictionary).is_empty():
		tags.append("Skills")
	if effects.get("schedule") is Array and not (effects["schedule"] as Array).is_empty():
		tags.append("Delayed")
	return tags


func resolve_event(choice_index: int, now_unix: int) -> Dictionary:
	var view := pending_event_view()
	if view.is_empty():
		return _failure("No event is waiting.")
	var event_id := str(view.get("id", ""))
	var def: Dictionary = content.event_by_id[event_id]
	var raw_choices: Array = def.get("choices", [])
	if choice_index < 0 or choice_index >= raw_choices.size():
		return _failure("Invalid choice.")
	var choice: Dictionary = raw_choices[choice_index]
	var availability := _choice_availability(choice)
	if not availability.get("ok", false):
		return _failure("Cannot choose that: " + ", ".join(availability.get("reasons", [])))
	var before_cash := economy.cash(state)
	var before_en := int(state.run().get("energy_milli", 0))
	var before_xp := int(state.run().get("career", {}).get("career_xp", 0))
	var before_attrs: Dictionary = state.run().get("attributes", {}).duplicate(true)
	var before_skills: Dictionary = state.run().get("skills", {}).duplicate(true)
	var before_rel: Dictionary = state.run().get("relationship", {}).duplicate(true)
	var before_delayed: int = (state.world().get("delayed_effects", []) as Array).size()

	var notes := _apply_effects(state, choice.get("effects", {}), str(def.get("title", "Life event")))

	var deltas: Array = []
	var cash_diff := economy.cash(state) - before_cash
	if cash_diff != 0:
		deltas.append({"label": ("%s%s" % ["+" if cash_diff > 0 else "-", format_inr(abs(cash_diff))]), "positive": cash_diff > 0, "kind": "cash"})
	var en_diff := int(state.run().get("energy_milli", 0)) - before_en
	if en_diff != 0:
		deltas.append({"label": "%s%d EN" % ["+" if en_diff > 0 else "", en_diff / 1000], "positive": en_diff > 0, "kind": "energy"})
	var xp_diff := int(state.run().get("career", {}).get("career_xp", 0)) - before_xp
	if xp_diff != 0:
		deltas.append({"label": "%s%d Career XP" % ["+" if xp_diff > 0 else "", xp_diff], "positive": xp_diff > 0, "kind": "xp"})
	var after_attrs: Dictionary = state.run().get("attributes", {})
	for attr_key in after_attrs:
		var adiff := int(after_attrs[attr_key]) - int(before_attrs.get(attr_key, 0))
		if adiff != 0:
			deltas.append({"label": "%s%d %s" % ["+" if adiff > 0 else "", adiff, _pretty_key(str(attr_key))], "positive": adiff > 0, "kind": "attr"})
	var after_skills: Dictionary = state.run().get("skills", {})
	for sk_key in after_skills:
		var sdiff := int(after_skills[sk_key]) - int(before_skills.get(sk_key, 0))
		if sdiff != 0:
			var sdef: Dictionary = content.skill_by_id.get(sk_key, {})
			deltas.append({"label": "%s%d %s" % ["+" if sdiff > 0 else "", sdiff, str(sdef.get("name", _pretty_key(str(sk_key))))], "positive": sdiff > 0, "kind": "skill"})
	var after_rel: Dictionary = state.run().get("relationship", {})
	if bool(after_rel.get("active", false)):
		var aff_diff := int(after_rel.get("affection", 0)) - int(before_rel.get("affection", 0))
		if aff_diff != 0:
			deltas.append({"label": "%s%d Affection" % ["+" if aff_diff > 0 else "", aff_diff], "positive": aff_diff > 0, "kind": "rel"})
		var tr_diff := int(after_rel.get("trust", 0)) - int(before_rel.get("trust", 0))
		if tr_diff != 0:
			deltas.append({"label": "%s%d Trust" % ["+" if tr_diff > 0 else "", tr_diff], "positive": tr_diff > 0, "kind": "rel"})
	var delayed_added: int = (state.world().get("delayed_effects", []) as Array).size() - before_delayed
	if delayed_added > 0:
		deltas.append({"label": "Future consequence scheduled", "positive": true, "kind": "delayed"})

	state.world()["pending_event"] = {}
	state.world()["event_cooldown"] = int(content.balance.get("events", {}).get("cooldown_actions", 2))
	var history: Array = state.world().get("event_history", [])
	history.append(event_id)
	while history.size() > MAX_EVENT_HISTORY:
		history.pop_front()
	state.world()["event_history"] = history
	state.run()["event_count"] = int(state.run().get("event_count", 0)) + 1
	var delta_summary_parts: Array[String] = []
	for d in deltas:
		delta_summary_parts.append(str(d["label"]))
	var feed_line := "%s — %s" % [str(def.get("title", event_id)), str(choice.get("text", "Decided"))]
	if not delta_summary_parts.is_empty():
		feed_line += " (" + ", ".join(delta_summary_parts.slice(0, 3)) + ")"
	var ev_badges: Array = []
	for d in deltas:
		if ev_badges.size() >= 2:
			break
		var dk := str(d.get("kind", "event"))
		var bkind := "wealth" if dk == "cash" else ("career" if dk == "xp" else ("warning" if not bool(d.get("positive", true)) else "event"))
		ev_badges.append({"text": str(d.get("label", "")), "kind": bkind})
	_feed(feed_line, "event", ev_badges)
	_ensure_goal_period(state, now_unix)
	var goals := _record_goal_metric(state, "events", 1, now_unix)
	var achievements := _evaluate_achievements(state)
	var message := str(choice.get("description", "Choice made."))
	if not notes.is_empty():
		message = str(notes[0])
	return {
		"ok": true,
		"message": message,
		"event_title": str(def.get("title", "Life Event")),
		"choice_text": str(choice.get("text", "Choice")),
		"choice_desc": str(choice.get("description", "")),
		"deltas": deltas,
		"notes": notes,
		"achievements": achievements,
		"goals": goals,
		"event": {},
	}


func _choice_availability(choice: Dictionary) -> Dictionary:
	var reasons: Array[String] = []
	var req: Dictionary = choice.get("requirements", {})
	if req.has("cash_paise") and economy.cash(state) < int(req["cash_paise"]):
		reasons.append("Need " + format_inr(int(req["cash_paise"])))
	if req.has("min_energy_milli") and int(state.run().get("energy_milli", 0)) < int(req["min_energy_milli"]):
		reasons.append("Need more energy")
	if req.has("min_attributes"):
		for attr in req["min_attributes"]:
			if int(state.run().get("attributes", {}).get(attr, 0)) < int(req["min_attributes"][attr]):
				reasons.append("%s too low" % _pretty_key(attr))
	return {"ok": reasons.is_empty(), "reasons": reasons}


func _trigger_early_event(bypass_cooldown: bool = true) -> Dictionary:
	var world := state.world()
	if not world.get("pending_event", {}).is_empty():
		return {}
	var base_chance := int(content.balance.get("events", {}).get("chance_bps", 3000))
	if base_chance <= 0:
		return {}
	if not bypass_cooldown and int(world.get("event_cooldown", 0)) > 0:
		return {}
	var history: Array = world.get("event_history", [])
	var pool: Array = []
	for eid in EARLY_EVENT_IDS:
		if history.has(eid):
			continue
		var ev: Dictionary = content.event_by_id.get(eid, {})
		if ev.is_empty():
			continue
		if _event_trigger_matches(ev.get("trigger", {})):
			pool.append(ev)
	if not pool.is_empty():
		var attempt := int(world.get("event_attempt", 0)) + 1
		world["event_attempt"] = attempt
		var rng := RandomNumberGenerator.new()
		rng.seed = int(state.run().get("seed", 1)) + attempt * 7919 + life_days() * 1013 + int(state.run().get("actions_taken", 0)) * 313
		var chosen: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
		world["event_miss_streak"] = 0
		world["pending_event"] = {"id": str(chosen.get("id", "")), "triggered_sim_second": int(world.get("sim_seconds", 0))}
		return chosen
	var saved_cd := int(world.get("event_cooldown", 0))
	if bypass_cooldown:
		world["event_cooldown"] = 0
	var fallback := _roll_event(10000)
	if fallback.is_empty() and bypass_cooldown:
		world["event_cooldown"] = saved_cd
	return fallback


func _roll_event(chance_override_bps: int = -1) -> Dictionary:
	var world := state.world()
	if not world.get("pending_event", {}).is_empty():
		return {}
	if int(world.get("event_cooldown", 0)) > 0:
		return {}
	var eligible: Array = []
	for event in content.events:
		if world.get("event_history", []).has(str(event.get("id", ""))):
			continue
		if _event_trigger_matches(event.get("trigger", {})):
			eligible.append(event)
	if eligible.is_empty():
		return {}
	var attempt := int(world.get("event_attempt", 0)) + 1
	world["event_attempt"] = attempt
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.run().get("seed", 1)) + attempt * 7919 + int(state.run().get("actions_taken", 0)) * 104729
	var base_chance := int(content.balance.get("events", {}).get("chance_bps", 3000))
	var chance := base_chance
	if chance_override_bps > 0 and base_chance > 0:
		chance = maxi(base_chance, chance_override_bps)
	var ftue_guaranteed := int(state.run().get("actions_taken", 0)) == 2 and int(state.run().get("event_count", 0)) == 0 and base_chance > 0
	if ftue_guaranteed:
		chance = 10000
	elif base_chance > 0:
		var pity_bps := int(world.get("event_miss_streak", 0)) * 1200
		chance = mini(8500, chance + pity_bps)
	if rng.randi_range(0, 9999) >= chance:
		if base_chance > 0:
			world["event_miss_streak"] = int(world.get("event_miss_streak", 0)) + 1
		return {}
	world["event_miss_streak"] = 0
	var total_weight := 0
	for event in eligible:
		total_weight += maxi(1, int(event.get("weight", 10)))
	var roll := rng.randi_range(1, total_weight)
	var chosen: Dictionary = eligible[0]
	for event in eligible:
		roll -= maxi(1, int(event.get("weight", 10)))
		if roll <= 0:
			chosen = event
			break
	world["pending_event"] = {"id": str(chosen.get("id", "")), "triggered_sim_second": int(world.get("sim_seconds", 0))}
	return chosen


func _event_trigger_matches(trigger: Dictionary) -> bool:
	if trigger.is_empty():
		return true
	var run := state.run()
	var world := state.world()
	if trigger.has("min_age_days") and life_days() < int(trigger["min_age_days"]):
		return false
	if trigger.has("max_age_days") and life_days() > int(trigger["max_age_days"]):
		return false
	if trigger.has("min_cash_paise") and economy.cash(state) < int(trigger["min_cash_paise"]):
		return false
	if trigger.has("max_cash_paise") and economy.cash(state) > int(trigger["max_cash_paise"]):
		return false
	if trigger.has("min_actions") and int(run.get("actions_taken", 0)) < int(trigger["min_actions"]):
		return false
	if trigger.has("has_job") and bool(trigger["has_job"]) != not str(run.get("career", {}).get("job_id", "")).is_empty():
		return false
	if trigger.has("has_business") and bool(trigger["has_business"]) != (economy.owned_business_count(state) > 0):
		return false
	if trigger.has("employee_count_min") and economy.employee_count(state) < int(trigger["employee_count_min"]):
		return false
	if trigger.has("property_count_min") and economy.property_count(state) < int(trigger["property_count_min"]):
		return false
	if trigger.has("reputation_min") and int(run.get("attributes", {}).get("reputation", 0)) < int(trigger["reputation_min"]):
		return false
	if trigger.has("health_max") and int(run.get("attributes", {}).get("health", 100)) > int(trigger["health_max"]):
		return false
	if trigger.has("happiness_max") and int(run.get("attributes", {}).get("happiness", 100)) > int(trigger["happiness_max"]):
		return false
	if trigger.has("relationship_active") and bool(trigger["relationship_active"]) != bool(run.get("relationship", {}).get("active", false)):
		return false
	if trigger.has("relationship_stage_min") and int(run.get("relationship", {}).get("stage", 0)) < int(trigger["relationship_stage_min"]):
		return false
	if trigger.has("min_career_xp") and int(run.get("career", {}).get("career_xp", 0)) < int(trigger["min_career_xp"]):
		return false
	if trigger.has("skill_min"):
		for skill_id in trigger["skill_min"]:
			if int(run.get("skills", {}).get(skill_id, 0)) < int(trigger["skill_min"][skill_id]):
				return false
	return true


func _process_delayed_effects(target: GameState) -> Array:
	var world := target.world()
	var pending: Array = world.get("delayed_effects", [])
	if pending.is_empty():
		return []
	var now_sim := int(world.get("sim_seconds", 0))
	var keep: Array = []
	var notes: Array = []
	for item in pending:
		if int(item.get("due_sim_second", 0)) > now_sim:
			keep.append(item)
			continue
		var note := str(item.get("text", "A delayed consequence arrives."))
		_apply_effects(target, item.get("effects", {}), note)
		_feed(note, "event")
		notes.append(note)
	world["delayed_effects"] = keep
	return notes


func _apply_effects(target: GameState, effects: Dictionary, source: String) -> Array:
	var notes: Array[String] = []
	if effects.is_empty():
		return notes
	if effects.has("cash_paise"):
		var amount := int(effects["cash_paise"])
		if amount > 0:
			economy.earn_cash(target, amount, source)
			notes.append("+" + format_inr(amount))
		elif amount < 0:
			if not economy.spend_cash(target, -amount, source):
				notes.append("Could not cover " + format_inr(-amount))
	if effects.has("energy_milli"):
		var delta := int(effects["energy_milli"])
		target.run()["energy_milli"] = clampi(int(target.run().get("energy_milli", 0)) + delta, 0, max_energy_milli(target))
	if effects.has("career_xp"):
		target.run()["career"]["career_xp"] = maxi(0, int(target.run().get("career", {}).get("career_xp", 0)) + int(effects["career_xp"]))
	if effects.has("affection"):
		var rel: Dictionary = target.run().get("relationship", {})
		if bool(rel.get("active", false)):
			rel["affection"] = clampi(int(rel.get("affection", 0)) + int(effects["affection"]), 0, 100)
			target.run()["relationship"] = rel
	if effects.has("trust"):
		var rel2: Dictionary = target.run().get("relationship", {})
		if bool(rel2.get("active", false)):
			rel2["trust"] = clampi(int(rel2.get("trust", 0)) + int(effects["trust"]), 0, 100)
			target.run()["relationship"] = rel2
	if effects.has("business_reputation"):
		var delta_rep := int(effects["business_reputation"])
		for biz_id in target.run().get("businesses", {}):
			var biz_state: Dictionary = target.run()["businesses"][biz_id]
			if bool(biz_state.get("owned", false)):
				biz_state["reputation"] = clampi(int(biz_state.get("reputation", 0)) + delta_rep, 0, 100)
				target.run()["businesses"][biz_id] = biz_state
	var attr_effects: Dictionary = {}
	if effects.get("attributes") is Dictionary:
		for key in effects["attributes"]:
			attr_effects[str(key)] = int(effects["attributes"][key])
	for attr in ContentDB.REQUIRED_ATTRIBUTES:
		if effects.has(attr):
			attr_effects[attr] = int(attr_effects.get(attr, 0)) + int(effects[attr])
	for attr in attr_effects:
		_change_attribute(target, attr, int(attr_effects[attr]))
	if effects.get("skills") is Dictionary:
		for skill_id in effects["skills"]:
			_change_skill(target, str(skill_id), int(effects["skills"][skill_id]))
	if effects.get("schedule") is Array:
		for scheduled in effects["schedule"]:
			var due_days := int(scheduled.get("days", 0))
			var effect_id := "delayed_%d_%d_%s" % [int(target.world().get("sim_seconds", 0)), due_days, source.sha256_text().substr(0, 6)]
			var delayed: Array = target.world().get("delayed_effects", [])
			delayed.append({
				"id": effect_id,
				"due_sim_second": int(target.world().get("sim_seconds", 0)) + due_days * DAY_SECONDS,
				"text": str(scheduled.get("text", "A delayed consequence arrives.")),
				"effects": scheduled.get("effects", {}),
			})
			target.world()["delayed_effects"] = delayed
	return notes


# ---------------------------------------------------------------------------
# Goals, achievements, feed, settings
# ---------------------------------------------------------------------------

func _new_goals(now_unix: int) -> Dictionary:
	return {
		"day_key": _day_key(now_unix),
		"week_key": _week_key(now_unix),
		"daily_counters": {},
		"weekly_counters": {},
		"daily_claimed": [],
		"weekly_claimed": [],
	}


func _day_key(now_unix: int) -> int:
	return floori(float(now_unix) / 86400.0)


func _week_key(now_unix: int) -> int:
	return floori((float(now_unix) + 345600.0) / 604800.0)


func _ensure_goal_period(target: GameState, now_unix: int) -> void:
	var meta := target.meta()
	if not meta.has("goals") or not (meta["goals"] is Dictionary):
		meta["goals"] = _new_goals(now_unix)
		return
	var goals: Dictionary = meta["goals"]
	var day := _day_key(now_unix)
	var week := _week_key(now_unix)
	if int(goals.get("day_key", -1)) != day:
		goals["day_key"] = day
		goals["daily_counters"] = {}
		goals["daily_claimed"] = []
	if int(goals.get("week_key", -1)) != week:
		goals["week_key"] = week
		goals["weekly_counters"] = {}
		goals["weekly_claimed"] = []
	meta["goals"] = goals


func _record_goal_metric(target: GameState, metric: String, amount: int, now_unix: int) -> Array:
	_ensure_goal_period(target, now_unix)
	var goals: Dictionary = target.meta()["goals"]
	var completed: Array = []
	var daily: Array = content.goals.get("daily", [])
	var weekly: Array = content.goals.get("weekly", [])
	var daily_counter: Dictionary = goals.get("daily_counters", {})
	var weekly_counter: Dictionary = goals.get("weekly_counters", {})
	daily_counter[metric] = int(daily_counter.get(metric, 0)) + amount
	weekly_counter[metric] = int(weekly_counter.get(metric, 0)) + amount
	goals["daily_counters"] = daily_counter
	goals["weekly_counters"] = weekly_counter
	var daily_claimed: Array = goals.get("daily_claimed", [])
	for goal in daily:
		if str(goal.get("metric", "")) != metric or daily_claimed.has(str(goal.get("id", ""))):
			continue
		if int(daily_counter[metric]) >= int(goal.get("target", 1)):
			daily_claimed.append(str(goal.get("id", "")))
			_grant_goal(goal, "Daily", completed)
	var weekly_claimed: Array = goals.get("weekly_claimed", [])
	for goal in weekly:
		if str(goal.get("metric", "")) != metric or weekly_claimed.has(str(goal.get("id", ""))):
			continue
		if int(weekly_counter[metric]) >= int(goal.get("target", 1)):
			weekly_claimed.append(str(goal.get("id", "")))
			_grant_goal(goal, "Weekly", completed)
	goals["daily_claimed"] = daily_claimed
	goals["weekly_claimed"] = weekly_claimed
	target.meta()["goals"] = goals
	return completed


func daily_income_reference() -> int:
	if state == null:
		return 50000
	var passive := economy.passive_per_day(state)
	var job_day := int(current_job().get("salary_paise_per_day", 0)) * 3
	return maxi(passive, maxi(job_day, 50000))


func scaled_goal_reward(goal: Dictionary, is_weekly: bool) -> int:
	var base := int(goal.get("reward_paise", 0))
	var ref := daily_income_reference()
	var scaled := (ref * 3) if is_weekly else (ref * 15 / 10)
	var reward := maxi(base, scaled)
	var lp_pct := legacy_bonus_pct()
	if lp_pct > 0:
		reward = reward * (100 + lp_pct) / 100
	return reward


func _grant_goal(goal: Dictionary, period_label: String, completed: Array) -> void:
	var is_weekly := period_label.to_lower() == "weekly"
	var reward := scaled_goal_reward(goal, is_weekly)
	if reward > 0:
		economy.earn_cash(state, reward, "%s goal: %s" % [period_label, str(goal.get("title", "Goal"))])
	var g_badges: Array = [{"text": period_label + " Goal", "kind": "goal"}]
	if reward > 0:
		g_badges.push_front({"text": "+" + format_inr(reward), "kind": "wealth"})
	_feed("%s goal complete: %s (+%s)" % [period_label, str(goal.get("title", "Goal")), format_inr(reward)], "goal", g_badges)
	completed.append({"id": str(goal.get("id", "")), "title": str(goal.get("title", "Goal")), "period": period_label, "reward_paise": reward})


func goal_views(now_unix: int) -> Dictionary:
	_ensure_goal_period(state, now_unix)
	var goals: Dictionary = state.meta()["goals"]
	var daily: Array = []
	for goal in content.goals.get("daily", []):
		daily.append(_goal_view(goal, goals.get("daily_counters", {}), goals.get("daily_claimed", []), false))
	var weekly: Array = []
	for goal in content.goals.get("weekly", []):
		weekly.append(_goal_view(goal, goals.get("weekly_counters", {}), goals.get("weekly_claimed", []), true))
	return {"daily": daily, "weekly": weekly}


func _goal_view(goal: Dictionary, counters: Dictionary, claimed: Array, is_weekly: bool = false) -> Dictionary:
	var metric := str(goal.get("metric", ""))
	return {
		"id": str(goal.get("id", "")),
		"title": str(goal.get("title", "Goal")),
		"description": str(goal.get("description", "")),
		"progress": mini(int(goal.get("target", 1)), int(counters.get(metric, 0))),
		"target": int(goal.get("target", 1)),
		"claimed": claimed.has(str(goal.get("id", ""))),
		"reward_paise": scaled_goal_reward(goal, is_weekly),
	}


func _evaluate_achievements(target: GameState) -> Array:
	var unlocked: Array = []
	var changed := true
	var guard := 0
	while changed and guard < 12:
		changed = false
		guard += 1
		for def in content.achievements:
			var id := str(def.get("id", ""))
			if target.run().get("achievements", []).has(id):
				continue
			if not _achievement_condition_met(def.get("condition", {})):
				continue
			target.run()["achievements"].append(id)
			var reward := int(def.get("reward_paise", 0))
			if reward > 0:
				economy.earn_cash(target, reward, "Achievement: " + str(def.get("title", id)))
			var a_badges: Array = [{"text": "Trophy", "kind": "achievement"}]
			if reward > 0:
				a_badges.push_front({"text": "+" + format_inr(reward), "kind": "wealth"})
			_feed("Achievement unlocked: %s%s" % [str(def.get("title", id)), (" · +" + format_inr(reward)) if reward > 0 else ""], "achievement", a_badges)
			unlocked.append(def)
			changed = true
	return unlocked


func _achievement_condition_met(cond: Dictionary) -> bool:
	var type := str(cond.get("type", ""))
	var value := int(cond.get("value", 0))
	match type:
		"has_job":
			return not str(state.run().get("career", {}).get("job_id", "")).is_empty()
		"any_skill_min":
			for skill_id in state.run().get("skills", {}):
				if int(state.run()["skills"][skill_id]) >= value:
					return true
			return false
		"liquid_min":
			return economy.liquid(state) >= value
		"business_count_min":
			return economy.owned_business_count(state) >= value
		"employee_count_min":
			return economy.employee_count(state) >= value
		"passive_min":
			return economy.passive_per_day(state) >= value
		"property_count_min":
			return economy.property_count(state) >= value
		"relationship_stage_min":
			return int(state.run().get("relationship", {}).get("stage", 0)) >= value
		"net_worth_min":
			return economy.net_worth(state) >= value
		"work_shifts_min":
			return int(state.run().get("work_shifts", 0)) >= value
		"upgrade_count_min":
			return int(state.run().get("upgrade_count", 0)) >= value
		"event_count_min":
			return int(state.run().get("event_count", 0)) >= value
	return false


func set_setting(key: String, value: Variant) -> bool:
	var meta := state.meta()
	match key:
		"currency":
			if not ["INR", "USD", "EUR"].has(str(value)):
				return false
			meta["currency"] = str(value)
		"sound", "music", "haptics", "reduced_motion":
			meta[key] = bool(value)
		_:
			return false
	return true


func mark_tutorial_seen() -> void:
	state.world()["tutorial_seen"] = true


func apply_intro_choice(choice_id: String, now_unix: int) -> Dictionary:
	## Playable 3-click FTUE opening dilemma (replaces wall-of-text tutorial).
	if state == null:
		return _failure("No active life.")
	mark_tutorial_seen()
	var deltas: Array = []
	var title := "Your First Move"
	var choice_text := ""
	var choice_desc := ""
	match choice_id:
		"barista":
			choice_text = "Take the Barista Job"
			choice_desc = "You walked into the corner café and got hired on the spot. Steady daily pay starts today."
			var jres := take_job("service_barista")
			if jres.get("ok", false):
				deltas.append({"label": "Hired: Barista (₹700/day)", "positive": true, "kind": "xp"})
			_change_attribute(state, "discipline", 2)
			deltas.append({"label": "+2 Discipline", "positive": true, "kind": "attr"})
		"gig":
			choice_text = "Grab the Freelance Gig"
			choice_desc = "You pulled an intense sprint for a local client and walked away with crisp cash in hand."
			economy.earn_cash(state, 150000, "Day 1 freelance gig")
			state.run()["energy_milli"] = maxi(0, int(state.run().get("energy_milli", 0)) - 15000)
			_change_attribute(state, "charisma", 2)
			deltas.append({"label": "+" + format_inr(150000), "positive": true, "kind": "cash"})
			deltas.append({"label": "+2 Charisma", "positive": true, "kind": "attr"})
			deltas.append({"label": "-15 EN", "positive": false, "kind": "energy"})
			_feed(
				"Day 1: Landed a quick freelance gig (+%s, +2 Charisma)." % format_inr(150000),
				"wealth",
				[{"text": "+" + format_inr(150000), "kind": "wealth"}, {"text": "+2 Charisma", "kind": "action"}]
			)
		_:
			choice_text = "Study & Sharpen Your Edge"
			choice_desc = "You spent your 18th birthday mapping your future and sharpening your mind."
			_change_attribute(state, "intelligence", 4)
			_change_attribute(state, "creativity", 3)
			_change_attribute(state, "reputation", 2)
			deltas.append({"label": "+4 Intelligence", "positive": true, "kind": "attr"})
			deltas.append({"label": "+3 Creativity", "positive": true, "kind": "attr"})
			deltas.append({"label": "+2 Reputation", "positive": true, "kind": "attr"})
			_feed(
				"Day 1: Planned your path ahead (+4 Intel, +3 Creativity).",
				"action",
				[{"text": "+4 Intel", "kind": "career"}, {"text": "+3 Creativity", "kind": "action"}]
			)
	_ensure_goal_period(state, now_unix)
	_update_peaks(true)
	return {
		"ok": true,
		"event_title": title,
		"choice_text": choice_text,
		"choice_desc": choice_desc,
		"deltas": deltas,
		"message": choice_desc,
		"achievements": _evaluate_achievements(state),
		"goals": [],
		"event": {},
	}


func current_job() -> Dictionary:
	var job_id := str(state.run().get("career", {}).get("job_id", ""))
	return content.career_by_id.get(job_id, {})


func format_inr(paise: int) -> String:
	## Compact display only; authoritative amounts are always integer paise.
	var currency := str(state.meta().get("currency", "INR"))
	if currency == "INR":
		return _format_rupees(paise)
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var rate := float(rates.get(currency, 1.0))
	var sign := "-" if paise < 0 else ""
	var value := absf(float(paise)) / 100.0 * rate
	var symbol := "$" if currency == "USD" else "€"
	if value >= 1000000000.0:
		return "%s%s%.2fB" % [sign, symbol, value / 1000000000.0]
	if value >= 1000000.0:
		return "%s%s%.2fM" % [sign, symbol, value / 1000000.0]
	if value >= 1000.0:
		return "%s%s%.1fK" % [sign, symbol, value / 1000.0]
	return "%s%s%.2f" % [sign, symbol, value]



func _format_rupees(paise: int) -> String:
	var sign := "-" if paise < 0 else ""
	var rupees := absi(paise) / 100
	var frac := absi(paise) % 100
	if rupees >= 10000000:
		return "%s₹%.2fCr" % [sign, float(rupees) / 10000000.0]
	if rupees >= 100000:
		return "%s₹%.2fL" % [sign, float(rupees) / 100000.0]
	if rupees >= 1000:
		return "%s₹%s" % [sign, _group_indian(rupees)]
	return "%s₹%d.%02d" % [sign, rupees, frac]


func _group_indian(value: int) -> String:
	var digits := str(value)
	if digits.length() <= 3:
		return digits
	var last3 := digits.substr(digits.length() - 3)
	var rest := digits.substr(0, digits.length() - 3)
	var parts: Array[String] = []
	while rest.length() > 2:
		parts.push_front(rest.substr(rest.length() - 2))
		rest = rest.substr(0, rest.length() - 2)
	if not rest.is_empty():
		parts.push_front(rest)
	parts.append(last3)
	return ",".join(parts)


func _complete_effort(target: GameState, now_unix: int, feed_text: String, metrics: Dictionary, badges: Array = []) -> Dictionary:
	target.run()["actions_taken"] = int(target.run().get("actions_taken", 0)) + 1
	target.world()["event_cooldown"] = maxi(0, int(target.world().get("event_cooldown", 0)) - 1)
	_feed(feed_text, "action", badges)
	_ensure_goal_period(target, now_unix)
	var goals: Array = []
	for metric in metrics:
		goals.append_array(_record_goal_metric(target, str(metric), int(metrics[metric]), now_unix))
	var achievements := _evaluate_achievements(target)
	var event_def: Dictionary
	if life_days() == 0 and int(target.run().get("actions_taken", 0)) == 2 and int(target.run().get("event_count", 0)) == 0 and target.world().get("pending_event", {}).is_empty():
		event_def = _trigger_early_event(true)
	else:
		event_def = _roll_event()
	return {"goals": goals, "achievements": achievements, "event": event_def}


func append_feed(text: String, kind: String, badges: Array = []) -> void:
	_feed(text, kind, badges)


func _feed(text: String, kind: String, badges: Array = []) -> void:
	var feed: Array = state.run().get("feed", [])
	var entry := {"text": text, "kind": kind, "sim_day": life_days()}
	if not badges.is_empty():
		entry["badges"] = badges
	feed.append(entry)
	while feed.size() > MAX_FEED:
		feed.pop_front()
	state.run()["feed"] = feed


func _change_attribute(target: GameState, attr: String, delta: int) -> void:
	if not ContentDB.REQUIRED_ATTRIBUTES.has(attr):
		return
	var attrs: Dictionary = target.run().get("attributes", {})
	attrs[attr] = clampi(int(attrs.get(attr, 50)) + delta, 0, 100)
	target.run()["attributes"] = attrs
	target.run()["energy_milli"] = mini(int(target.run().get("energy_milli", 0)), max_energy_milli(target))


func _change_skill(target: GameState, skill_id: String, delta: int) -> void:
	var skills: Dictionary = target.run().get("skills", {})
	if not skills.has(skill_id):
		return
	skills[skill_id] = clampi(int(skills[skill_id]) + delta, 0, 100)
	target.run()["skills"] = skills


func _build_action_message(def: Dictionary, earn: int, cash_cost: int, _notes: Array) -> String:
	var parts: Array[String] = [str(def.get("title", "Done"))]
	if earn > 0:
		parts.append("+" + format_inr(earn))
	if cash_cost > 0:
		parts.append("-" + format_inr(cash_cost))
	return " · ".join(parts)


func _pretty_key(key: String) -> String:
	var words := key.replace("_", " ").split(" ")
	var out: Array[String] = []
	for word in words:
		if word.is_empty():
			continue
		out.append(word.substr(0, 1).to_upper() + word.substr(1))
	return " ".join(out)


func _roll_lucky_break(percent_chance: int) -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(state.run().get("seed", 1)) * 31 + int(state.run().get("actions_taken", 0)) * 997 + life_days() * 131
	return rng.randi_range(0, 99) < percent_chance


func streak_bonus_pct() -> int:
	if state == null:
		return 0
	return mini(25, int(state.run().get("streak_days", 0)) * 5)


func complete_onboarding() -> void:
	if state == null:
		return
	state.world()["onboarding_step"] = 3


func is_life_over() -> bool:
	return state != null and bool(state.run().get("life_over", false))


func life_rank() -> Dictionary:
	if state == null:
		return {"tier": 1, "title": "Broke Teen", "next_title": "Hustler"}
	var nw := economy.net_worth(state)
	var has_job := not str(state.run().get("career", {}).get("job_id", "")).is_empty()
	var xp := int(state.run().get("career", {}).get("career_xp", 0))
	var biz := economy.owned_business_count(state)
	var props := economy.property_count(state)
	if biz >= 3 and nw >= 500000000:
		return {"tier": 6, "title": "Living Legend", "next_title": ""}
	if biz >= 2 and props >= 1 and nw >= 100000000:
		return {"tier": 5, "title": "City Tycoon", "next_title": "Living Legend"}
	if biz >= 1 and nw >= 10000000:
		return {"tier": 4, "title": "Block Owner", "next_title": "City Tycoon"}
	if nw >= 2500000 and (xp >= 40 or biz >= 1):
		return {"tier": 3, "title": "Rising Pro", "next_title": "Block Owner"}
	if has_job or nw >= 1000000:
		return {"tier": 2, "title": "Hustler", "next_title": "Rising Pro"}
	return {"tier": 1, "title": "Broke Teen", "next_title": "Hustler"}


func next_milestone() -> Dictionary:
	if state == null:
		return {}
	var run := state.run()
	var cash := economy.cash(state)
	var nw := economy.net_worth(state)
	var stage := unlock_stage()
	var day := life_days()
	if stage == 0:
		var has_job := not str(run.get("career", {}).get("job_id", "")).is_empty()
		var first_action := "Work Shift" if has_job else "Side Hustle"
		return {
			"id": "chapter_1",
			"overline": "CHAPTER 1 · FIRST PAYCHECK",
			"label": "Tap %s to earn your first pay & unlock + DAY" % first_action,
			"pct": 20,
			"ready": false,
			"cta_tab": "life",
			"cta_label": "",
		}
	if stage == 1:
		return {
			"id": "chapter_2",
			"overline": "CHAPTER 2 · UNLOCK TOMORROW",
			"label": "Tap + DAY below to rest & unlock Career, Workout & Self-Study",
			"pct": 100,
			"ready": true,
			"cta_tab": "life",
			"cta_label": "",
		}
	if stage == 2:
		return {
			"id": "chapter_3",
			"overline": "CHAPTER 3 · BUILD YOUR EMPIRE",
			"label": "Reach Day 3 or ₹10,000 cash to unlock the Empire tab",
			"pct": clampi(maxi(day * 50, cash * 100 / 1000000), 25, 100),
			"ready": false,
			"cta_tab": "life",
			"cta_label": "",
		}
	var has_job := not str(run.get("career", {}).get("job_id", "")).is_empty()
	var biz := economy.owned_business_count(state)
	var props := economy.property_count(state)
	if not has_job and biz == 0:
		return {"id": "no_job", "label": "Land your first job in Career", "pct": 0, "ready": true, "cta_tab": "career", "cta_label": "Jobs →"}
	var shifts := int(run.get("work_shifts", 0))
	if shifts < 3 and biz == 0:
		return {"id": "first_shifts", "label": "Work 3 shifts to build momentum (%d/3)" % shifts, "pct": shifts * 100 / 3, "ready": false, "cta_tab": "life", "cta_label": ""}
	if not bool(run.get("businesses", {}).get("freelance_agency", {}).get("owned", false)):
		var pct := mini(100, cash * 100 / 1250000)
		var ready := cash >= 1250000
		return {"id": "buy_agency", "label": "Ready! Buy Freelance Agency in Empire" if ready else "Save %s for Freelance Agency (%d%%)" % [format_inr(1250000), pct], "pct": pct, "ready": ready, "cta_tab": "business", "cta_label": "Buy →" if ready else "Empire →"}
	if int(run.get("upgrade_count", 0)) < 1:
		return {"id": "first_upgrade", "label": "Upgrade your Freelance Agency in Empire", "pct": 50, "ready": true, "cta_tab": "business", "cta_label": "Empire →"}
	if economy.employee_count(state) < 1:
		return {"id": "first_hire", "label": "Hire your first team member in Empire", "pct": 50, "ready": true, "cta_tab": "business", "cta_label": "Hire →"}
	if not bool(run.get("businesses", {}).get("retail_store", {}).get("owned", false)):
		var pct := mini(100, cash * 100 / 5000000)
		var ready := cash >= 5000000
		return {"id": "buy_retail", "label": "Ready! Open Retail Store in Empire" if ready else "Save %s for Retail Store (%d%%)" % [format_inr(5000000), pct], "pct": pct, "ready": ready, "cta_tab": "business", "cta_label": "Buy →" if ready else "Empire →"}
	if props < 1:
		var pct := mini(100, cash * 100 / 10000000)
		var ready := cash >= 10000000
		return {"id": "buy_home", "label": "Ready! Buy your first home" if ready else "Save %s for City Studio (%d%%)" % [format_inr(10000000), pct], "pct": pct, "ready": ready, "cta_tab": "wealth", "cta_label": "Buy →" if ready else "Homes →"}
	if not bool(run.get("businesses", {}).get("software_startup", {}).get("owned", false)):
		var pct := mini(100, cash * 100 / 20000000)
		var ready := cash >= 20000000
		return {"id": "buy_startup", "label": "Ready! Launch Software Startup" if ready else "Save %s for Software Startup (%d%%)" % [format_inr(20000000), pct], "pct": pct, "ready": ready, "cta_tab": "business", "cta_label": "Buy →" if ready else "Empire →"}
	if nw < 100000000:
		var pct := mini(100, nw * 100 / 100000000)
		return {"id": "nw_10l", "label": "Reach %s Net Worth (%d%%)" % [format_inr(100000000), pct], "pct": pct, "ready": false, "cta_tab": "business", "cta_label": "Empire →"}
	var lpct := mini(100, nw * 100 / 500000000)
	return {"id": "legend_50l", "label": "Become a Living Legend — %s (%d%%)" % [format_inr(500000000), lpct], "pct": lpct, "ready": lpct >= 100, "cta_tab": "business", "cta_label": "Empire →"}


func danger_warning() -> Dictionary:
	if state == null or is_life_over():
		return {}
	var run := state.run()
	var hp := int(run.get("attributes", {}).get("health", 100))
	var mood := int(run.get("attributes", {}).get("happiness", 100))
	var broke := int(run.get("broke_days", 0))
	if hp <= 20:
		return {"text": "CRITICAL HEALTH (%d)! Tap Workout now or risk collapse." % hp, "kind": "health"}
	if broke >= 3 and mood <= 20:
		return {"text": "DEBT WARNING! %d unpaid days — earn cash or face bankruptcy." % broke, "kind": "debt"}
	if mood <= 15:
		return {"text": "BURNOUT RISK! Mood is %d — take time to recover." % mood, "kind": "mood"}
	return {}


func _evaluate_life_end_conditions(day_notes: Array) -> bool:
	var run := state.run()
	var hp := int(run.get("attributes", {}).get("health", 50))
	var mood := int(run.get("attributes", {}).get("happiness", 50))
	var broke := int(run.get("broke_days", 0))

	if hp <= 0:
		if int(run.get("critical_health_days", 0)) == 0:
			run["critical_health_days"] = 1
			if economy.cash(state) >= 100000:
				economy.spend_cash(state, 100000, "Emergency ER hospital visit")
			else:
				run["liabilities_paise"] = int(run.get("liabilities_paise", 0)) + 100000
			run["attributes"]["health"] = 10
			day_notes.push_front("Rushed to the ER! Recover your health today or your run ends")
			return false
		else:
			_trigger_life_over("health_collapse", "Collapsed from Exhaustion", "Your body couldn't keep up with the grind. Every empire needs a healthy founder.")
			return true
	else:
		run["critical_health_days"] = 0

	if broke >= 5 and mood <= 10 and economy.owned_business_count(state) == 0:
		_trigger_life_over("bankruptcy", "Bankrupt & Burned Out", "Buried under unpaid bills and out of hope. Sometimes the bravest move is starting fresh.")
		return true

	if age_years() >= 75:
		_trigger_life_over("retirement", "A Full Life Lived", "At 75, you hung up your keys and looked back on the world you shaped.")
		return true
	return false


func retire_now() -> Dictionary:
	if state == null:
		return _failure("No active life.")
	if is_life_over():
		return {"ok": true, "life_over": true, "legacy": legacy_report()}
	_trigger_life_over("retirement", "Retired on Your Terms", "You stepped away at the peak of your story to enjoy the legacy you built.")
	return {"ok": true, "life_over": true, "legacy": legacy_report(), "message": "Retired!", "event": {}, "achievements": [], "goals": []}


func legacy_bonus_pct(target: GameState = null) -> int:
	var s := target if target != null else state
	return economy.legacy_bonus_pct(s)


func _normalized_legacy(raw: Variant) -> Dictionary:
	var d: Dictionary = raw.duplicate(true) if raw is Dictionary else {}
	if not d.has("legacy_points"):
		d["legacy_points"] = 0
	if not d.has("lifetime_lp_earned"):
		d["lifetime_lp_earned"] = 0
	if not d.has("lives_completed"):
		d["lives_completed"] = 0
	if not d.has("best_grade"):
		d["best_grade"] = ""
	if not d.has("best_net_worth_paise"):
		d["best_net_worth_paise"] = 0
	if not (d.get("ribbons_unlocked") is Array):
		d["ribbons_unlocked"] = []
	return d


func _grade_rank(grade: String) -> int:
	match grade:
		"S": return 5
		"A": return 4
		"B": return 3
		"C": return 2
		"F": return 1
		_: return 0


func _trigger_life_over(reason: String, headline: String, summary: String) -> void:
	_update_peaks(true)
	var run := state.run()
	run["life_over"] = true
	run["end_reason"] = reason
	run["end_headline"] = headline
	run["end_summary"] = summary
	if not bool(run.get("lp_awarded", false)):
		var rep := legacy_report()
		var peak_nw := int(rep.get("peak_net_worth_paise", 0))
		var lp_earned := maxi(1, floori(sqrt(float(maxi(0, peak_nw)) / 1000000.0)) + int(rep.get("score", 0)) / 20)
		var leg := _normalized_legacy(state.meta().get("legacy", {}))
		leg["legacy_points"] = int(leg.get("legacy_points", 0)) + lp_earned
		leg["lifetime_lp_earned"] = int(leg.get("lifetime_lp_earned", 0)) + lp_earned
		leg["lives_completed"] = int(leg.get("lives_completed", 0)) + 1
		if _grade_rank(str(rep.get("grade", ""))) > _grade_rank(str(leg.get("best_grade", ""))):
			leg["best_grade"] = str(rep.get("grade", ""))
		if peak_nw > int(leg.get("best_net_worth_paise", 0)):
			leg["best_net_worth_paise"] = peak_nw
		var ribbons: Array = leg.get("ribbons_unlocked", [])
		var rib := str(rep.get("ribbon", ""))
		if not rib.is_empty() and not ribbons.has(rib):
			ribbons.append(rib)
		leg["ribbons_unlocked"] = ribbons
		state.meta()["legacy"] = leg
		run["lp_awarded"] = true
		run["lp_earned_this_life"] = lp_earned
	_feed("LIFE COMPLETE: %s — %s" % [headline, summary], "event")


func _update_peaks(silent: bool = false) -> String:
	var run := state.run()
	var nw := economy.net_worth(state)
	if nw > int(run.get("peak_net_worth_paise", 0)):
		run["peak_net_worth_paise"] = nw
	var job := current_job()
	if not job.is_empty():
		run["peak_job_title"] = str(job.get("title", run.get("peak_job_title", "")))
	var r := life_rank()
	var tier := int(r.get("tier", 1))
	if tier > int(run.get("highest_rank_tier", 1)):
		run["highest_rank_tier"] = tier
		if not silent:
			_feed("★ RANK UP: You are now a %s!" % str(r.get("title", "")), "achievement", [{"text": "Rank Up!", "kind": "achievement"}])
			return str(r.get("title", ""))
	return ""


func unlock_stage() -> int:
	## Progressive Disclosure Stage (0..4) so Minute 0 is ultra-clean and unlocks naturally over Days 1-4.
	if state == null:
		return 4
	var run := state.run()
	var meta := state.meta()
	var days := life_days()
	var actions := int(run.get("actions_taken", 0))
	var lives_done := int(meta.get("legacy", {}).get("lives_completed", 0))
	if days >= 3 or economy.owned_business_count(state) >= 1 or actions >= 6 or lives_done >= 1:
		return 4
	if days >= 2 or economy.cash(state) >= 800000:
		return 3
	if days >= 1:
		return 2
	if actions >= 1:
		return 1
	return 0


func preview_legacy_points() -> Dictionary:
	if state == null:
		return {"lp_earned": 0, "total_lp_after": 0, "bonus_pct_after": 0, "grade": "F", "ribbon": "Cautionary Tale"}
	var rep := legacy_report()
	var peak_nw := int(rep.get("peak_net_worth_paise", 0))
	var lp := maxi(1, floori(sqrt(float(maxi(0, peak_nw)) / 1000000.0)) + int(rep.get("score", 0)) / 20)
	var cur := int(state.meta().get("legacy", {}).get("legacy_points", 0))
	var total_after := cur + lp
	return {
		"lp_earned": lp,
		"total_lp_after": total_after,
		"bonus_pct_after": mini(500, total_after * 5),
		"grade": str(rep.get("grade", "C")),
		"ribbon": str(rep.get("ribbon", "Honest Grind")),
	}


func partner_dialogue() -> String:
	if state == null:
		return ""
	var run := state.run()
	var rel: Dictionary = run.get("relationship", {})
	if not bool(rel.get("active", false)):
		return ""
	var stage := clampi(int(rel.get("stage", 0)), 0, 3)
	var affection := int(rel.get("affection", 0))
	var days_since_rel := life_days() - int(rel.get("last_interaction_day", life_days()))
	var rot := life_days() + int(run.get("actions_taken", 0))

	if days_since_rel >= 2:
		var neglect_lines := [
			"\"Three unread memes and zero coffee dates? I'm starting to think your spreadsheet loves you more.\"",
			"\"Hey stranger! Remember me? I'm the one who steals your fries.\"",
			"\"No pressure, but my coffee cup has been suspiciously lonely the last couple days.\"",
		]
		return neglect_lines[rot % neglect_lines.size()]

	if economy.owned_business_count(state) >= 1 and affection >= 50 and rot % 3 == 0:
		var proud_lines := [
			"\"Look at you running a real business — just promise you'll still split street momos with me.\"",
			"\"I walked past your place earlier and smiled like a proud parent. Don't let it go to your head.\"",
			"\"Big boss energy lately! Drinks are on the founder tonight, right?\"",
		]
		return proud_lines[(rot / 3) % proud_lines.size()]

	match stage:
		0:
			var s0 := [
				"\"Honestly, you're way funnier than I expected when we first said hi.\"",
				"\"Still thinking about that random joke you made earlier. Coffee sometime?\"",
				"\"My friends asked who I've been texting so much. I plead the fifth.\"",
				"\"You've got good energy — let's grab street food before the week vanishes.\"",
			]
			return s0[rot % s0.size()]
		1:
			var s1 := [
				"\"Hanging out with you is easily the best part of my week.\"",
				"\"You're officially my favorite person to complain about traffic with.\"",
				"\"I saved you the corner seat at our café. Don't make me guard it for nothing.\"",
				"\"Somehow two hours with you always feels like ten minutes.\"",
			]
			return s1[rot % s1.size()]
		2:
			var s2 := [
				"\"I caught myself grinning at my phone again. Totally your fault.\"",
				"\"Let's sneak out for late-night kulfi and pretend we have zero deadlines tomorrow.\"",
				"\"Everything feels a little lighter when you're in my corner.\"",
				"\"You + me + questionable street chaat = undefeated combo.\"",
			]
			return s2[rot % s2.size()]
		_:
			var s3 := [
				"\"Whatever empire you build, I'm just glad we're building a life together.\"",
				"\"Still my favorite teammate after all these days. Ready for tomorrow?\"",
				"\"Home isn't the address — it's coming back to you at the end of a long shift.\"",
				"\"From day one to now, I'd still pick you every single time.\"",
			]
			return s3[rot % s3.size()]


func legacy_report() -> Dictionary:
	var run := state.run()
	var peak_nw := maxi(int(run.get("peak_net_worth_paise", 0)), economy.net_worth(state))
	var biz := economy.owned_business_count(state)
	var props := economy.property_count(state)
	var upgrades := int(run.get("upgrade_count", 0))
	var xp := int(run.get("career", {}).get("career_xp", 0))
	var rel_stage := int(run.get("relationship", {}).get("stage", 0))
	var ach_count := (run.get("achievements", []) as Array).size()

	var nw_score := 5
	if peak_nw >= 500000000:
		nw_score = 45
	elif peak_nw >= 200000000:
		nw_score = 38
	elif peak_nw >= 50000000:
		nw_score = 30
	elif peak_nw >= 10000000:
		nw_score = 20
	elif peak_nw >= 1000000:
		nw_score = 12
	var emp_score := mini(25, biz * 5 + upgrades + props * 3)
	var life_score := mini(30, xp / 10 + rel_stage * 3 + ach_count)
	var total := clampi(nw_score + emp_score + life_score, 0, 100)

	var grade := "F"
	var ribbon := "Cautionary Tale"
	if total >= 85:
		grade = "S"
		ribbon = "Self-Made Legend"
	elif total >= 65:
		grade = "A"
		ribbon = "City Tycoon"
	elif total >= 45:
		grade = "B"
		ribbon = "Rising Hustler"
	elif total >= 25:
		grade = "C"
		ribbon = "Honest Grind"

	var leg := _normalized_legacy(state.meta().get("legacy", {}))
	var total_lp := int(leg.get("legacy_points", 0))
	return {
		"grade": grade,
		"ribbon": ribbon,
		"score": total,
		"reason": str(run.get("end_reason", "")),
		"headline": str(run.get("end_headline", "Life Complete")),
		"summary": str(run.get("end_summary", "")),
		"peak_net_worth_paise": peak_nw,
		"days_lived": life_days() + 1,
		"age_reached": age_string(),
		"peak_job": str(run.get("peak_job_title", "Self-Employed")) if not str(run.get("peak_job_title", "")).is_empty() else "Self-Employed",
		"businesses_owned": biz,
		"properties_owned": props,
		"rank_title": str(life_rank().get("title", "Broke Teen")),
		"achievements_count": ach_count,
		"lp_earned": int(run.get("lp_earned_this_life", 0)),
		"total_lp": total_lp,
		"legacy_bonus_pct": mini(500, total_lp * 5),
		"lives_completed": int(leg.get("lives_completed", 0)),
		"best_grade": str(leg.get("best_grade", "")),
	}


func _action_flavor(action_id: String, earn: int, lucky: bool) -> String:
	var idx := (int(state.run().get("actions_taken", 0)) + life_days()) % 3
	match action_id:
		"side_hustle":
			if lucky:
				return "★ LUCKY BREAK! Client tipped double for your hustle (+%s)." % format_inr(earn)
			var lines := [
				"Pulled a sharp freelance sprint for a local client (+%s)." % format_inr(earn),
				"Fixed a broken landing page over late-night chai (+%s)." % format_inr(earn),
				"Flipped a quick design gig before dinner (+%s)." % format_inr(earn),
			]
			return lines[idx]
		"self_study":
			var lines := [
				"Fell into a focused 2-hour study groove (+5 Intel, +2 Disc).",
				"Read a sharp chapter and scribbled notes on your wall (+5 Intel, +2 Disc).",
				"Practiced hard problems until everything clicked (+5 Intel, +2 Disc).",
			]
			return lines[idx]
		"exercise":
			var lines := [
				"Crushed a twilight 5K run along the boulevard (+6 Health, +3 Mood).",
				"Hit the gym hard — your mind feels clear again (+6 Health, +3 Mood).",
				"Sweated out the week's stress with a full workout (+6 Health, +3 Mood).",
			]
			return lines[idx]
		"network":
			var lines := [
				"Met sharp founders at a rooftop mixer (+5 Charisma, +3 Rep).",
				"Traded stories over coffee with someone connected (+5 Charisma, +3 Rep).",
				"Worked the room and left three strong impressions (+5 Charisma, +3 Rep).",
			]
			return lines[idx]
		"volunteer":
			var lines := [
				"Spent the afternoon helping out at the neighborhood drive (+6 Rep, +4 Mood).",
				"Pitched in for a local cause — people remembered your name (+6 Rep, +4 Mood).",
				"Gave back to the block and walked home smiling (+6 Rep, +4 Mood).",
			]
			return lines[idx]
	return _pretty_key(action_id)


func _rel_flavor(action_id: String, partner_name: String) -> String:
	var idx := (int(state.run().get("actions_taken", 0)) + life_days()) % 3
	match action_id:
		"meet":
			return "Crossed paths with %s and immediately clicked." % partner_name
		"spend_time":
			var lines := [
				"Split street food with %s until midnight." % partner_name,
				"Walked through twilight streets laughing with %s." % partner_name,
				"Lost track of time over coffee with %s." % partner_name,
			]
			return lines[idx]
		"heart_to_heart":
			var lines := [
				"Had an honest late-night talk with %s — trust deepened." % partner_name,
				"Opened up to %s about where you want life to go." % partner_name,
				"Shared real fears and big dreams with %s." % partner_name,
			]
			return lines[idx]
		"commit":
			return "Made it official with %s!" % partner_name
	return "Spent time with %s." % partner_name


func _guard_event() -> bool:
	return state.world().get("pending_event", {}).is_empty()


func _failure(message: String) -> Dictionary:
	return {"ok": false, "message": message, "event": {}, "achievements": [], "goals": []}
