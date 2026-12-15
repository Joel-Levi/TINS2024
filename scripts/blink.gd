extends Sprite2D
class_name Blinker

@export var on_time: float = 0.5    # seconds the light stays on
@export var off_time: float = 0.5   # seconds the light stays off
@export var active: bool = false

var _timer: float = 0.0
var _is_on: bool = true

func _ready() -> void:
	_is_on = false
	hide()

func start_blinking() -> void:
	active = true
	_timer = 0.0
	_is_on = true

func stop_blinking() -> void:
	active = false
	hide()
	
func _process(delta: float) -> void:
	if !active:
		return
	
	_timer += delta
	var limit := on_time if _is_on else off_time
	if _timer >= limit:
		_timer = 0.0
		_is_on = not _is_on
		
		if _is_on:
			hide()
		else:
			show()
