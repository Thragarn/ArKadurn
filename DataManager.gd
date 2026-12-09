extends Node

# ===== DATA PATHS: the only place to edit when you move files =====
const RACE_DIR := "res://GameData/RaceResources/"
const RULES_DIR := "res://GameData/Rules/"

const RACES_TABLE := RACE_DIR + "racestxt.txt"
const ASSETS_JSON := RACE_DIR + "assets.json"
const HANDICAPS_JSON := RACE_DIR + "handicaps.json"
const ZOOMORPHIC_JSON := RACE_DIR + "zoomorphic.json"
const MUTATIONS_JSON := RACE_DIR + "mutations.json"
const TATTOOS_JSON := RACE_DIR + "tattoos.json"
const JINN_PLANES_JSON := RACE_DIR + "jinn_planes.json"
const DESCRIPTIONS_DIR := RACE_DIR + "txts/"
const PORTRAITS_DIR := RACE_DIR + "imgs/"

const SKILLS_TABLE := RULES_DIR + "skills.txt"
const STATS_TABLE := RULES_DIR + "stats.txt"
const TALENTS_JSON := RULES_DIR + "talents.json"
const TALENT_HANDICAPS_JSON := RULES_DIR + "talent_handicaps.json"

# Memory databases
var races: Dictionary = {}
var assets: Dictionary = {}
var handicaps: Dictionary = {}
var skills: Dictionary = {}
var mutations: Dictionary = {}
var zoomorphic: Dictionary = {}

func _ready() -> void:
	load_json_database(ASSETS_JSON, assets)
	load_json_database(HANDICAPS_JSON, handicaps)
	load_race_txt(RACES_TABLE)
	load_skills_txt(SKILLS_TABLE)
	load_json_database(MUTATIONS_JSON, mutations)
	load_json_database(ZOOMORPHIC_JSON, zoomorphic)

# ===== HELPERS: other scripts ask DataManager instead of reopening files =====
func get_plural(race_id: String) -> String:
	var plural = races.get(race_id, {}).get("plural", null)
	if plural == null or str(plural).is_empty():
		return race_id.capitalize()
	return str(plural)


func get_subraces(race_id: String) -> Array[String]:
	var result: Array[String] = []
	var raw = races.get(race_id, {}).get("subraces", null)
	if raw == null:
		return result
	for sub in str(raw).replace('"', '').split(",", false):
		var clean := sub.strip_edges()
		if not clean.is_empty():
			result.append(clean)
	return result


func get_description_path(race_id: String) -> String:
	return DESCRIPTIONS_DIR + race_id + ".txt"


# 1. Standard JSON file loader
func load_json_database(file_path: String, target_dict: Dictionary) -> void:
	if not FileAccess.file_exists(file_path):
		printerr("Database file not found: ", file_path)
		return
		
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	if error == OK:
		var data = json.get_data()
		for key in data.keys():
			target_dict[key] = data[key]
	else:
		printerr("JSON Parse Error in ", file_path, " line ", json.get_error_line(), ": ", json.get_error_message())

# 2. Advanced Tab-Delimited TXT Line-by-Line Loader
func load_race_txt(file_path: String) -> void:
	if not FileAccess.file_exists(file_path):
		printerr("TXT database file not found: ", file_path)
		return
		
	var file = FileAccess.open(file_path, FileAccess.READ)
	
	# UPDATED: Grab the header row using tab delimiter "\t"
	var raw_headers = file.get_csv_line("\t")
	if raw_headers.size() == 0: return
	
	var headers: Array = []
	for h in raw_headers:
		headers.append(h.strip_edges().replace('"', ''))
	
	while not file.eof_reached():
		# UPDATED: Split lines using tab delimiter "\t"
		var row = file.get_csv_line("\t")
		if row.size() < headers.size() or row[0].strip_edges() == "": 
			continue # Skip empty or corrupted lines
			
		var race_data = {}
		var current_race_id = row[0].strip_edges().replace('"', '')
		
		# Map columns into a dictionary for clean variable access
		for i in range(1, headers.size()):
			var header_title = headers[i]
			var raw_cell_value = row[i].strip_edges()
			
			# Clean up outer string quotes left by spreadsheet exports
			if raw_cell_value.begins_with('"') and raw_cell_value.ends_with('"'):
				raw_cell_value = raw_cell_value.substr(1, raw_cell_value.length() - 2)
			
			# Type conversion: Convert numerical text fields to actual floats/ints
			if raw_cell_value == "" or raw_cell_value == "NaN":
				race_data[header_title] = null
			elif raw_cell_value.is_valid_float():
				race_data[header_title] = raw_cell_value.to_float()
			else:
				race_data[header_title] = raw_cell_value
				
		races[current_race_id] = race_data
	file.close()
	print("Database pipeline fully loaded! Total races registered: ", races.size())

func load_skills_txt(file_path: String) -> void:
	if not FileAccess.file_exists(file_path):
		printerr("Skills TXT file not found: ", file_path)
		return

	var file = FileAccess.open(file_path, FileAccess.READ)

	var raw_headers = file.get_csv_line("\t")
	if raw_headers.size() == 0: return

	var headers: Array = []
	for h in raw_headers:
		headers.append(h.strip_edges().replace('"', ''))

	while not file.eof_reached():
		var row = file.get_csv_line("\t")
		if row.size() < headers.size() or row[0].strip_edges() == "":
			continue

		var skill_key = row[0].strip_edges()
		var skill_data = {}

		for i in range(1, headers.size()):
			var header_title = headers[i]
			var raw_cell_value = row[i].strip_edges()
			if raw_cell_value.begins_with('"') and raw_cell_value.ends_with('"'):
				raw_cell_value = raw_cell_value.substr(1, raw_cell_value.length() - 2)
			skill_data[header_title] = raw_cell_value

		skills[skill_key] = skill_data
	file.close()
	print("Skills database loaded! Total skills registered: ", skills.size())
