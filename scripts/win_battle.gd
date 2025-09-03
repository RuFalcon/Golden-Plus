extends Control

@onready var grid_container = $BackgroundRect/GridContainer
@onready var new_weapon_image = $BackgroundRect/HBoxContainer/NewWeaponImage
@onready var new_weapon_name = $BackgroundRect/HBoxContainer/VBoxContainer/NewWeaponName
@onready var new_weapon_label = $BackgroundRect/HBoxContainer/NewWeaponLabel
@onready var choose_card_sound = $ChooseCardSound
@onready var title = $Title
@onready var label_prize = $BackgroundRect/LabelPrize
@onready var label_new_card = $BackgroundRect/LabelNewCard
@onready var label_click_card = $BackgroundRect/LabelClickCard
@onready var label_skip = $BackgroundRect/LabelSkip
@onready var label_button_skip = $NextButton/LabelButtonSkip

var heal_power: int

func _ready() -> void:
	title.text = tr("victory_label")
	label_prize.text = tr("turn_prize")
	label_new_card.text = tr("new_card")
	label_click_card.text = tr("click_card")
	label_skip.text = tr("skip_label")
	label_button_skip.text = tr("skip_button")
	Global.mana += 2
	if Global.turn >= 13:
		heal_power = 30
	else:
		heal_power = 15
	if Global.player_health < 100:
		Global.player_health += heal_power
		if Global.player_health > 100:
			Global.player_health = 100
	new_weapon_image.texture = Global.current_tile_resource.front_image
	new_weapon_name.text = Global.current_tile_resource.tile_name
	if Global.current_tile_resource.tile_type == 0:
		new_weapon_label.text = tr("attack_effect") % [str(Global.current_tile_resource.effect)]
	if Global.current_tile_resource.tile_type == 1:
		new_weapon_label.text = tr("defend_effect") % [str(Global.current_tile_resource.effect)]
	if Global.current_tile_resource.tile_type == 2:
		new_weapon_label.text = tr("health_effect") % [str(Global.current_tile_resource.effect)]
	if Global.current_tile_resource.tile_type == 3:
		new_weapon_label.text = tr("mana_effect") % [str(Global.current_tile_resource.effect)]
	if Global.current_tile_resource.tile_type == 4:
		new_weapon_label.text = tr("poison_effect") % [str(Global.current_tile_resource.effect)]
	if Global.current_tile_resource.tile_type == 5:
		new_weapon_label.text = tr("vampire_effect") % [str(Global.current_tile_resource.effect)]
	#new_weapon_label.text = Global.current_tile_resource.tile_label
	for i in Global.player_tile_resources.size():
		grid_container.get_child(i).texture_normal = Global.player_tile_resources[i].front_image
		if Global.player_tile_resources[i].tile_type == 0:
			grid_container.get_child(i).get_child(0).text = tr("attack_effect") % [str(Global.player_tile_resources[i].effect)]
		if Global.player_tile_resources[i].tile_type == 1:
			grid_container.get_child(i).get_child(0).text = tr("defend_effect") % [str(Global.player_tile_resources[i].effect)]
		if Global.player_tile_resources[i].tile_type == 2:
			grid_container.get_child(i).get_child(0).text = tr("health_effect") % [str(Global.player_tile_resources[i].effect)]
		if Global.player_tile_resources[i].tile_type == 3:
			grid_container.get_child(i).get_child(0).text = tr("mana_effect") % [str(Global.player_tile_resources[i].effect)]
		if Global.player_tile_resources[i].tile_type == 4:
			grid_container.get_child(i).get_child(0).text = tr("poison_effect") % [str(Global.player_tile_resources[i].effect)]
		if Global.player_tile_resources[i].tile_type == 5:
			grid_container.get_child(i).get_child(0).text = tr("vampire_effect") % [str(Global.player_tile_resources[i].effect)]
		#grid_container.get_child(i).get_child(0).text = Global.player_tile_resources[i].tile_label
		grid_container.get_child(i).pressed.connect(_on_tile_pressed.bind(i))
		#grid_container.add_child(MyTile.new(Global.player_tile_resources[i].tile_name, Global.player_tile_resources[i].front_image))
		
func _on_tile_pressed(i):
	#GP.Ads.show_fullscreen()
	choose_card_sound.play()
	grid_container.get_child(i).texture_normal = Global.current_tile_resource.front_image
	grid_container.get_child(i).get_child(0).text = Global.current_tile_resource.tile_label
	Global.player_tile_resources.remove_at(i)
	Global.player_tile_resources.push_back(Global.current_tile_resource)
	await get_tree().create_timer(0.4).timeout
	next_round()

func _on_next_button_pressed() -> void:
	next_round()
	
func next_round():
	Bridge.advertisement.show_interstitial()
	#GP.Ads.show_fullscreen()
	Bridge.storage.set(["mana", "enemy_number", "player_health", "pikabu_turn", "player_tile_resources"], [Global.mana, Global.enemy_number, Global.player_health, Global.turn, JSON.stringify(get_tile_resources_path())])
	#set_cloud_variables()
	await get_tree().create_timer(0.1).timeout
	#Dialogic.start("map")
	get_tree().change_scene_to_file("res://scenes/choice_scene.tscn")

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
