extends VBoxContainer

@export var mutation_template: PackedScene

@export_group("Bold Text")
@export var bold_font: Font                      ## Empty = keep the template's bold font
@export var bold_font_size: int = 0              ## 0 = keep the template's size
@export var bold_color: Color = Color.WHITE
@export var bold_outline_size: int = 0
@export var bold_outline_color: Color = Color.BLACK

# Mutations never change between races, so the list is built once
func _ready() -> void:
	display_mutations()


func display_mutations() -> void:
	for child in get_children():
		child.queue_free()

	if mutation_template == null:
		push_warning("MutationList: no mutation_template assigned in the Inspector.")
		return

	var plural := DataManager.get_plural("geleton")
	for mutation_id in DataManager.mutations.keys():
		var entry: Dictionary = DataManager.mutations[mutation_id]
		var row = mutation_template.instantiate()
		add_child(row)  # must come BEFORE set_mutation (@onready)
		row.set_mutation(
			str(mutation_id).capitalize() + ":",
			_format_cost(entry.get("ep_cost", "")),
			_build_description(entry, plural))
		_apply_bold_font(row.text_label)


# "6+2*{stack}" -> "8+2/stack" (first purchase, then increase per stack)
func _format_cost(cost) -> String:
	if typeof(cost) == TYPE_STRING:
		var regex := RegEx.create_from_string("^\\s*(\\d+)\\s*\\+\\s*(\\d+)\\s*\\*\\s*\\{stack\\}\\s*$")
		var m := regex.search(cost)
		if m:
			var base := m.get_string(1).to_int()
			var step := m.get_string(2).to_int()
			return "%d+%d/stack" % [base + step, step]
		return cost
	return _format_number(cost)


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
