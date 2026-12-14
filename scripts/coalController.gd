extends Node

var grace = 5
var current_grace = 0
var burn_duration = 1
var burn_multiplier = 1
var speed = 0
var active = false
var shovelPos = 0

var total = 25
var current_burn_time = 0

@onready var warning = $Warning
@onready var character = $AnimatedSprite2D
@onready var bg_cloud = $Control/Clouds
@onready var fire = $Fire
@onready var bg_bush = $Control/Bushes

var currently_warning = false

func _ready() -> void:
	MessageBus.activate_game.connect(toggle_game)
	MessageBus.speed_changed.connect(_on_driver_speed_changed)

func _process(delta):
	
	if total < 20 && !currently_warning:
		currently_warning = true
		warning.start_blinking()
	
	if total > 20 && currently_warning:
		currently_warning = false
		warning.stop_blinking()
	
	#
	#if total > 0:
	#	warning.text = 'LOW COAL'
	#else:
	#	warning.text = 'NO COAL'
	#
	if (bg_cloud.position.x + speed*0.015  > 127+64):
		bg_cloud.position.x = 64
	else:
		bg_cloud.position.x += speed*0.015
		
	if (bg_bush.position.x + speed*0.025  > 127+64):
		bg_bush.position.x = 64
	else:
		bg_bush.position.x += speed*0.025
	
	
	if total <= 0:
		current_grace += delta
		if current_grace > grace:
			MessageBus.game_over.emit('You ran out of coal')
	else:
		current_grace = 0
	
	current_burn_time += delta * burn_multiplier
	
	if current_burn_time > burn_duration && total > 0:
		current_burn_time = 0
		total -= 1
	
	if Input.is_action_just_pressed('right') && active && !character.is_playing():
		shovelPos = 1
		character.play('right')
		
	if Input.is_action_just_pressed("left") && shovelPos == 1 && active && !character.is_playing():
		shovelPos = 0
		character.play('left')
		total += 10

	if fire.animation != 'empty' && total <= 10:
		fire.play('empty')
	if fire.animation != 'small' && total > 10 && total <= 40:
		fire.play('small')
	if fire.animation != 'big' && total > 40:
		fire.play('big')

func toggle_game(n):
	active = n == MessageBus.GAMES.COAL
	if active: 
		MessageBus.move_frame.emit(self.position)

func _on_driver_speed_changed(newValue):
	speed = newValue
	burn_multiplier = (1 + newValue / 20)
