extends Node

signal trip_done

@onready var train = $Train

var active = true
var current_speed: int = 0
var target_speeds
var done = false

var current_time = 0
var current_target_speed = 0

var invalid_timer = 0
var invalid_timer_limit = 8
var safe_range = 5

var speed_mod = 1
var handle_speed = 30

@onready var shaft = $Shaft
@onready var debug_label = $DebugLabel
@onready var target_label = $TargetSpeed
@onready var warning = $warning

var currently_warning = false

func _ready():
	MessageBus.activate_game.connect(toggle_game)
	
	var game = get_parent()
	target_speeds = game.get_level().target_speeds
	
	current_target_speed = target_speeds[0][1]
	target_speeds.pop_front()
	target_label.text = str(current_target_speed)

func _process(delta):
	if done:
		return
	
	debug_label.text = str(current_speed)
	
	shaft.rotation = remap(current_speed, 0, 100, -.75, .75)
	
	current_time += delta
	
	if target_speeds[0][0] < current_time:
		current_target_speed = target_speeds[0][1]
		target_speeds.pop_front()
		target_label.text = str(current_target_speed)
		if target_speeds.size() == 0:
			MessageBus.trip_done.emit()
			done = true
	
	var current_diff =  (current_speed - current_target_speed)
	
	if current_diff > safe_range || current_diff < safe_range*-1:
		invalid_timer += delta
		
		if !currently_warning:
			currently_warning = true
			target_label.add_theme_color_override("font_color", Color(.7,0.0,0.1,1.0))
			warning.start_blinking()
	else:
		invalid_timer = 0
		
		if currently_warning:
			currently_warning = false
			target_label.add_theme_color_override("font_color", Color(.6,.8,.2,255))
			warning.stop_blinking()
	
	if invalid_timer > invalid_timer_limit:
		pass
		#MessageBus.game_over.emit('You failed to match the target speed')
	
	if !active: 
		return
		
	if Input.is_action_pressed('right') && current_speed < 100:
		speed_mod = 1
		
	if Input.is_action_pressed("left") && current_speed > 1:
		speed_mod = -1
	
	if Input.is_action_pressed("left") && Input.is_action_pressed("right"):
		speed_mod = 0
	if !Input.is_action_pressed("left") && !Input.is_action_pressed("right"):
		speed_mod = 0
	
	if current_speed >= 0 && current_speed <= 100:
		current_speed = clamp(0, current_speed + round((handle_speed * delta) * speed_mod), 100)
		MessageBus.speed_changed.emit(current_speed)
		
	if current_speed == 0:
		train.stop()
	if current_speed != 0 && !train.playing:
		train.play()
		
	train.pitch_scale = remap(float(current_speed),0.0,100.0,1.0,2.0)

func toggle_game(n):
	active = n == MessageBus.GAMES.DRIVER
	if active:
		MessageBus.move_frame.emit(self.position)
