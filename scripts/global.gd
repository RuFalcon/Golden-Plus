extends Node


var mana: int = 5
var enemy_number: int = 0
var player_health: int = 100
var current_scene_link: String
var current_background_image_path: String = "res://sprites/backgrounds/background.jpg"
var turn: int = 0
var current_tile_resource: TileResource = preload("res://tiles/sword.tres")
var evil_chest: bool = false

var bus_idx = AudioServer.get_bus_index("Master")

var tutor: bool = true

#var canvas


func _ready() -> void:
	#Bridge.storage.delete(["mana", "enemy_number", "player_health", "pikabu_turn",  "player_tile_resources"])
	TranslationServer.set_locale(Bridge.platform.language)
	Bridge.advertisement.connect("interstitial_state_changed", Callable(self, "_on_interstitial_state_changed"))
	Bridge.advertisement.connect("rewarded_state_changed", Callable(self, "_on_rewarded_state_changed"))
	Bridge.platform.send_message("game_ready")
	#canvas = JavaScriptBridge.get_interface("document").getElementById("canvas")
	#if GP.is_inited:
		#go_to_main_scene()
		#return
	#GP.inited.connect(go_to_main_scene)
			
	
func _on_interstitial_state_changed(state):
	if state == "opened":
		AudioServer.set_bus_mute(0, true)
	else:
		AudioServer.set_bus_mute(0, false)
		Global.canvas.focus()
		
func _on_rewarded_state_changed(state):
	if state == "opened":
		AudioServer.set_bus_mute(0, true)
	elif state == "closed" or state	== "failed":
		AudioServer.set_bus_mute(0, false)
		Global.canvas.focus()

#func _on_gp_ads_start() -> void:
	#get_tree().set_pause(true)
	#AudioServer.set_bus_mute(0, true)

func _on_gp_ads_close(_success:bool) -> void:
	get_tree().set_pause(false)
	AudioServer.set_bus_mute(0, false)
	Global.canvas.focus()
	
func _notification(what: int) -> void:
  # Метод `_notification` вызывается автоматически при различных событиях (уведомлениях),
	match what:
	# Проверяем, что произошло событие потери фокуса окна (вкладка стала неактивной).
		NOTIFICATION_WM_WINDOW_FOCUS_OUT:
	  # Ставим игру на паузу.
			get_tree().set_pause(true)
	  # Отключаем звук на главном аудиобусе (индекс 0 — это обычно мастер-канал).
			AudioServer.set_bus_mute(0, true)
	# Проверяем, что произошло событие возврата фокуса окна (вкладка снова активна).
		NOTIFICATION_WM_WINDOW_FOCUS_IN:
	  # Снимаем игру с паузы.
			get_tree().set_pause(false)
	  # Включаем звук на главном аудиобусе.
			AudioServer.set_bus_mute(0, false)
	
#func go_to_main_scene(_is_success_init:bool=false):
	#print("Gamepush инициализирован")
	#get_cloud_variables()
	#TranslationServer.set_locale(GP.Language.current())
	#GP.Ads.fullscreen_start.connect(_on_gp_ads_start)
	#GP.Ads.fullscreen_close.connect(_on_gp_ads_close)
	#GP.Ads.rewarded_start.connect(_on_gp_ads_start)
	#GP.Ads.rewarded_close.connect(_on_gp_ads_close)
	#if GP.Ads.is_sticky_available():
		#GP.Ads.show_sticky()


var player_tile_resources: Array[TileResource] = [
	preload("res://tiles/sword.tres"),
	preload("res://tiles/sword.tres"),
	preload("res://tiles/sword.tres"),
	preload("res://tiles/shield.tres"),
	preload("res://tiles/shield.tres"),
	preload("res://tiles/shield.tres"),
]

#func get_cloud_variables():
	#if GP.Player.get_value("mana") != null:
		#Global.mana = GP.Player.get_value("mana")
	#if GP.Player.get_value("enemy_number") != null:
		#Global.enemy_number = GP.Player.get_value("enemy_number")
	#if GP.Player.get_value("player_health") != null:
		#Global.player_health = GP.Player.get_value("player_health")
	#if GP.Player.get_value("pikabu_turn") != null:
		#Global.turn = GP.Player.get_value("pikabu_turn")
	#if GP.Player.get_value("player_tile_resources") != null:
		#var tile_data = JSON.parse_string(GP.Player.get_value("player_tile_resources"))
		#print(tile_data)
		#Global.player_tile_resources.clear()
		#for my_tile in tile_data:
			#Global.player_tile_resources.append(load(my_tile))
