extends Node

signal won

var games = [ MessageBus.GAMES.DRIVER, MessageBus.GAMES.COAL, MessageBus.GAMES.CATERING, MessageBus.GAMES.TICKETS ]
var gameIndex = 0
var level

var cateringDone = false
var ticketsDone = false

func set_level(l):
	level = l
func get_level():
	return level

func _ready():
	MessageBus.game_over.connect(game_over_function)
	MessageBus.move_frame.connect(move_frame_to_pos)
	
	MessageBus.catering_done.connect(func(): cateringDone = true)
	MessageBus.tickets_done.connect(func(): ticketsDone = true)
	MessageBus.trip_done.connect(_on_driver_trip_done)

func _process(delta):
	if Input.is_action_just_pressed("switch"):
		gameIndex+=1
		
		if gameIndex >= games.size():
			gameIndex = 0
		MessageBus.activate_game.emit(games[gameIndex])

func _on_driver_trip_done():
	if !ticketsDone: 
		game_over_function('You did not validate all the tickets')
		return
	if !cateringDone: 
		game_over_function('You did not do all the catering')
		return
		
	MessageBus.won.emit(level.number)
	game_over_function('YOU WIN')

func game_over_function(reasonText):
	get_tree().paused = true
	reason.text = reasonText
	game_over_rect.visible = true

@onready var reason = $ColorRect2/REASON
@onready var game_over_rect = $ColorRect2

@onready var frame = $Frame

func move_frame_to_pos(pos):
	frame.position = pos


func _on_button_pressed():
	get_tree().paused = false
	MessageBus.return_to_title.emit()
	queue_free()
