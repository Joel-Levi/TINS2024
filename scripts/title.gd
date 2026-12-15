extends Node2D

var game: PackedScene = preload("res://scenes/game.tscn")

@onready var controls: Control = $Control
@onready var button_box: VBoxContainer = $Control/VBoxContainer

@export var levels: Array[LevelData] = []

func _ready() -> void:
	for l in levels:
		var button := Button.new()
		button.text = "LEVEL %d: %s" % [l.number, l.name]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(start_game.bind(l))
		button_box.add_child(button)
		
	MessageBus.return_to_title.connect(func() -> void: controls.process_mode = Node.PROCESS_MODE_ALWAYS)

func start_game(level: LevelData) -> void:
	var g: Node = game.instantiate()
	g.level = level.duplicate(true)
	controls.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(g)
