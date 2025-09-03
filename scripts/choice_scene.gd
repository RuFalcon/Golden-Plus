extends Control

@onready var title = $Title
@onready var room_container = $RoomContainer

@export var rooms: Array[Room]
@onready var current_rooms: Dictionary = {
	0: [0,0],
	1: [0,1,2],
	2: [0,1,2],
	3: [0,1,2,3],
	4: [0,0],
	5: [0,0],
	6: [0,1,2,3],
	7: [0,1,2],
	8: [0,1,2],
	9: [3],
	10: [4],
	11: [0,1,2,3],
	12: [0,0],
	13: [0,0],
	14: [0,0],
	15: [0,1,2],
	16: [0,1,2,3],
	17: [0,1,2],
	18: [0,1,2],
	19: [0,1,2],
	20: [3],
	21: [4],
	22: [0,1,2],
	23: [0,1,2,3],
	24: [0,0],
	25: [0,1,2],
	26: [3],
	27: [4],
}

@onready var room_button1 = $RoomContainer/RoomButton
@onready var room_button2 = $RoomContainer/RoomButton2

@onready var mana_container = $ManaContainer
@onready var mana_label = $ManaContainer/Mana/ManaLabel
@onready var mana_bar = $ManaContainer/ManaBar
@onready var player_bar = $PlayerBar
@onready var player_bar_label = $PlayerBar/PlayerHeart/PlayerBarLabel

func _ready() -> void:
	Bridge.storage.get(["mana", "enemy_number", "player_health", "pikabu_turn", "player_tile_resources"], Callable(self, "_on_storage_get_completed"))
	await get_tree().create_timer(0.6).timeout
	title.text = tr("choose_path")
	if Global.turn == 0:
		Dialogic.start("first")
	else:
		Dialogic.start("map")
	Dialogic.signal_event.connect(_on_dialogic_signal)
	$BackgroundImage.texture = load(Global.current_background_image_path)
	get_random_rooms()
	mana_bar.max_value = Global.mana
	mana_label.text = str(Global.mana)
	mana_bar.value = Global.mana
	player_bar.value = Global.player_health
	player_bar_label.text = str(Global.player_health)
	
	
func _on_storage_get_completed(success, data):
	if success:
		if data[0] != null:
			Global.mana = int(data[0])
		else:
			# No data for the key 'level'
			print("No mana")

		if data[1] != null:
			Global.enemy_number = int(data[1])
		else:
			# No data for the key 'coins'
			print("No Enemy number")
			
		if data[2] != null:
			Global.player_health = int(data[2])
		else:
			# No data for the key 'coins'
			print("No player_health")
			
			
		if data[3] != null:
			Global.turn = int(data[3])
		else:
			# No data for the key 'coins'
			print("No turn")
			
		if data[4] != null:
			var json = JSON.new()
			var error = json.parse(data[4])
			if error == OK:
				Global.player_tile_resources.clear()
				for my_tile in json.data:
					Global.player_tile_resources.append(load(my_tile))
				
		else:
			# No data for the key 'coins'
			print("No inventory")

func get_random_rooms():
	randomize()
	if (Global.turn == 0):
		room_button1.room = rooms[0]
		room_button1.texture_normal = room_button1.room.image
		room_button2.room = rooms[0]
		room_button2.texture_normal = room_button2.room.image
	elif (Global.turn == 9 || Global.turn == 20 || Global.turn == 26):
		room_button1.room = rooms[3]
		room_button1.texture_normal = room_button1.room.image
		room_button2.hide()
		#room_button2.room = rooms[3]
		#room_button2.texture_normal = room_button2.room.image
	elif (Global.turn == 10 || Global.turn == 21 || Global.turn == 27):
		room_button1.room = rooms[4]
		room_button1.texture_normal = room_button1.room.image
		room_button2.hide()
		#room_button2.room = rooms[4]
		#room_button2.texture_normal = room_button2.room.image
	else:
		for room_child in room_container.get_children():
			var random_float = randf()
			if random_float < 0.6:
				room_child.room = rooms[0]
				room_child.texture_normal = room_child.room.image
			elif random_float < 0.8:
				room_child.room = rooms[1]
				room_child.texture_normal = room_child.room.image
			else:
				room_child.room = rooms[2]
				room_child.texture_normal = room_child.room.image
	#room_button1.room = rooms[current_rooms[Global.turn].pick_random()]
	#room_button1.texture_normal = room_button1.room.image
	#room_button2.room = rooms[current_rooms[Global.turn].pick_random()]
	#room_button2.texture_normal = room_button2.room.image

func _on_dialogic_signal(argument: String):
	if argument == "choice_show":
		title.show()
		room_container.show()
		player_bar.show()
		mana_container.show()
	if argument == "choice_hide":
		title.hide()
		room_container.hide()
		player_bar.hide()
		mana_container.hide()
	if argument == "next_turn":
		Global.turn += 1
		get_random_rooms()
	if argument == "gameover":
		get_tree().change_scene_to_file("res://scenes/game_over.tscn")
	if argument == "heal":
		Global.player_health = 100
	if argument == "mana":
		Global.mana += 5
	if argument == "evil_chest":
		Global.evil_chest = true
		get_tree().change_scene_to_file("res://scenes/battle_scene.tscn")
	if argument == "victory":
		title.show()
		title.text = tr("victory_label")
	if argument.contains("res://"):
		$BackgroundImage.texture = load(argument)
		Global.current_background_image_path = argument
