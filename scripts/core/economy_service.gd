class_name EconomyService
extends RefCounted

## The only system allowed to mutate money. All currency is int64 paise.
## Financial calculations are integer/fixed-point; no float currency.

const DAY_SECONDS := 86400
const LEDGER_LIMIT := 100
const CAREER_BUSINESS_SYNERGY := {
	"freelance_agency": ["creative", "entrepreneurship"],
	"retail_store": ["service", "business", "finance"],
	"software_startup": ["technology", "entrepreneurship", "finance"],
}

var content: ContentDB


func legacy_bonus_pct(state: GameState) -> int:
	if state == null:
		return 0
	var lp := int(state.meta().get("legacy", {}).get("legacy_points", 0))
	return clampi(lp * 5, 0, 500)


func has_career_synergy(state: GameState, biz_id: String) -> bool:
	if state == null:
		return false
	var job_id := str(state.run().get("career", {}).get("job_id", ""))
	if job_id.is_empty():
		return false
	var job: Dictionary = content.career_by_id.get(job_id, {})
	var path_id := str(job.get("path_id", ""))
	if path_id.is_empty():
		return false
	var paths: Array = CAREER_BUSINESS_SYNERGY.get(biz_id, [])
	return paths.has(path_id)


func _init(content_db: ContentDB) -> void:
	content = content_db


func cash(state: GameState) -> int:
	return int(state.run().get("cash_paise", 0))


func savings(state: GameState) -> int:
	return int(state.run().get("savings_paise", 0))


func pending(state: GameState) -> int:
	return int(state.run().get("pending_income_paise", 0))


func liquid(state: GameState) -> int:
	return cash(state) + savings(state)


func earn_cash(state: GameState, amount: int, reason: String) -> void:
	if amount <= 0:
		return
	state.run()["cash_paise"] = cash(state) + amount
	state.run()["lifetime_earned_paise"] = int(state.run().get("lifetime_earned_paise", 0)) + amount
	_record(state, "income", amount, reason)


func spend_cash(state: GameState, amount: int, reason: String) -> bool:
	if amount < 0:
		return false
	if amount == 0:
		return true
	if cash(state) < amount:
		return false
	state.run()["cash_paise"] = cash(state) - amount
	state.run()["lifetime_spent_paise"] = int(state.run().get("lifetime_spent_paise", 0)) + amount
	_record(state, "expense", -amount, reason)
	return true


func add_pending(state: GameState, amount: int, reason: String) -> void:
	if amount <= 0:
		return
	state.run()["pending_income_paise"] = pending(state) + amount
	# Pending income can be large; keep source metadata for the UI without ledger spam.
	state.run()["pending_source"] = reason


func collect_pending(state: GameState) -> int:
	var amount := pending(state)
	if amount <= 0:
		return 0
	state.run()["pending_income_paise"] = 0
	earn_cash(state, amount, "Collected passive income")
	return amount


func deposit_savings(state: GameState, amount: int) -> bool:
	if amount <= 0 or cash(state) < amount:
		return false
	state.run()["cash_paise"] = cash(state) - amount
	state.run()["savings_paise"] = savings(state) + amount
	_record(state, "transfer", 0, "Moved to savings")
	return true


func withdraw_savings(state: GameState, amount: int) -> bool:
	if amount <= 0 or savings(state) < amount:
		return false
	state.run()["savings_paise"] = savings(state) - amount
	state.run()["cash_paise"] = cash(state) + amount
	_record(state, "transfer", 0, "Moved from savings")
	return true


func passive_rates(state: GameState) -> Dictionary:
	## All rates are paise per simulated day.
	var business_revenue := 0
	var business_operating := 0
	var wages := 0
	var property_rent := 0
	var property_maintenance := 0
	for biz_def in content.businesses:
		var biz_id := str(biz_def.get("id", ""))
		var biz_state: Dictionary = state.run().get("businesses", {}).get(biz_id, {})
		if not bool(biz_state.get("owned", false)):
			continue
		var rev := business_revenue_for(biz_def, biz_state, state)
		var ops := business_operating_for(biz_def, biz_state)
		var emp_w := employee_wages_for(biz_def, biz_state)
		var base_net := rev - ops - emp_w
		if base_net > 0 and has_career_synergy(state, biz_id):
			rev += base_net * 20 / 100
		business_revenue += rev
		business_operating += ops
		wages += emp_w
	for prop_def in content.properties:
		var prop_id := str(prop_def.get("id", ""))
		if bool(state.run().get("properties", {}).get(prop_id, {}).get("owned", false)):
			property_rent += int(prop_def.get("daily_rent_paise", 0))
			property_maintenance += int(prop_def.get("daily_maintenance_paise", 0))
	return {
		"business_revenue": business_revenue,
		"business_operating": business_operating,
		"wages": wages,
		"property_rent": property_rent,
		"property_maintenance": property_maintenance,
	}


func business_net_for(def: Dictionary, biz_state: Dictionary, state: GameState = null) -> int:
	var net := business_revenue_for(def, biz_state, state) - business_operating_for(def, biz_state) - employee_wages_for(def, biz_state)
	if state != null and net > 0 and has_career_synergy(state, str(def.get("id", ""))):
		net = net * 120 / 100
	return net


func business_revenue_for(def: Dictionary, biz_state: Dictionary, state: GameState = null) -> int:
	if not bool(biz_state.get("owned", false)):
		return 0
	var total := int(def.get("base_revenue_paise_per_day", 0))
	var level := int(biz_state.get("upgrade_level", 0))
	var upgrades: Array = def.get("upgrades", [])
	for i in mini(level, upgrades.size()):
		total += int(upgrades[i].get("revenue_bonus_paise_per_day", 0))
	for emp_id in biz_state.get("employees", []):
		var emp: Dictionary = content.employee_by_id.get(str(emp_id), {})
		total += int(emp.get("revenue_bonus_paise_per_day", 0))
	# Reputation is demand: it scales gross revenue, not operating costs.
	var reputation := clampi(int(biz_state.get("reputation", 0)), 0, 100)
	var gross := total * (100 + reputation) / 100
	var lp_pct := legacy_bonus_pct(state)
	if lp_pct > 0:
		gross = gross * (100 + lp_pct) / 100
	return gross


func business_operating_for(def: Dictionary, biz_state: Dictionary) -> int:
	if not bool(biz_state.get("owned", false)):
		return 0
	var total := int(def.get("base_operating_paise_per_day", 0))
	var level := int(biz_state.get("upgrade_level", 0))
	var upgrades: Array = def.get("upgrades", [])
	for i in mini(level, upgrades.size()):
		total += int(upgrades[i].get("operating_bonus_paise_per_day", 0))
	return total


func employee_wages_for(_def: Dictionary, biz_state: Dictionary) -> int:
	var total := 0
	for emp_id in biz_state.get("employees", []):
		var emp: Dictionary = content.employee_by_id.get(str(emp_id), {})
		total += int(emp.get("wage_paise_per_day", 0))
	return total


func passive_per_day(state: GameState) -> int:
	var rates := passive_rates(state)
	var net: int = int(rates["business_revenue"]) - int(rates["business_operating"]) - int(rates["wages"])
	net += int(rates["property_rent"]) - int(rates["property_maintenance"])
	var savings_interest := int(savings(state)) * int(content.balance.get("savings", {}).get("annual_interest_bps", 0)) / (10000 * 365)
	net += savings_interest
	return maxi(0, net)


func accrue_passive(state: GameState, game_seconds: int) -> Dictionary:
	## Settle business/property net profit and savings interest for the interval.
	## Integer remainders are persisted so repeated settlements never lose or
	## duplicate fractional paise.
	if game_seconds <= 0:
		return {"net": 0, "business_revenue": 0, "business_operating": 0, "wages": 0, "property_rent": 0, "property_maintenance": 0, "savings_interest": 0}
	var rates := passive_rates(state)
	var revenue := int(rates["business_revenue"])
	var operating := int(rates["business_operating"])
	var wages := int(rates["wages"])
	var rent := int(rates["property_rent"])
	var maintenance := int(rates["property_maintenance"])
	var net_rate: int = revenue - operating - wages + rent - maintenance
	var net := 0
	if net_rate > 0:
		var numerator: int = net_rate * game_seconds + int(state.clock().get("income_remainder", 0))
		net = numerator / DAY_SECONDS
		state.clock()["income_remainder"] = numerator % DAY_SECONDS
		add_pending(state, net, "Business and property net profit")

	var interest := _settle_savings_interest(state)
	var summary := {
		"net": net + interest,
		"business_revenue": _prorated(revenue, game_seconds),
		"business_operating": _prorated(operating, game_seconds),
		"wages": _prorated(wages, game_seconds),
		"property_rent": _prorated(rent, game_seconds),
		"property_maintenance": _prorated(maintenance, game_seconds),
		"savings_interest": interest,
	}
	return summary


func _prorated(rate_per_day: int, seconds: int) -> int:
	return int(rate_per_day * seconds / DAY_SECONDS)


func _settle_savings_interest(state: GameState) -> int:
	var current_day: int = int(state.world().get("sim_seconds", 0)) / DAY_SECONDS
	var last_day: int = int(state.clock().get("last_interest_day", 0))
	if current_day <= last_day:
		return 0
	var days := current_day - last_day
	state.clock()["last_interest_day"] = current_day
	var savings_balance := savings(state)
	if savings_balance <= 0:
		state.clock()["interest_remainder"] = 0
		return 0
	var bps := int(content.balance.get("savings", {}).get("annual_interest_bps", 0))
	var denom := 365 * 10000
	var daily_num: int = savings_balance * bps
	var base_per_day: int = daily_num / denom
	var remainder_per_day: int = daily_num % denom
	var numerator: int = remainder_per_day * days + int(state.clock().get("interest_remainder", 0))
	var interest: int = base_per_day * days + numerator / denom
	state.clock()["interest_remainder"] = numerator % denom
	if interest > 0:
		add_pending(state, interest, "Savings interest")
	return interest


func net_worth(state: GameState) -> int:
	var total := cash(state) + savings(state) + pending(state)
	for biz_def in content.businesses:
		var biz_id := str(biz_def.get("id", ""))
		var biz_state: Dictionary = state.run().get("businesses", {}).get(biz_id, {})
		if bool(biz_state.get("owned", false)):
			total += int(biz_state.get("book_value_paise", 0))
	for prop_def in content.properties:
		var prop_id := str(prop_def.get("id", ""))
		var prop_state: Dictionary = state.run().get("properties", {}).get(prop_id, {})
		if bool(prop_state.get("owned", false)):
			total += int(prop_state.get("purchase_price_paise", 0))
	total -= int(state.run().get("liabilities_paise", 0))
	return total


func buy_business(state: GameState, biz_id: String) -> Dictionary:
	var def: Dictionary = content.business_by_id.get(biz_id, {})
	if def.is_empty():
		return {"ok": false, "message": "Unknown business."}
	var biz_state: Dictionary = state.run()["businesses"].get(biz_id, _new_business_state())
	if bool(biz_state.get("owned", false)):
		return {"ok": false, "message": "You already own this business."}
	var price := int(def.get("cost_paise", 0))
	if not spend_cash(state, price, "Acquired " + str(def.get("name", biz_id))):
		return {"ok": false, "message": "Not enough cash."}
	biz_state["owned"] = true
	biz_state["book_value_paise"] = price
	biz_state["reputation"] = int(def.get("base_reputation", 0))
	state.run()["businesses"][biz_id] = biz_state
	return {"ok": true, "message": "Acquired " + str(def.get("name", biz_id)) + "."}


func upgrade_business(state: GameState, biz_id: String) -> Dictionary:
	var def: Dictionary = content.business_by_id.get(biz_id, {})
	if def.is_empty():
		return {"ok": false, "message": "Unknown business."}
	var biz_state: Dictionary = state.run()["businesses"].get(biz_id, {})
	if not bool(biz_state.get("owned", false)):
		return {"ok": false, "message": "Acquire this business first."}
	var upgrades: Array = def.get("upgrades", [])
	var level := int(biz_state.get("upgrade_level", 0))
	if level >= upgrades.size():
		return {"ok": false, "message": "This business is fully upgraded."}
	var upgrade: Dictionary = upgrades[level]
	var cost := int(upgrade.get("cost_paise", 0))
	if not spend_cash(state, cost, "Upgraded " + str(def.get("name", biz_id))):
		return {"ok": false, "message": "Not enough cash."}
	biz_state["upgrade_level"] = level + 1
	biz_state["book_value_paise"] = int(biz_state.get("book_value_paise", 0)) + cost
	biz_state["reputation"] = mini(100, int(biz_state.get("reputation", 0)) + int(upgrade.get("reputation_bonus", 0)))
	state.run()["businesses"][biz_id] = biz_state
	return {"ok": true, "message": "Upgraded to " + str(upgrade.get("name", "next level")) + "."}


func hire_employee(state: GameState, biz_id: String, employee_id: String) -> Dictionary:
	var def: Dictionary = content.business_by_id.get(biz_id, {})
	var emp: Dictionary = content.employee_by_id.get(employee_id, {})
	if def.is_empty() or emp.is_empty():
		return {"ok": false, "message": "Unknown business or employee."}
	var biz_state: Dictionary = state.run()["businesses"].get(biz_id, {})
	if not bool(biz_state.get("owned", false)):
		return {"ok": false, "message": "Acquire this business first."}
	if not emp.get("allowed_businesses", []).has(biz_id):
		return {"ok": false, "message": "That role does not work here."}
	var employees: Array = biz_state.get("employees", [])
	if employees.has(employee_id):
		return {"ok": false, "message": "You already hired this role."}
	if employees.size() >= int(def.get("max_employees", 0)):
		return {"ok": false, "message": "Your business is fully staffed."}
	var fee := int(emp.get("hiring_fee_paise", 0))
	if not spend_cash(state, fee, "Hired " + str(emp.get("name", employee_id))):
		return {"ok": false, "message": "Not enough cash for the hiring fee."}
	employees.append(employee_id)
	biz_state["employees"] = employees
	state.run()["businesses"][biz_id] = biz_state
	return {"ok": true, "message": str(emp.get("name", employee_id)) + " joined the team."}


func buy_property(state: GameState, property_id: String) -> Dictionary:
	var def: Dictionary = content.property_by_id.get(property_id, {})
	if def.is_empty():
		return {"ok": false, "message": "Unknown property."}
	var prop_state: Dictionary = state.run()["properties"].get(property_id, {})
	if bool(prop_state.get("owned", false)):
		return {"ok": false, "message": "You already own this property."}
	var price := int(def.get("price_paise", 0))
	if not spend_cash(state, price, "Bought " + str(def.get("name", property_id))):
		return {"ok": false, "message": "Not enough cash."}
	prop_state["owned"] = true
	prop_state["purchase_price_paise"] = price
	prop_state["purchased_sim_second"] = int(state.world().get("sim_seconds", 0))
	state.run()["properties"][property_id] = prop_state
	return {"ok": true, "message": "Bought " + str(def.get("name", property_id)) + "."}


func owned_business_count(state: GameState) -> int:
	var count := 0
	for biz_state in state.run().get("businesses", {}).values():
		if bool(biz_state.get("owned", false)):
			count += 1
	return count


func employee_count(state: GameState) -> int:
	var count := 0
	for biz_state in state.run().get("businesses", {}).values():
		count += biz_state.get("employees", []).size()
	return count


func property_count(state: GameState) -> int:
	var count := 0
	for prop_state in state.run().get("properties", {}).values():
		if bool(prop_state.get("owned", false)):
			count += 1
	return count


func _new_business_state() -> Dictionary:
	return {
		"owned": false,
		"upgrade_level": 0,
		"employees": [],
		"book_value_paise": 0,
		"reputation": 0,
	}


func _record(state: GameState, kind: String, amount: int, reason: String) -> void:
	var ledger: Array = state.meta().get("ledger", [])
	ledger.append({
		"kind": kind,
		"amount_paise": amount,
		"balance_paise": cash(state),
		"reason": reason,
		"sim_day": int(state.world().get("sim_seconds", 0)) / DAY_SECONDS,
	})
	while ledger.size() > LEDGER_LIMIT:
		ledger.pop_front()
	state.meta()["ledger"] = ledger
