class_name SaveManager
extends RefCounted

## Versioned, checksummed, atomic local saves with two rotating backups and
## explicit migration from schema v0.

const FORMAT := "life_exe_save"
const CURRENT_VERSION := 1
const SLOT := "life_0"

var saves_dir: String = "user://saves"
var slot: String = SLOT


func _init(dir_override: String = "", slot_override: String = "") -> void:
	if not dir_override.is_empty():
		saves_dir = dir_override
	if not slot_override.is_empty():
		slot = slot_override


func primary_path() -> String:
	return saves_dir.path_join(slot + ".json")


func backup_path(index: int) -> String:
	return saves_dir.path_join(slot + ".json.bak%d" % index)


func tmp_path() -> String:
	return saves_dir.path_join(slot + ".json.tmp")


func ensure_dir() -> Error:
	if DirAccess.dir_exists_absolute(saves_dir):
		return OK
	return DirAccess.make_dir_recursive_absolute(saves_dir)


func has_save() -> bool:
	# A zero-byte file is not a save. This happens after an abrupt emulator
	# crash; the title should offer a new life instead of a broken Continue.
	for path in [primary_path(), backup_path(1), backup_path(2)]:
		if not FileAccess.file_exists(path):
			continue
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			var size := f.get_length()
			f.close()
			if size > 0:
				return true
	return false


func save(state: GameState, now_unix: int) -> Dictionary:
	## Returns {ok: bool, error: String, path: String}
	var err := ensure_dir()
	if err != OK:
		return {"ok": false, "error": "Could not create save directory (%s)." % err, "path": ""}
	var envelope := {
		"format": FORMAT,
		"schema_version": CURRENT_VERSION,
		"saved_at_unix": now_unix,
		"state": state.snapshot(),
		"checksum": state.checksum(),
	}
	var text := JSON.stringify(envelope, "\t", false)
	var tmp := tmp_path()
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "Could not open temporary save file.", "path": ""}
	f.store_string(text)
	f.flush()
	f.close()

	# Back up the existing good primary before replacing it.
	if FileAccess.file_exists(primary_path()):
		if FileAccess.file_exists(backup_path(2)):
			DirAccess.remove_absolute(backup_path(2))
		if FileAccess.file_exists(backup_path(1)):
			DirAccess.rename_absolute(backup_path(1), backup_path(2))
		DirAccess.copy_absolute(primary_path(), backup_path(1))
		DirAccess.remove_absolute(primary_path())

	var rename_err := DirAccess.rename_absolute(tmp, primary_path())
	if rename_err != OK:
		return {"ok": false, "error": "Could not commit save (%s)." % rename_err, "path": ""}
	return {"ok": true, "error": "", "path": primary_path()}


func load_state() -> Dictionary:
	## Returns {ok, state, source, recovered, error, version}
	var candidates := [primary_path(), backup_path(1), backup_path(2)]
	var errors: Array[String] = []
	for idx in candidates.size():
		var path: String = candidates[idx]
		if not FileAccess.file_exists(path):
			continue
		var result := _read_candidate(path, idx)
		if result.get("ok", false):
			result["recovered"] = idx > 0
			result["source"] = path
			return result
		errors.append("%s: %s" % [path.get_file(), result.get("error", "invalid")])
	return {
		"ok": false,
		"state": null,
		"source": "",
		"recovered": false,
		"version": 0,
		"error": "No valid save found. " + " | ".join(errors),
	}


func _read_candidate(path: String, idx: int) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"ok": false, "error": "unreadable"}
	var text := f.get_as_text()
	f.close()
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return {"ok": false, "error": "invalid JSON"}
	var envelope: Dictionary = json.data
	if envelope.get("format", "") != FORMAT:
		return {"ok": false, "error": "wrong format"}
	var version := int(envelope.get("schema_version", -1))
	if version < 0 or version > CURRENT_VERSION:
		return {"ok": false, "error": "unsupported schema %d" % version}
	if not (envelope.get("state") is Dictionary):
		return {"ok": false, "error": "missing state"}
	var state_data: Dictionary = envelope["state"]
	var checksum := str(envelope.get("checksum", ""))
	if checksum.is_empty() or checksum != GameState.checksum_data(state_data):
		return {"ok": false, "error": "checksum mismatch"}
	if version < CURRENT_VERSION:
		var migrated := migrate(state_data, version)
		if migrated.is_empty():
			return {"ok": false, "error": "migration from v%d failed" % version}
		state_data = migrated
	var state := GameState.new(state_data)
	if state.world().is_empty() or state.run().is_empty():
		return {"ok": false, "error": "incomplete state"}
	return {
		"ok": true,
		"state": state,
		"version": version,
		"source": path,
		"recovered": idx > 0,
		"error": "",
	}


static func migrate(state_data: Dictionary, from_version: int) -> Dictionary:
	var migrated := state_data.duplicate(true)
	var version := from_version
	while version < CURRENT_VERSION:
		match version:
			0:
				# v0 predates skills, wealth, relationships, meta settings and
				# the split clock. Fill every new field explicitly.
				var run: Dictionary = migrated.get("run", {})
				if not (run.get("skills") is Dictionary):
					run["skills"] = {
						"programming": 0, "communication": 0, "management": 0,
						"marketing": 0, "finance": 0, "negotiation": 0,
						"creativity": 0, "leadership": 0,
					}
				if not run.has("savings_paise"):
					run["savings_paise"] = 0
				if not run.has("pending_income_paise"):
					run["pending_income_paise"] = 0
				if not run.has("properties"):
					run["properties"] = {}
				if not run.has("relationship"):
					run["relationship"] = {
						"active": false, "name": "", "affection": 0,
						"trust": 0, "compatibility": 0, "stage": 0,
						"met_sim_second": 0,
					}
				if not run.has("achievements"):
					run["achievements"] = []
				if not run.has("businesses"):
					run["businesses"] = {}
				if not run.has("work_shifts"):
					run["work_shifts"] = 0
				if not run.has("upgrade_count"):
					run["upgrade_count"] = 0
				if not run.has("event_count"):
					run["event_count"] = 0
				if not run.has("energy_milli"):
					var old_energy := int(run.get("energy", 100))
					run["energy_milli"] = clampi(old_energy * 1000, 0, 100000)
				if not run.has("liabilities_paise"):
					run["liabilities_paise"] = 0
				migrated["run"] = run
				var meta: Dictionary = migrated.get("meta", {})
				if not meta.has("currency"):
					meta["currency"] = "INR"
				if not meta.has("sound"):
					meta["sound"] = true
				if not meta.has("music"):
					meta["music"] = true
				if not meta.has("haptics"):
					meta["haptics"] = true
				if not meta.has("ledger"):
					meta["ledger"] = []
				if not meta.has("reduced_motion"):
					meta["reduced_motion"] = false
				if not meta.has("goals"):
					meta["goals"] = {"day_key": 0, "week_key": 0, "daily_counters": {}, "weekly_counters": {}, "daily_claimed": [], "weekly_claimed": []}
				migrated["meta"] = meta
				var clock: Dictionary = migrated.get("clock", {})
				if not clock.has("last_tick_unix"):
					clock["last_tick_unix"] = int(clock.get("last_income_unix", 0))
				if not clock.has("income_remainder"):
					clock["income_remainder"] = 0
				if not clock.has("last_interest_day"):
					clock["last_interest_day"] = 0
				if not clock.has("interest_remainder"):
					clock["interest_remainder"] = 0
				if not clock.has("energy_remainder"):
					clock["energy_remainder"] = 0
				if not clock.has("anomalies"):
					clock["anomalies"] = 0
				migrated["clock"] = clock
				var world: Dictionary = migrated.get("world", {})
				if not world.has("sim_seconds"):
					world["sim_seconds"] = int(world.get("sim_day", 0)) * 86400
				if not world.has("delayed_effects"):
					world["delayed_effects"] = []
				if not world.has("event_history"):
					world["event_history"] = []
				if not world.has("event_attempt"):
					world["event_attempt"] = 0
				if not world.has("event_cooldown"):
					world["event_cooldown"] = 0
				if not world.has("pending_event"):
					world["pending_event"] = {}
				migrated["world"] = world
				version = 1
			_:
				return {}
	if migrated.is_empty():
		return {}
	return migrated


func delete_all() -> bool:
	var ok := true
	var candidates := [primary_path(), backup_path(1), backup_path(2), tmp_path()]
	for path in candidates:
		if FileAccess.file_exists(path):
			var err := DirAccess.remove_absolute(path)
			if err != OK:
				ok = false
	return ok
