extends Control

signal camera_shake

@onready var gridcontainer = $GridContainer
@onready var mana_label = $Mana/ManaLabel
@onready var mana_bar = $ManaBar
@onready var player_bar = $PlayerContainer/PlayerBar
@onready var player_bar_label = $PlayerContainer/PlayerBar/PlayerHeart/PlayerBarLabel
@onready var player_attack_label = $PlayerContainer/PlayerImage/AttackParams/PlayerAttackLabel
@onready var player_defence_label = $PlayerContainer/PlayerImage/DefenceParams/PlayerDefenceLabel
@onready var enemy_bar = $EnemyContainer/EnemyBar
@onready var enemy_bar_label = $EnemyContainer/EnemyBar/EnemyHeart/EnemyBarLabel
@onready var enemy_attack_label = $EnemyContainer/EnemyImage/AttackParams/EnemyAttackLabel
@onready var enemy_defence_label = $EnemyContainer/EnemyImage/DefenceParams/EnemyDefenceLabel
@onready var attack_button = $AttackButton
@onready var attack_button_label = $AttackButton/AttackButtonLabel
@onready var enemy_button = $EnemyButton
@onready var enemy_button_label = $EnemyButton/EnemyAttackButtonLabel
@onready var player_info = $PlayerInfo
@onready var enemy_info = $EnemyInfo
@onready var enemy_image = $EnemyContainer/EnemyImage
@onready var click_sound = $ClickSound
@onready var hit_sound = $HitSound
@onready var shield_sound = $ShieldSound
@onready var potion_sound = $PotionSound
@onready var poison_sound = $PoisonSound
@onready var fail_sound = $FailSound
@onready var vampire_sound = $VampireSound

@onready var animation_player = $AnimationPlayer

@onready var ad_background = $AdBackground

@onready var damage_number = $EnemyContainer/EnemyImage/DamageNumber
@onready var player_damage_number = $PlayerContainer/PlayerImage/PlayerDamageNumber

@onready var ads_label: Label = $AdBackground/ColorRect/AdsLabel
@onready var decline_ads_label: Label = $AdBackground/ColorRect/HBoxContainer/DeclineButton/DeclineAdsLabel
@onready var success_ads_label: Label = $AdBackground/ColorRect/HBoxContainer/SuccessButton/SuccessAdsLabel

const LEVELS: Dictionary = {
	1: { "rows": 2, "cols": 3 },
	2: { "rows": 2, "cols": 4 },
	3: { "rows": 2, "cols": 5 },
	4: { "rows": 3, "cols": 4 },
	5: { "rows": 4, "cols": 4 },
}


@export var tile_resources: Array[TileResource]
@export var enemies: Array[Enemies]
@onready var current_enemies: Dictionary = {
	0: [0,1],
	1: [2,3],
	2: [4,5],
	3: [6,7],
	4: [8,9],
	5: [10,11],
	6: [12,13],
	7: [14,15],
	8: [16,17],
	10: [18,19],
	11: [20,21],
	12: [22,23],
	13: [24,25],
	14: [26,27],
	15: [28,29],
	16: [30,31],
	17: [32,33],
	18: [34,35],
	19: [36,37],
	21: [38,39],
	22: [40,41],
	23: [42,43],
	24: [44,45],
	25: [46,47],
	27: [48],
}


var deck = Array()
var card1
var card2

var startTimer = Timer.new()
var enemyTimer = Timer.new()
var matchTimer = Timer.new()
var flipTimer = Timer.new()

#var player_health: int = 100
var player_attack: int = 0
var player_defence: int = 0

var enemy_health: int = 100
var enemy_attack: int = 0
var enemy_defence: int = 0

var current_enemy_number: int
var current_enemy: Enemies

var poison_enemy: int = 0
var vampire_active: bool = false

var current_success_pairs: int = 0
var max_success_pairs: int = 0

var attack_effector: int = 1

var ad_panel_can_show: bool = true

var weapon_tile_number: int

func _ready() -> void:
	#GP.Ads.rewarded_reward.connect(reward_prize)
	Bridge.advertisement.connect("rewarded_state_changed", Callable(self, "_on_rewarded_state_changed"))
	randomize()
	current_enemy_number = current_enemies[Global.turn].pick_random()
	current_enemy = enemies[current_enemy_number]
	#enemy_bar.max_value = enemies[Global.enemy_number].health
	enemy_health = current_enemy.health
	enemy_bar.max_value = enemy_health
	if Global.evil_chest == true:
		enemy_image.texture = load("res://sprites/personas/evil_chest.png")
	else:
		enemy_image.texture = current_enemy.enemy_image
	Global.evil_chest = false
	mana_bar.max_value = Global.mana
	attack_button_label.text = tr("attack_button")
	enemy_button_label.text = tr("enemy_button")
	ads_label.text = tr("watch_ads")
	decline_ads_label.text = tr("decline_ads")
	success_ads_label.text = tr("success_ads")
	setupTimers()
	game_initialize()
	
	
	
func initialize_texts():
	mana_label.text = str(Global.mana)
	mana_bar.value = Global.mana
	player_bar.value = Global.player_health
	player_bar_label.text = str(Global.player_health)
	player_attack = 0
	attack_effector = 1
	player_attack_label.text = str(player_attack)
	player_defence = 0
	player_defence_label.text = str(player_defence)
	enemy_bar.value = enemy_health
	enemy_bar_label.text = str(enemy_health)
	var random_attack = [current_enemy.attack, current_enemy.attack + 5, current_enemy.attack + 10]
	#enemy_attack = random_attack[randi() % random_attack.size()]
	var rng = RandomNumberGenerator.new()
	enemy_attack = random_attack[rng.rand_weighted([5, 2, 1])]
	enemy_attack_label.text = str(enemy_attack)
	enemy_defence = current_enemy.defence
	enemy_defence_label.text = str(enemy_defence)
	
func game_initialize():
	deck.clear()
	get_level_selection(current_enemy.grid_hard)
	dealDeck()
	initialize_texts()
	enemy_button.hide()
	attack_button.show()
	
	
func setupTimers():
	startTimer.connect("timeout", Callable(self, "flipCardsOnStart"))
	startTimer.set_one_shot(true)
	add_child(startTimer)
	enemyTimer.connect("timeout", Callable(self, "enemyTurn"))
	enemyTimer.set_one_shot(true)
	add_child(enemyTimer)
	flipTimer.connect("timeout", Callable(self, "turnOverCards"))
	flipTimer.set_one_shot(true)
	add_child(flipTimer)
	matchTimer.connect("timeout", Callable(self, "matchCardsAndScore"))
	matchTimer.set_one_shot(true)
	add_child(matchTimer)

func get_level_selection(level_num: int) -> void:
	var l_data = LEVELS[level_num]
	var num_tiles = l_data.rows * l_data.cols
	var target_pairs: int = num_tiles / 2
	max_success_pairs = target_pairs
	
	
	for i in range(target_pairs):
		randomize()
		var random_tile: int
		if deck.size() == 0 and check_weapon():
			random_tile = weapon_tile_number
		else:
			random_tile = randi_range(0, Global.player_tile_resources.size()-1)
		deck.append(MyTile.new(Global.player_tile_resources[random_tile].tile_name, Global.player_tile_resources[random_tile].front_image, Global.player_tile_resources[random_tile].tile_type, Global.player_tile_resources[random_tile].effect, Global.player_tile_resources[random_tile].tile_label))
		deck.append(MyTile.new(Global.player_tile_resources[random_tile].tile_name, Global.player_tile_resources[random_tile].front_image, Global.player_tile_resources[random_tile].tile_type, Global.player_tile_resources[random_tile].effect, Global.player_tile_resources[random_tile].tile_label))
	
func check_weapon():
	for i in Global.player_tile_resources.size():
		if Global.player_tile_resources[i].tile_type == 0:
			weapon_tile_number = i
			return true
	return false
			
func dealDeck():
	randomize()
	deck.shuffle()
	var c = 0
	while c < deck.size():
		gridcontainer.add_child(deck[c])
		deck[c].pressed.connect(_on_tile_pressed.bind(deck[c]))
		c += 1
	startTimer.start(3)

		
func flipCardsOnStart():
	for child_tile in gridcontainer.get_children():
		child_tile.flip_back_on_start()
		child_tile.set_disabled(false)

func _on_tile_pressed(c):
	chooseCard(c)

func chooseCard(c):
	player_info.text = ""
	if card1 == null:
		click_sound.play()
		card1 = c
		card1.flip()
		card1.set_disabled(true)
	elif card2 == null:
		click_sound.play()
		card2 = c
		card2.flip()
		card2.set_disabled(true)
		checkCards()

func checkCards():
	if card1.tile_name == card2.tile_name:
		matchTimer.start(0.01)
	else:
		flipTimer.start(0.3)

func turnOverCards():
	fail_sound.play()
	card1.flip()
	card2.flip()
	card1.set_disabled(false)
	card2.set_disabled(false)
	card1 = null
	card2 = null
	Global.mana -= 1
	mana_bar.value = Global.mana
	if Global.mana <= 2 and ad_panel_can_show:
		ad_background.show()
		ad_panel_can_show = false
	animation_player.play("mana_circle")
	mana_label.text = str(Global.mana)
	if Global.mana <= 0:
		get_tree().change_scene_to_file("res://scenes/game_over.tscn")

func matchCardsAndScore():
	card1.set_modulate(Color(0.6,0.6,0.6,0.5))
	card2.set_modulate(Color(0.6,0.6,0.6,0.5))
	current_success_pairs += 1
	if current_success_pairs == max_success_pairs:
		end_turn()
		current_success_pairs = 0
		max_success_pairs = 0
	if card1.tile_type == 0:
		SwordSpecial(card1.effect)
	if card1.tile_type == 1:
		ShieldSpecial(card1.effect)
	if card1.tile_type == 2:
		HealthSpecial(card1.effect)
	if card1.tile_type == 3:
		ManaSpecial(card1.effect)
	if card1.tile_type == 4:
		PoisonSpecial(card1.effect)
	if card1.tile_type == 5:
		VampireSpecial(card1.effect)
	if card1.tile_type == 6:
		X2Special(card1.effect)
	card1 = null
	card2 = null


func SwordSpecial(sword_attack):
	hit_sound.play()
	player_attack += sword_attack * attack_effector
	player_attack_label.text = str(player_attack)
	call_deferred("sword_attack")
	#player_attack = 0
	#player_attack_label.text = str(player_attack)
	
func ShieldSpecial(shield_defence):
	player_defence += shield_defence
	shield_sound.play()
	animation_player.play("defence_animation")
	player_defence_label.text = str(player_defence)
	player_info.text = tr("defend_effect") % [shield_defence]
	
func HealthSpecial(health_effect):
	if Global.player_health > 0:
		potion_sound.play()
		Global.player_health += health_effect
		player_bar.value = Global.player_health
		if Global.player_health > 100:
			Global.player_health = 100
		player_bar_label.text = str(Global.player_health)
		player_info.text = tr("health_effect") % [str(health_effect)]
	
func ManaSpecial(mana_effect):
	Global.mana += mana_effect
	if Global.mana > mana_bar.max_value:
		mana_bar.max_value = Global.mana
	mana_bar.value = Global.mana
	animation_player.play("mana_circle")
	if vampire_active == false:
		potion_sound.play()
	mana_label.text = str(Global.mana)
	player_info.text = tr("mana_effect") % [str(mana_effect)]
	
func PoisonSpecial(poison_effect):
	poison_sound.play()
	poison_enemy = poison_effect
	player_attack = poison_enemy
	call_deferred("sword_attack")
	
func VampireSpecial(vampire_effect):
	vampire_sound.play()
	vampire_active = true
	player_attack += vampire_effect
	call_deferred("sword_attack")
	HealthSpecial(vampire_effect)
	vampire_active = false
	#player_attack = 0
	
	
func X2Special(effect):
	attack_effector *= 2
	#player_attack *= effect
	player_info.text = "Атака удвоена"
	
func sword_attack():
	if poison_enemy > 0:
		player_info.text = tr("poison_effect") % [str(player_attack)]
	else:
		player_info.text = tr("attack_effect") % [str(player_attack)]
	if enemy_defence >= player_attack:
		player_attack = 0
	else:
		player_attack -= enemy_defence
		damage_number.text = str(player_attack)
		animation_player.play("enemy_hurt")
		emit_signal("camera_shake")
	enemy_health -= player_attack
	enemy_bar.value = enemy_health
	enemy_bar_label.text = str(enemy_health)
	player_attack = 0
	player_attack_label.text = str(player_attack)
	if enemy_health <= 0:
		call_deferred("round_end")


func _on_attack_button_pressed() -> void:
	end_turn()
	
func end_turn():
	click_sound.play()
	attack_button.hide()
	enemy_button.show()
	enemyTimer.start(2)

func enemyTurn():
	if poison_enemy > 0:
		PoisonSpecial(poison_enemy)
	#enemy_info.text = "Атака на " + str(enemy_attack)
	enemy_info.text = tr("attack_effect") % [str(enemy_attack)]
	if player_defence >= enemy_attack:
		enemy_attack = 0
	else:
		enemy_attack -= player_defence
		player_damage_number.text = str(enemy_attack)
		animation_player.play("player_hurt")
		emit_signal("camera_shake")
	hit_sound.play()
	Global.player_health -= enemy_attack
	player_bar.value = Global.player_health
	player_bar_label.text = str(Global.player_health)
	if Global.player_health <= 0:
		get_tree().change_scene_to_file("res://scenes/game_over.tscn")
	else:
		for child_tile in gridcontainer.get_children():
			#child_tile.set_modulate(Color(1,1,1,1))
			#child_tile.flip_back_on_start()
			#child_tile.set_disabled(false)
			child_tile.queue_free()
		call_deferred("game_initialize")

func _on_decline_button_pressed() -> void:
	ad_background.hide()


func _on_success_button_pressed() -> void:
	#GP.Ads.show_rewarded_video(true)
	Bridge.advertisement.show_rewarded()
	ad_background.hide()
	
func reward_prize():
	var mana_prize: int = 5
	Global.mana += mana_prize
	if Global.mana > mana_bar.max_value:
		mana_bar.max_value = Global.mana
	mana_bar.value = Global.mana
	animation_player.play("mana_circle")
	mana_label.text = str(Global.mana)
	player_info.text = tr("mana_effect") % [str(mana_prize)]
	
func _on_rewarded_state_changed(state):
	if state == "rewarded":
		var mana_prize: int = 5
		Global.mana += mana_prize
		if Global.mana > mana_bar.max_value:
			mana_bar.max_value = Global.mana
		mana_bar.value = Global.mana
		animation_player.play("mana_circle")
		mana_label.text = str(Global.mana)
		player_info.text = tr("mana_effect") % [str(mana_prize)]
	
func round_end():
	Global.current_tile_resource = current_enemy.new_tile
	Global.turn += 1
	print(Global.turn)
	await get_tree().create_timer(0.3).timeout
	if Global.turn >= 28:
		Dialogic.start("eleven")
		get_tree().change_scene_to_file("res://scenes/choice_scene.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/win_battle.tscn")
