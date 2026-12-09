extends VBoxContainer

@onready var title_label: Label = %zootitle
@onready var cost_label: Label = %zoocost
@onready var text_label: RichTextLabel = %zoobody
@onready var requires_value: Label = %what1
@onready var excludes_value: Label = %what2
@onready var terms_box: HBoxContainer = $zooterms
@onready var requires_label: Label = $zooterms/requires
@onready var excludes_label: Label = $zooterms/excludes
@onready var separator: Control = $zooterms/separator

func set_trait(title: String, title_color: Color, cost: String, bbcode: String,
		requires: String, excludes: String) -> void:
	title_label.text = title
	title_label.add_theme_color_override("font_color", title_color)
	cost_label.text = cost
	text_label.bbcode_enabled = true
	text_label.text = bbcode

	# Requires / Excludes: only shown when the trait has them
	var has_requires := not requires.is_empty()
	var has_excludes := not excludes.is_empty()
	requires_label.visible = has_requires
	requires_value.visible = has_requires
	requires_value.text = requires
	excludes_label.visible = has_excludes
	excludes_value.visible = has_excludes
	excludes_value.text = excludes
	separator.visible = has_requires and has_excludes
	terms_box.visible = has_requires or has_excludes
