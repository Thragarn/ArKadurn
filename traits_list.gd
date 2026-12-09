extends VBoxContainer

@export var trait_template: PackedScene
@export var assets_list: VBoxContainer      ## TraitList1
@export var handicaps_list: VBoxContainer   ## TraitList2
@export var type_label: Label               ## The "Type" label in Hboxtrait

@export_group("Categories")
@export var race_categories: Dictionary[String, String] = {
	"kaphrax": "Arthropod",
	"illithid": "Cephalopod",
	"thassalian": "Thalassan",
	"kemoggon": "Ungulate",
	"iyawana": "Murine",
	"kenshar": "Carnivoran",
	"asvyn": "Avian",
	"ganwatl": "Squamatan",
}
@export var category_colors: Dictionary[String, Color] = {
	"Arthropod": Color("#f84e8a"),
	"Thalassan": Color("#5498d2"),
	"Murine": Color("#cfeb35"),
	"Ungulate": Color("#27d90f"),
	"Cephalopod": Color("#e64ef8"),
	"Carnivoran": Color("#ffff00"),
	"Squamatan": Color("#f86c06"),
	"Avian": Color("#ffc000"),
}
@export var fallback_color: Color = Color.WHITE

@export_group("Bold Text")
@export var bold_font: Font                      ## Empty = keep the template's bold font
@export var bold_font_size: int = 0              ## 0 = keep the template's size
@export var bold_color: Color = Color.WHITE
@export var bold_outline_size: int = 0
@export var bold_outline_color: Color = Color.BLACK


func display_race_traits(race_id: String, plural: String) -> void:
	var category: String = race_categories.get(race_id, "")
	var color: Color = category_colors.get(category, fallback_color)

	if type_label:
		type_label.text = category
		type_label.add_theme_color_override("font_color", color)

	for list in [assets_list, handicaps_list]:
		if list:
			for child in list.get_children():
				child.queue_free()

	if trait_template == null or assets_list == null or handicaps_list == null:
		push_warning("TraitsList: assign trait_template, assets_list and handicaps_list in the Inspector.")
		return

	for trait_id in DataManager.zoomorphic.keys():
		var entry: Dictionary = DataManager.zoomorphic[trait_id]
		if not _has_access(entry.get("access", []), race_id):
			continue  # also skips lycan-only traits (empty access)

		var target := handicaps_list if str(entry.get("type", "")) == "handicap" else assets_list
		var row = trait_template.instantiate()
		target.add_child(row)  # must come BEFORE set_trait (@onready)
		row.set_trait(
			str(trait_id).capitalize() + ":",
			color,
			_format_number(entry.get("cost", 0)),
			_build_description(entry, plural),
			_names(entry.get("requires", [])),
			_names(entry.get("excludes", [])))
		_apply_bold_font(row.text_label)


# "all", the race itself, or one of its subraces (e.g. "ganwatl_kekoatla")
func _has_access(access, race_id: String) -> bool:
	if typeof(access) == TYPE_STRING:
		return access == "all"
	for a in access:
		var s := str(a)
		if s == race_id or s.begins_with(race_id + "_"):
			return true
	return false


func _names(list) -> String:
	if typeof(list) != TYPE_ARRAY or list.is_empty():
		return ""
	var parts: Array[String] = []
	for item in list:
		parts.append(str(item).capitalize())
	return ", ".join(parts)


func _build_description(entry: Dictionary, plural: String) -> String:
	var values := {"plural": plural}
	for effect in entry.get("effects", []):
		if effect.has("modifier") and effect.has("value"):
			values[effect["modifier"]] = _format_number(effect["value"])
	var text: String = str(entry.get("description", "")).format(values)
	return _style_bold(text)


func _format_number(v) -> String:
	if typeof(v) == TYPE_FLOAT and is_equal_approx(v, round(v)):
		return str(int(v))
	return str(v)


func _style_bold(text: String) -> String:
	var open := "[b][color=#%s][outline_size=%d][outline_color=#%s]" % [
		bold_color.to_html(true), bold_outline_size, bold_outline_color.to_html(true)]
	var close := "[/outline_color][/outline_size][/color][/b]"
	return text.replace("[b]", open).replace("[/b]", close)


func _apply_bold_font(label: RichTextLabel) -> void:
	if bold_font:
		label.add_theme_font_override("bold_font", bold_font)
	if bold_font_size > 0:
		label.add_theme_font_size_override("bold_font_size", bold_font_size)
