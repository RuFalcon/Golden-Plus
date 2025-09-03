extends Resource
class_name Room

enum Type {MONSTER, TREASURE, CAMP, QUESTION, BOSS}

@export var type: Type
@export var image: Texture
@export var next_rooms: Array[Room]
