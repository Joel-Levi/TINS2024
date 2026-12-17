extends Control

var game: PackedScene = preload("res://scenes/game.tscn")

@onready var button_box: VBoxContainer = %levelContainer

@export var levels: Array[LevelData] = []

func _ready() -> void:
	get_viewport().size_changed.connect(update_base_size)
	update_base_size()
	
	for l in levels:
		var button := Button.new()
		button.text = "LEVEL %d: %s" % [l.number, l.name]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(start_game.bind(l))
		button_box.add_child(button)

func update_base_size() -> void:
	var s := get_viewport().get_visible_rect().size
	set_base_size(Vector2i(960, 540) if s.x > s.y else Vector2i(540, 960))

func set_base_size(base_size: Vector2i) -> void:
	var window := get_window()
	if window.content_scale_size != base_size:
		window.content_scale_size = base_size

func start_game(level: LevelData) -> void:
	var g: Node = game.instantiate()
	g.level = level
	button_box.process_mode = Node.PROCESS_MODE_DISABLED
	g.return_to_title.connect(func() -> void: button_box.process_mode = Node.PROCESS_MODE_ALWAYS)
	add_child(g)



func _on_button_pressed() -> void:
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
