class_name Driver 
extends MiniGame

signal speed_changed(speed: float)

@onready var train = $Train

var current_speed: float = 0
var target_speeds: Array[Vector2i]
var next_step := 0

var current_time = 0
var current_target_speed: float = 0

var distance := 0.0
var expected_distance := 0.0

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

var drag_offset: float = 0

func _ready() -> void:
	InputManager.single_drag.connect(_on_single_drag)
	InputManager.single_touch.connect(_on_single_touch)

func _on_single_drag(event: InputEventSingleScreenDrag) -> void:
	if active:
		drag_offset += event.relative.x

func _on_single_touch(_event: InputEventSingleScreenTouch) -> void:
	drag_offset = 0.0  # reset on press and release

func setup(level: LevelData) -> void:
	target_speeds = level.target_speeds
	current_target_speed = target_speeds[0].y
	next_step = 1
	target_label.text = "%d" % roundi(current_target_speed)

	# Each target speed holds until the next entry's timestamp; the last entry only marks the end.
	expected_distance = 0.0
	for i in target_speeds.size() - 1:
		var duration := target_speeds[i + 1].x - target_speeds[i].x
		expected_distance += target_speeds[i].y * duration

func _process(delta: float) -> void:
	if done:
		return
	
	debug_label.text = str(roundi(current_speed))
	
	shaft.rotation = remap(current_speed, 0, 100, -.75, .75)
	
	current_time += delta
	# Before the `active` check, so the train keeps moving while another minigame is focused.
	distance += current_speed * delta

	# The trip ends on arrival, not on the clock.
	if distance >= expected_distance:
		complete()
		return

	# The last entry only marks the scheduled end, so never switch to its speed:
	# a late train keeps the last real target until it arrives.
	if next_step < target_speeds.size() - 1 && target_speeds[next_step].x < current_time:
		current_target_speed = target_speeds[next_step].y
		next_step += 1
		target_label.text = "%d" % roundi(current_target_speed)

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
		failed.emit('You failed to match the target speed')
	
	if !active: 
		return
		
	var drag_axis := clampf(drag_offset / 40.0, -1, 1)
	speed_mod = clampf(Input.get_axis("left", "right") + drag_axis, -1, 1)
	current_speed = clampf(current_speed + (handle_speed * delta) * speed_mod, 0, 100)
	speed_changed.emit(current_speed)
	mountains.set_speed(current_speed)
		
	if current_speed == 0:
		train.stop()
	if current_speed != 0 && !train.playing:
		train.play()
		
	train.pitch_scale = remap(current_speed,0.0,100.0,1.0,2.0)
	
func get_progress() -> float:
	if done:
		return 100.0
	if expected_distance <= 0.0:
		return 0.0
	return clampf(distance / expected_distance * 100.0, 0.0, 100.0)
