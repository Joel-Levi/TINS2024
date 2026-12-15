extends Node

var grace: float = 5
var current_grace: float = 0
var burn_duration: float = 1
var burn_multiplier: float = 1
var speed: float = 0
var active: bool = false
var shovelPos: int = 0

var total: float = 25
var current_burn_time: float = 0

@onready var warning: Sprite2D = $Warning
@onready var character: AnimatedSprite2D = $AnimatedSprite2D
@onready var bg_cloud: Node2D = $Control/Clouds
@onready var fire: AnimatedSprite2D = $Fire
@onready var bg_bush: Node2D = $Control/Bushes

var currently_warning: bool = false

func _ready() -> void:
	MessageBus.activate_game.connect(toggle_game)
	MessageBus.speed_changed.connect(_on_driver_speed_changed)

func _process(delta: float) -> void:
	
	if total < 20 && !currently_warning:
		currently_warning = true
		warning.start_blinking()
	
	if total > 20 && currently_warning:
		currently_warning = false
		warning.stop_blinking()

	if (bg_cloud.position.x + speed*0.9*delta  > 127+64):
		bg_cloud.position.x = 64
	else:
		bg_cloud.position.x += speed*0.9*delta
		
	if (bg_bush.position.x + speed*1.5*delta  > 127+64):
		bg_bush.position.x = 64
	else:
		bg_bush.position.x += speed*1.5*delta
	
	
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

func toggle_game(n: MessageBus.GAMES) -> void:
	active = n == MessageBus.GAMES.COAL
	if active: 
		MessageBus.move_frame.emit(self.position)

func _on_driver_speed_changed(newValue: float) -> void:
	speed = newValue
	burn_multiplier = (1 + newValue / 20)
