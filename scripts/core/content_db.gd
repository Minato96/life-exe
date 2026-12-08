class_name ContentDB
extends RefCounted

## Read-only, validated content. UI and simulation read definitions from here;
## no gameplay text or balance numbers are hardcoded into UI scripts.

const REQUIRED_ATTRIBUTES := [
	"intelligence", "charisma", "discipline", "creativity",
	"health", "happiness", "reputation",
]
const REQUIRED_SKILLS := [
	"programming", "communication", "management", "marketing",
	"finance", "negotiation", "creativity", "leadership",
]
const REQUIRED_BALANCE_KEYS := [
	"seconds_per_game_day", "offline_cap_hours", "starting_age",
	"energy", "events", "savings", "currency",
]

var balance: Dictionary = {}
var backgrounds: Array = []
var actions: Array = []
var skills: Array = []
var careers: Array = []
var businesses: Array = []
var employees: Array = []
var properties: Array = []
var events: Array = []
var achievements: Array = []
var goals: Dictionary = {}
var relationship: Dictionary = {}

var background_by_id: Dictionary = {}
var action_by_id: Dictionary = {}
var skill_by_id: Dictionary = {}
var career_by_id: Dictionary = {}
var business_by_id: Dictionary = {}
var employee_by_id: Dictionary = {}
var property_by_id: Dictionary = {}
var event_by_id: Dictionary = {}
var achievement_by_id: Dictionary = {}
var career_paths: Dictionary = {}
var career_path_order: Array = []
var relationship_actions_by_id: Dictionary = {}

var errors: Array[String] = []


static func load_default() -> ContentDB:
	var db := ContentDB.new()
	db.load_from_dir("res://data")
	return db


func load_from_dir(dir_path: String) -> bool:
	balance = _load_json_object(dir_path.path_join("game_balance.json"))
	backgrounds = _load_json_array(dir_path.path_join("backgrounds.json"))
	actions = _load_json_array(dir_path.path_join("actions.json"))
	skills = _load_json_array(dir_path.path_join("skills.json"))
	careers = _load_json_array(dir_path.path_join("careers.json"))
	businesses = _load_json_array(dir_path.path_join("businesses.json"))
	employees = _load_json_array(dir_path.path_join("employees.json"))
	properties = _load_json_array(dir_path.path_join("properties.json"))
	events = _load_json_array(dir_path.path_join("events.json"))
	achievements = _load_json_array(dir_path.path_join("achievements.json"))
	goals = _load_json_object(dir_path.path_join("goals.json"))
	relationship = _load_json_object(dir_path.path_join("relationships.json"))
	_index()
	errors = validate()
	for error_text in errors:
		push_error("CONTENT: " + error_text)
	return errors.is_empty()


func _load_json_array(path: String) -> Array:
	var value: Variant = _load_json(path)
	if value is Array:
		return value
	if not errors.has("Could not load array: " + path):
		errors.append("Could not load array: " + path)
	return []


func _load_json_object(path: String) -> Dictionary:
	var value: Variant = _load_json(path)
	if value is Dictionary:
		return value
	errors.append("Could not load object: " + path)
	return {}



func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		errors.append("Missing content file: " + path)
		return null
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		errors.append("Unreadable content file: " + path)
		return null
	var text := f.get_as_text()
	f.close()
	var json := JSON.new()
	var parse_err := json.parse(text)
	if parse_err != OK:
		errors.append("Invalid JSON in %s at line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return null
	return json.data


func _index() -> void:
	background_by_id = _index_by_id(backgrounds, "background")
	action_by_id = _index_by_id(actions, "action")
	skill_by_id = _index_by_id(skills, "skill")
	career_by_id = _index_by_id(careers, "career")
	business_by_id = _index_by_id(businesses, "business")
	employee_by_id = _index_by_id(employees, "employee")
	property_by_id = _index_by_id(properties, "property")
	event_by_id = _index_by_id(events, "event")
	achievement_by_id = _index_by_id(achievements, "achievement")
	career_paths = {}
	career_path_order = []
	for role in careers:
		var path_name := str(role.get("path", ""))
		if not career_paths.has(path_name):
			career_paths[path_name] = []
			career_path_order.append(path_name)
		career_paths[path_name].append(role)
	relationship_actions_by_id = {}
	for step in relationship.get("actions", []):
		if step is Dictionary:
			relationship_actions_by_id[str(step.get("id", ""))] = step


func _index_by_id(items: Array, label: String) -> Dictionary:
	var out: Dictionary = {}
	for item in items:
		if not (item is Dictionary):
			errors.append("%s entry is not an object" % label)
			continue
		var id := str(item.get("id", ""))
		if id.is_empty():
			errors.append("%s is missing id" % label)
		elif out.has(id):
			errors.append("Duplicate %s id: %s" % [label, id])
		else:
			out[id] = item
	return out


func validate() -> Array[String]:
	var problems: Array[String] = []
	for key in REQUIRED_BALANCE_KEYS:
		if not balance.has(key):
			problems.append("balance missing key: " + key)
	if balance.get("seconds_per_game_day", 0) <= 0:
		problems.append("seconds_per_game_day must be positive")
	if balance.get("offline_cap_hours", 0) <= 0:
		problems.append("offline_cap_hours must be positive")
	if backgrounds.is_empty():
		problems.append("no backgrounds")
	for bg in backgrounds:
		if not bg.has("cash_paise") or int(bg.get("cash_paise", -1)) < 0:
			problems.append("background %s needs non-negative cash_paise" % bg.get("id", "?"))
		var ranges: Dictionary = bg.get("attribute_ranges", {})
		for attr in REQUIRED_ATTRIBUTES:
			if not ranges.has(attr):
				problems.append("background %s missing %s range" % [bg.get("id", "?"), attr])
		for skill_id in bg.get("starting_skills", {}).keys():
			if not skill_by_id.has(skill_id):
				problems.append("background %s references unknown skill %s" % [bg.get("id", "?"), skill_id])
	if skills.size() != 8:
		problems.append("expected 8 skills, found %d" % skills.size())
	for skill_id in REQUIRED_SKILLS:
		if not skill_by_id.has(skill_id):
			problems.append("missing skill: " + skill_id)
	if career_path_order.size() != 6:
		problems.append("expected 6 career paths, found %d" % career_path_order.size())
	for role in careers:
		for skill_id in role.get("requirements", {}).get("skills", {}).keys():
			if not skill_by_id.has(skill_id):
				problems.append("career %s references unknown skill %s" % [role.get("id", "?"), skill_id])
		for skill_id in role.get("skill_gains", {}).keys():
			if not skill_by_id.has(skill_id):
				problems.append("career %s grants unknown skill %s" % [role.get("id", "?"), skill_id])
	if businesses.size() != 3:
		problems.append("expected 3 businesses, found %d" % businesses.size())
	var upgrade_count := 0
	for biz in businesses:
		var ups: Array = biz.get("upgrades", [])
		upgrade_count += ups.size()
		for emp_id in biz.get("employee_ids", []):
			if not employee_by_id.has(emp_id):
				problems.append("business %s references unknown employee %s" % [biz.get("id", "?"), emp_id])
		for up in ups:
			if int(up.get("cost_paise", 0)) <= 0:
				problems.append("business %s has invalid upgrade cost" % biz.get("id", "?"))
	if upgrade_count < 15:
		problems.append("expected at least 15 business upgrades, found %d" % upgrade_count)
	if employees.size() < 10:
		problems.append("expected at least 10 employee roles, found %d" % employees.size())
	for emp in employees:
		for biz_id in emp.get("allowed_businesses", []):
			if not business_by_id.has(biz_id):
				problems.append("employee %s references unknown business %s" % [emp.get("id", "?"), biz_id])
	if properties.size() != 5:
		problems.append("expected 5 properties, found %d" % properties.size())
	if events.size() < 20:
		problems.append("expected 20 events, found %d" % events.size())
	for event in events:
		if not event.has("trigger") or not event.has("choices"):
			problems.append("event %s missing trigger/choices" % event.get("id", "?"))
			continue
		if event["choices"].size() < 2:
			problems.append("event %s needs at least 2 choices" % event.get("id", "?"))
		for choice in event["choices"]:
			if not choice.has("text") or not choice.has("effects"):
				problems.append("event %s has malformed choice" % event.get("id", "?"))
	if achievements.size() < 10:
		problems.append("expected at least 10 achievements, found %d" % achievements.size())
	for ach in achievements:
		if not ach.has("condition") or not ach.has("reward_paise"):
			problems.append("achievement %s missing condition/reward" % ach.get("id", "?"))
	if goals.get("daily", []).size() < 3 or goals.get("weekly", []).size() < 3:
		problems.append("goals.json needs at least 3 daily and 3 weekly goals")
	var stages: Array = relationship.get("stage_names", [])
	if stages.size() != 4:
		problems.append("relationship stage_names must have 4 entries")
	if relationship.get("actions", []).size() != 4:
		problems.append("expected 4 relationship actions")
	return problems


func all_skill_ids() -> Array:
	return skill_by_id.keys()


func get_balance_int(key: String, fallback: int = 0) -> int:
	return int(balance.get(key, fallback))


func get_game_day_seconds() -> int:
	# Real seconds per simulated day. The economy uses game seconds internally.
	return int(balance.get("seconds_per_game_day", 60))
