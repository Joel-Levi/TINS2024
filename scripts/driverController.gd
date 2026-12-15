class_name Driver 
extends MiniGame

signal speed_changed(speed: float)

@onready var train = $Train

var current_speed: float = 0
var target_speeds

var current_time = 0
var current_target_speed: float = 0

var invalid_timer = 0
var invalid_timer_limit = 8
var safe_range = 5

var speed_mod = 1
var handle_speed = 30

@onready var shaft = $Shaft
@onready var debug_label = $DebugLabel
@onready var target_label = $TargetSpeed
@onready var warning = $warning
@onready var mountains: Mountains = $Control/mountains
var currently_warning := false

func setup(level: LevelData) -> void:
	target_speeds = level.target_speeds
	current_target_speed = target_speeds[0][1]
	target_speeds.pop_front()
	target_label.text = "%d" % roundi(current_target_speed)

func _process(delta: float) -> void:
	if done:
		return
	
	debug_label.text = str(roundi(current_speed))
	
	shaft.rotation = remap(current_speed, 0, 100, -.75, .75)
	
	current_time += delta
	
	if target_speeds[0][0] < current_time:
		current_target_speed = target_speeds[0][1]
		target_speeds.pop_front()
		target_label.text = "%d" % roundi(current_target_speed)
		if target_speeds.size() == 0:
			MessageBus.trip_done.emit()
			done = true
	
	var current_diff :=  (roundi(current_speed) - current_target_speed)
	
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
			target_label.add_theme_color_override("font_color", Color(.6,.8,.2,1.0))
			warning.stop_blinking()
	
	if invalid_timer > invalid_timer_limit:
		MessageBus.game_over.emit('You failed to match the target speed')
	
	if !active: 
		return
		
	speed_mod = Input.get_axis("left", "right")
	current_speed = clampf(current_speed + (handle_speed * delta) * speed_mod, 0, 100)
	speed_changed.emit(current_speed)
	mountains.set_speed(current_speed)
		
	if current_speed == 0:
		train.stop()
	if current_speed != 0 && !train.playing:
		train.play()
		
	train.pitch_scale = remap(current_speed,0.0,100.0,1.0,2.0)
