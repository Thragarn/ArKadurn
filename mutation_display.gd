extends VBoxContainer

@onready var title_label: Label = %mutatitle
@onready var cost_value_label: Label = %mutavalue
@onready var text_label: RichTextLabel = %mutatext

func set_mutation(title: String, cost: String, bbcode: String) -> void:
	title_label.text = title
	cost_value_label.text = cost
	text_label.bbcode_enabled = true
	text_label.text = bbcode
