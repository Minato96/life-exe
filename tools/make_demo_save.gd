extends SceneTree

## Developer tool: create a representative local save for screenshots and
## manual QA. Not included in the exported game (tools/ is filtered out).

func _init() -> void:
	var db := ContentDB.load_default()
	var econ := EconomyService.new(db)
	var sim := SimulationEngine.new(db, econ)
	var now := int(Time.get_unix_time_from_system())
	var state := sim.create_life("Alex", "middle_class", 424242, now)
	var run := state.run()
	run["attributes"] = {"intelligence": 74, "charisma": 61, "discipline": 63, "creativity": 55, "health": 88, "happiness": 79, "reputation": 52}
	run["skills"] = {"programming": 58, "communication": 46, "management": 31, "marketing": 24, "finance": 25, "negotiation": 34, "creativity": 28, "leadership": 26}
	run["cash_paise"] = 18200000
	run["savings_paise"] = 4500000
	run["pending_income_paise"] = 0
	run["career"] = {"job_id": "tech_senior", "career_xp": 150, "total_shifts": 18, "total_earnings_paise": 3600000}
	run["actions_taken"] = 27
	run["work_shifts"] = 18
	run["upgrade_count"] = 5
	run["event_count"] = 3
	run["businesses"]["freelance_agency"] = {"owned": true, "upgrade_level": 4, "employees": ["junior_freelancer", "account_manager", "ops_lead"], "book_value_paise": 5600000, "reputation": 38}
	run["businesses"]["retail_store"] = {"owned": true, "upgrade_level": 2, "employees": ["sales_associate", "inventory_clerk"], "book_value_paise": 4200000, "reputation": 27}
	run["businesses"]["software_startup"] = {"owned": true, "upgrade_level": 1, "employees": ["junior_engineer"], "book_value_paise": 3100000, "reputation": 14}
	run["properties"]["city_apartment"] = {"owned": true, "purchase_price_paise": 40000000, "purchased_sim_second": 20 * 86400}
	run["relationship"] = {"active": true, "name": "Maya", "affection": 64, "trust": 58, "compatibility": 74, "stage": 2, "met_sim_second": 15 * 86400}
	run["achievements"] = ["first_job", "first_salary", "first_skill", "first_business", "first_employee", "positive_cashflow", "first_property", "romance", "first_upgrade", "liquid_10k"]
	run["feed"] = [
		{"text": "Hired as Senior Developer · ₹2,500/day.", "kind": "career", "sim_day": 40},
		{"text": "Upgraded to Client CRM. Revenue and reputation increased.", "kind": "business", "sim_day": 52},
		{"text": "Maya joined the story. Trust is earned slowly.", "kind": "relationship", "sim_day": 58},
		{"text": "A client emergency cost ₹6,000 and taught a useful lesson.", "kind": "event", "sim_day": 64},
		{"text": "Bought City Apartment. The keys are real.", "kind": "wealth", "sim_day": 72},
	]
	state.world()["tutorial_seen"] = true
	state.world()["sim_seconds"] = 88 * 86400
	state.world()["event_cooldown"] = 2
	state.world()["event_history"] = ["client_trouble", "mentor_coffee"]
	state.clock()["last_tick_unix"] = now - 7200
	state.meta()["currency"] = "INR"
	var goals: Dictionary = state.meta()["goals"]
	goals["daily_counters"] = {"actions": 3, "collections": 1, "events": 1}
	goals["weekly_counters"] = {"work_shifts": 2, "upgrades": 1, "courses": 0}
	goals["daily_claimed"] = ["daily_collect"]
	goals["weekly_claimed"] = []
	state.meta()["goals"] = goals
	var manager := SaveManager.new("user://demo_saves", "life_0")
	var result := manager.save(state, now)
	print("DEMO_SAVE=" + str(result.get("ok", false)) + " " + manager.primary_path())
	print("DEMO_PATH=" + ProjectSettings.globalize_path(manager.primary_path()))
	quit(0)
