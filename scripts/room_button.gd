extends TextureButton

var chests_prizes = ['mana', 'evil_chest']
var baton_prizes = ['heal']
var baton_queston_number = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]

@export var room: Room

#func _ready() -> void:
	#texture_normal = room.image


func _on_pressed() -> void:
	randomize()
	if room.type == 0 || room.type == 4:
		get_tree().change_scene_to_file("res://scenes/battle_scene.tscn")
	if room.type == 1:
		Dialogic.VAR.chests_prize = chests_prizes.pick_random()
		Dialogic.start("chest")
	if room.type == 2:
		Dialogic.start("heal")
	if room.type == 3:
		Dialogic.VAR.baton_prize = baton_prizes.pick_random()
		Dialogic.start("baton_" + str(baton_queston_number.pick_random()))
	
