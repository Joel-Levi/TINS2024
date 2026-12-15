extends Node

signal won
signal return_to_title

@onready var gameContainer: GridContainer = $CenterContainer/GridContainer
@onready var driver: Driver = %Driver
@onready var catering: MiniGame = %Catering
@onready var coal: MiniGame = %Coal
@onready var tickets: MiniGame = %Tickets

var games: Array[MiniGame] = []
var gameIndex: int = 0
var level: LevelData

func _ready() -> void:
	get_viewport().size_changed.connect(on_screen_size_change)
	
	games = [ driver, coal, catering, tickets ]
	
	for game: MiniGame in games:
		game.setup(level)
		game.failed.connect(game_over_function)
	
	driver.completed.connect(_on_driver_trip_done)
	driver.speed_changed.connect(on_speed_change)
	driver.set_active(true)
	
	
func on_screen_size_change() -> void:
	var vp := get_viewport()
	var size := vp.get_visible_rect().size
	if size.x > size.y:
		gameContainer.columns = 4
	else:
		gameContainer.columns = 1
	

func on_speed_change(speed:float) -> void:
	for game: MiniGame in games:
		if game != driver:
			game.set_speed(speed)

func _process(_delta: float) -> void:
	frame.position = games[gameIndex].global_position
	if Input.is_action_just_pressed("switch"):
		games[gameIndex].set_active(false)
		
		gameIndex+=1
		if gameIndex >= games.size():
			gameIndex = 0
			
		var currentGame := games[gameIndex]
		currentGame.set_active(true)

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

@onready var frame = $Frame

func _on_button_pressed() -> void:
	get_tree().paused = false
	return_to_title.emit()
	queue_free()
