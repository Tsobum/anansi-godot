class_name MasterData
extends RefCounted
## Read-only access to master data v2 (res://data/v2/*.json, exported from the owner's sheet).

const DIR := "res://data/v2/"
const TABS: Array[String] = ["AI_INT_Tiers", "Abilities", "Affixes", "Bosses", "Buildings", "Classes", "Encounters",
	"Equip_Groups", "Equipment", "Jobs", "Loot", "Monsters", "Progression", "Quests", "Tuning"]

const OPTIONAL_TABS: Array[String] = ["Races"] ## used as soon as the sheet has them

var html: bool ## played with the HTML game's numbers, for the comparison tests
var _rows := {}
var _by_id := {}
var _tuning := {}
var quest_loot := {} ## item id -> [price, enhancement]
var raiders := {} ## raid recipe of the HTML game (until it has a home in the sheet)

## html_numbers: use the HTML game's own value wherever it differs from the sheet (data/html_parity.json).
func _init(html_numbers := true) -> void:
	html = html_numbers
	for tab: String in TABS + OPTIONAL_TABS:
		if tab in OPTIONAL_TABS and not FileAccess.file_exists(DIR + tab + ".json"):
			_rows[tab] = []
			_by_id[tab] = {}
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + tab + ".json"))
		assert(parsed is Array, "Master data tab missing or broken: " + tab)
		_rows[tab] = parsed
		var index := {}
		for row: Dictionary in parsed:
			if row.has("id"):
				index[row["id"]] = row
		_by_id[tab] = index
	for row: Dictionary in _rows["Tuning"]:
		_tuning[row["key"]] = row["value"]
	var other: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/html_parity.json"))
	raiders = other.raiders
	quest_loot = other.quest_loot
	for key: String in other.tuning:
		if html_numbers or not _tuning.has(key):
			_tuning[key] = other.tuning[key]
	for tab: String in other.rows:
		for id: String in other.rows[tab]:
			if not _by_id[tab].has(id):
				_by_id[tab][id] = {}
				_rows[tab].append(_by_id[tab][id])
			var target: Dictionary = _by_id[tab][id]
			for col: String in other.rows[tab][id]:
				if html_numbers or not target.has(col):
					target[col] = other.rows[tab][id][col]

func rows(tab: String) -> Array:
	return _rows[tab]

func row(tab: String, id: String) -> Dictionary:
	assert(_by_id[tab].has(id), "No %s row '%s'" % [tab, id])
	return _by_id[tab][id]

func tuning(key: String) -> Variant:
	assert(_tuning.has(key), "No Tuning key " + key)
	return _tuning[key]

func has_row(tab: String, id: String) -> bool:
	return _by_id.has(tab) and _by_id[tab].has(id)

## "a=1; b=[1,2]" in an ability's params column -> {a: 1, b: [1, 2]}
static func params(row_: Dictionary) -> Dictionary:
	var out := {}
	for part: String in str(row_.get("params", "")).split(";", false):
		var eq := part.find("=")
		if eq > 0:
			var text := part.substr(eq + 1).strip_edges()
			var value: Variant = JSON.parse_string(text) if text.is_valid_float() or text.begins_with("[") else text
			out[part.substr(0, eq).strip_edges()] = value
	return out
