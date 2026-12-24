class_name MasterData
extends RefCounted
## Read-only access to master data v2 (res://data/v2/*.json, exported from the owner's sheet).

const DIR := "res://data/v2/"
const TABS: Array[String] = ["AI_INT_Tiers", "Abilities", "Affixes", "Bosses", "Buildings", "Classes", "Encounters",
	"Equip_Groups", "Equipment", "Jobs", "Loot", "Monsters", "Progression", "Quests", "Tuning"]

var _rows := {}
var _by_id := {}
var _tuning := {}

func _init() -> void:
	for tab in TABS:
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

func rows(tab: String) -> Array:
	return _rows[tab]

func row(tab: String, id: String) -> Dictionary:
	assert(_by_id[tab].has(id), "No %s row '%s'" % [tab, id])
	return _by_id[tab][id]

func tuning(key: String) -> Variant:
	assert(_tuning.has(key), "No Tuning key " + key)
	return _tuning[key]
