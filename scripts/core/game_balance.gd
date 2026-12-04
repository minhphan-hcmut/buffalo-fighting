class_name GameBalance
extends Node
## Single lookup for every tuning number, read from two files under res://data/:
## - `balance.json`: gameplay rules (movement, combat, clash, arena, timing). Changing
##   these changes how a match plays and must stay identical on host and client.
## - `presentation.json`: look and feel only (camera, animation, VFX, HUD, tutorial,
##   announcer, outro). Changing these never changes a match result.
## A key may live in only one file; duplicates are reported as errors.

const PATH := "res://data/balance.json"
const PRESENTATION_PATH := "res://data/presentation.json"
static var values: Dictionary = {}
static var _values_loaded := false


func _ready() -> void:
	_load_values()


static func _load_values() -> void:
	if _values_loaded:
		return
	_values_loaded = true
	var gameplay := DataFile.load_json(PATH)
	var valid_gameplay := not gameplay.is_empty()
	if valid_gameplay:
		for key: Variant in gameplay:
			if typeof(gameplay[key]) not in [TYPE_INT, TYPE_FLOAT]:
				push_error("Invalid type for tuning key '%s' in %s: expected number" % [key, PATH])
				valid_gameplay = false
	var presentation := DataFile.load_json(PRESENTATION_PATH)
	var valid_presentation := not presentation.is_empty()
	if valid_presentation:
		for key: Variant in presentation:
			if typeof(presentation[key]) not in [TYPE_INT, TYPE_FLOAT]:
				push_error("Invalid type for tuning key '%s' in %s: expected number" % [key, PRESENTATION_PATH])
				valid_presentation = false
	values = gameplay.duplicate()
	for key in presentation:
		if gameplay.has(key):
			push_error("Tuning key '%s' is in both %s and %s" % [key, PATH, PRESENTATION_PATH])
		else:
			values[key] = presentation[key]
	if not valid_gameplay or not valid_presentation:
		values.clear()


## Number stored under `key`, or `fallback` when no data file defines it.
static func get_number(key: String, fallback: float = NAN) -> float:
	_load_values()
	if not values.has(key):
		if is_nan(fallback):
			push_error("Required tuning key '%s' is missing from %s and %s" % [key, PATH, PRESENTATION_PATH])
			return 0.0
		return fallback
	var value: Variant = values[key]
	if typeof(value) not in [TYPE_INT, TYPE_FLOAT]:
		push_error("Tuning key '%s' must be numeric" % key)
		return 0.0
	return float(value)


## Integer stored under `key`, or `fallback` when no data file defines it.
static func get_int(key: String, fallback: int = -2147483648) -> int:
	_load_values()
	if not values.has(key):
		if fallback == -2147483648:
			push_error("Required tuning key '%s' is missing from %s and %s" % [key, PATH, PRESENTATION_PATH])
			return 0
		return fallback
	var value: Variant = values[key]
	if typeof(value) != TYPE_INT and (typeof(value) != TYPE_FLOAT or not is_equal_approx(float(value), roundf(float(value)))):
		push_error("Tuning key '%s' must be an integer" % key)
		return 0
	return int(value)


## Angle stored in degrees under `key`, returned in radians.
static func get_angle(key: String, fallback: float = 0.0) -> float:
	return deg_to_rad(get_number(key, fallback))
