class_name GameState
extends RefCounted

## Single authoritative game state. Systems receive this object, never copies
## of individual values. Persistence lives here so schema changes are localized.

const SCHEMA_VERSION := 1

var data: Dictionary = {}


func _init(initial: Dictionary = {}) -> void:
	if initial.is_empty():
		data = {
			"run": {},
			"world": {},
			"meta": {},
			"clock": {},
		}
	else:
		data = initial


func run() -> Dictionary:
	return data["run"]


func world() -> Dictionary:
	return data["world"]


func meta() -> Dictionary:
	return data["meta"]


func clock() -> Dictionary:
	return data["clock"]


func duplicate_data() -> Dictionary:
	return data.duplicate(true)


func snapshot() -> Dictionary:
	return data.duplicate(true)


static func canonical(value: Variant) -> Variant:
	# Sort dictionary keys recursively so checksums are stable across saves.
	if value is Dictionary:
		var out: Dictionary = {}
		var keys: Array = value.keys()
		keys.sort()
		for key in keys:
			out[str(key)] = canonical(value[key])
		return out
	if value is Array:
		var arr: Array = []
		for item in value:
			arr.append(canonical(item))
		return arr
	if value is float and is_finite(value) and is_equal_approx(value, roundf(value)):
		# JSON parsers may hand whole numbers back as floats; normalizing keeps
		# checksums stable across a save/load round-trip.
		return int(value)
	return value


static func checksum_data(state_data: Dictionary) -> String:
	var text := JSON.stringify(canonical(state_data), "", false)
	return text.sha256_text()


func checksum() -> String:
	return checksum_data(data)


func state_hash() -> String:
	return checksum()
