extends Node

signal won
signal return_to_title

@onready var gameContainer: GridContainer = %GameContainer
@onready var driver: Driver = %Driver
@onready var catering: MiniGame = %Catering
@onready var coal: MiniGame = %Coal
@onready var tickets: MiniGame = %Tickets

@onready var DriverIndicator: TextureButton = %DriverIndicator
@onready var CoalIndicator: TextureButton = %CoalIndicator
@onready var CateringIndicator: TextureButton = %CateringIndicator
@onready var TicketsIndicator: TextureButton = %TicketsIndicator

@onready var DriverContainer: GridContainer = %DriverContainer 
@onready var CoalContainer: GridContainer = %CoalContainer
@onready var CateringContainer: GridContainer = %CateringContainer
@onready var TicketsContainer: GridContainer = %TicketsContainer

const indicator_tex = preload("res://assets/indicator.png")
const indicator_disabled_tex = preload("res://assets/grey_indicator.png")

var games: Array[MiniGame] = []
var indicators: Array[TextureButton] = []
var containers: Array[GridContainer] = []
var gameIndex: int = 0:
	set(v):
		games[gameIndex].set_active(false)
		
		if v >= games.size():
			gameIndex = 0
		else:
			gameIndex = v
		
		var currentGame := games[gameIndex]
		currentGame.set_active(true)
		
		for i in indicators.size():
			indicators[i].texture_normal = indicator_tex if i == gameIndex else indicator_disabled_tex

var level: LevelData
@onready var progressIndicator = %BoxContainer/AnimatedSprite2D
@onready var progressBar = %BoxContainer/ProgressBar
func _ready() -> void:
	#get_viewport().size_changed.connect(on_screen_size_change)
#	
	games = [ driver, coal, catering, tickets ]
	indicators = [ DriverIndicator, CoalIndicator, CateringIndicator, TicketsIndicator ]
	containers = [ DriverContainer, CoalContainer, CateringContainer, TicketsContainer ]
	
	for game: MiniGame in games:
		game.setup(level)
		game.failed.connect(game_over_function)
		
	for i in indicators.size():
		indicators[i].pressed.connect(on_click_indicator.bind(i))
	
	driver.completed.connect(_on_driver_trip_done)
	driver.speed_changed.connect(on_speed_change)
	driver.set_active(true)
	gameIndex = 0
	
	InputManager.single_swipe.connect(_on_single_swipe)
	InputManager.process_mode = Node.PROCESS_MODE_ALWAYS
	#on_screen_size_change()
	
func on_click_indicator(indicator: int) -> void:
	print(indicator)
	gameIndex = indicator

	
#func on_screen_size_change() -> void:
	#var vp := get_viewport()
	#var size := vp.get_visible_rect().size
	#if size.x > size.y:
	#	switch_to_horizontal()
	#else:
	#	switch_to_vertical()

func switch_to_horizontal() -> void:
	for c in containers:
		c.columns = 2
		c.size_flags_horizontal = Control.SIZE_FILL
		
	DriverContainer.size_flags_vertical = Control.SIZE_SHRINK_END
	CoalContainer.size_flags_vertical = Control.SIZE_SHRINK_END
	CateringContainer.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	TicketsContainer.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	
	for i in [CateringIndicator, DriverIndicator]:
		i.size_flags_vertical = Control.SIZE_SHRINK_CENTER | Control.SIZE_EXPAND
		i.size_flags_horizontal = Control.SIZE_SHRINK_END | Control.SIZE_EXPAND
		
	for i in [CoalIndicator, TicketsIndicator]:
		i.size_flags_vertical = Control.SIZE_SHRINK_CENTER | Control.SIZE_EXPAND
		i.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN | Control.SIZE_EXPAND
	
	CoalContainer.move_child(coal.get_parent(), 0)
	CateringContainer.move_child(CateringIndicator, 0)
	
	gameContainer.add_theme_constant_override("h_separation", 12)
	gameContainer.add_theme_constant_override("v_separation", 12)
		
func switch_to_vertical() -> void:
	for c in containers:
		c.columns = 1
		c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		c.size_flags_vertical =  Control.SIZE_FILL
	
	for i in [CoalIndicator, DriverIndicator]:
		i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER | Control.SIZE_EXPAND
		i.size_flags_vertical = Control.SIZE_SHRINK_END | Control.SIZE_EXPAND
		
	for i in [CateringIndicator, TicketsIndicator]:
		i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER | Control.SIZE_EXPAND
		i.size_flags_vertical = Control.SIZE_SHRINK_BEGIN | Control.SIZE_EXPAND
		
	CateringContainer.move_child(catering.get_parent(), 0)
	CoalContainer.move_child(CoalIndicator, 0)
	
	gameContainer.add_theme_constant_override("h_separation", 0)
	gameContainer.add_theme_constant_override("v_separation", 12)

func on_speed_change(speed:float) -> void:
	for game: MiniGame in games:
		if game != driver:
			game.set_speed(speed)
			
	progressIndicator.speed_scale = speed / 100

func _on_single_swipe(event: InputEventSingleScreenSwipe) -> void:
	var swipe := event.relative

	if absf(swipe.x) > absf(swipe.y):
		if gameIndex != 0:
			trigger_action("right" if swipe.x > 0 else "left")
	elif swipe.y < 0:
		trigger_action("up")

func trigger_action(action: StringName) -> void:
	Input.action_press(action)
	await get_tree().process_frame
	Input.action_release(action)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("switch"):
		gameIndex+=1
		
	var progress := driver.get_progress()
	var width := get_viewport().get_visible_rect().size.x
	progressIndicator.position.x = remap(progress, 0.0, 100.0, 0.0, width)
	progressBar.value = progress

	if driver.current_speed > 0.0 && !driver.done:
		progressIndicator.play()
		progressIndicator.speed_scale = driver.current_speed / 50.0
	else:
		progressIndicator.pause()
	

func _on_driver_trip_done() -> void:
	if !tickets.done: 
		game_over_function('You did not validate all the tickets')
		return
	if !catering.done: 
		game_over_function('You did not do all the catering')
		return
		
	won.emit(level.number)
	game_over_function('YOU WIN')

func game_over_function(reasonText: String) ->void:
	get_tree().paused = true
	reason.text = reasonText
	game_over_rect.visible = true

@onready var reason = $GameOver/VBoxContainer/REASON
@onready var game_over_rect = $GameOver


func _on_button_pressed() -> void:
	get_tree().paused = false
	return_to_title.emit()
	queue_free()
