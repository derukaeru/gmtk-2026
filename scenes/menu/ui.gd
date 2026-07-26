extends CanvasLayer

@onready var tooltip: Label = $tooltip

func set_tooltip(text: String) -> void:
	tooltip.show()
	tooltip.text = text

func hide_tooltip() -> void:
	tooltip.hide()
	tooltip.text = ""
