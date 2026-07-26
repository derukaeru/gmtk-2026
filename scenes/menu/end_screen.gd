extends CanvasLayer

@onready var condition: Label = $condition

func _on_menu_pressed():
	SceneChanger.change_scene("main")
	GameManager.reset()


func _on_new_pressed():
	SceneChanger.change_scene("menu")
