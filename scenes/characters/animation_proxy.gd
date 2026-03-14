extends Node

@export var mage: MageCharacter

func queue_jump() -> void:
	mage.queue_jump()

func queue_fireball() -> void:
	mage.queue_fireball()

func queue_dash() -> void:
	mage.queue_dash()
