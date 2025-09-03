extends Control

@onready var title: Label = $Title
@onready var start_label: Label = $StartButton/StartLabel

func _ready() -> void:
	title.text = tr('start_title')
	start_label.text = tr('start_button')


func _on_texture_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/choice_scene.tscn")
