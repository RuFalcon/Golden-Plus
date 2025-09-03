extends TextureButton
class_name MyTile

var tile_name: String
var face
var back
var tile_type: int
var effect: int
var tile_label: String

var preload_card_back = preload("res://sprites/tile.png")

var is_back: bool

func _init(n, t, tt, e, tl) -> void:
	tile_name = n
	face = t
	tile_type = tt
	effect = e
	tile_label = tl
	back = preload_card_back
	set_texture_normal(face)
	set_disabled(true)
	#is_back = true
	

func flip() -> void:
	if is_back:
		set_texture_normal(face)
		is_back = false
	else:
		set_texture_normal(back)
		is_back = true
		
func flip_back_on_start():
	set_texture_normal(back)
	is_back = true
