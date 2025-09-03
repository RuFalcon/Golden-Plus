extends Resource

class_name TileResource

enum Type {WEAPON, DEFENCE, HEAL, MANA, POISON, VAMPIRE, X2}

@export var tile_type: Type
@export var front_image: Texture
@export var tile_name: String
@export var tile_label: String
@export var effect: int
@export var mana_drain: int
