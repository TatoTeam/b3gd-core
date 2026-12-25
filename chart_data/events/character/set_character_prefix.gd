@icon("uid://bhl0kyaxen4gj")
class_name EventSetCharacterPrefix extends Event

@export var character_ref: String:
	set(value):
		character_ref = value
		if parent != null:
			init()

@export var character_prefix: String
@export var set_character_dancer: bool = true
@export var set_character_singer: bool = true

var character: CharacterAnimator
var character_dancers: Array[CharacterDancer]
var character_singers: Array[CharacterSinger]

func init():
	character = CharacterAnimator.characters[character_ref]
	for child in character.get_children():
		if child is CharacterDancer and set_character_dancer:
			character_dancers.append(child)
		if child is CharacterSinger and set_character_singer:
			character_singers.append(child)

func play(speed: float = 1.0):
	if speed <= 0:
		return
	for character_dancer in character_dancers:
		character_dancer.dance_prefix = character_prefix
	for character_singer in character_singers:
		character_singer.miss_prefix
