extends Control

@onready var title = $Title
@onready var restart_button_label = $RestartButton/RestartButtonLabel

func _ready() -> void:
	title.text = tr("game_over")
	restart_button_label.text = tr("again")
	Global.mana = 5
	Global.enemy_number = 0
	Global.player_health = 100
	Global.current_scene_link = "first"
	Global.current_background_image_path = "res://sprites/backgrounds/background.jpg"
	Global.turn = 0
	Global.current_tile_resource = preload("res://tiles/sword.tres")
	Global.player_tile_resources = [
		preload("res://tiles/sword.tres"),
		preload("res://tiles/sword.tres"),
		preload("res://tiles/sword.tres"),
		preload("res://tiles/shield.tres"),
		preload("res://tiles/shield.tres"),
		preload("res://tiles/shield.tres"),
	]
	Bridge.storage.set(["mana", "enemy_number", "player_health", "pikabu_turn", "player_tile_resources"], [Global.mana, Global.enemy_number, Global.player_health, Global.turn, JSON.stringify(get_tile_resources_path())])
	#set_cloud_variables()
	
func get_tile_resources_path():
	var new_array = []
	for tile in Global.player_tile_resources:
		new_array.append(tile.resource_path)
	return new_array
	
#func set_cloud_variables():
	#GP.Player.set_value("mana", Global.mana)
	#GP.Player.set_value("enemy_number", Global.enemy_number)
	#GP.Player.set_value("player_health", Global.player_health)
	#GP.Player.set_value("pikabu_turn", Global.turn)
	#GP.Player.set_value("player_tile_resources", JSON.stringify(get_tile_resources_path()))
	#GP.Player.sync()

func _on_restart_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/choice_scene.tscn")
