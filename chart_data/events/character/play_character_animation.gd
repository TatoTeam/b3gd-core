@icon("uid://bsm27yjamvfmo")
class_name EventPlayCharacterAnimation extends Event

@export var character_ref: String:
	set(value):
		character_ref = value
		if parent != null:
			init()

@export var animation_name: String

var character: CharacterAnimator

func init():
	character = CharacterAnimator.characters[character_ref]

func play(speed: float = 1.0):
	character.play(animation_name)
