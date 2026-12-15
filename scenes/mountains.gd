extends Node2D

var mountain = preload("res://scripts/mountain.gd")
var m1 = preload("res://assets/driver/m1.png")
var m2 = preload("res://assets/driver/m2.png")
var m3 = preload("res://assets/driver/m3.png")
var m4 = preload("res://assets/driver/m4.png")
var m5 = preload("res://assets/driver/m5.png")

var sprites = [m1,m2,m3,m4,m5]
var max_mountains = 1
var mountains: Array[Sprite2D] = []
var speed = 0

var timer := Timer.new()

func _ready():
	timer.wait_time = 1.0
	timer.timeout.connect(_on_tick)
	add_child(timer)
	timer.start()
	
	MessageBus.speed_changed.connect(func(s: float)-> void: speed = s)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if mountains.size() < max_mountains:
		spawnMountain()
		
	for i in range(mountains.size() - 1, -1, -1):
		var m = mountains[i]
		m.position.x += (speed / 3.0 * delta)  * m.distance* m.direction
		if m.position.x > 100 or m.position.x < -100:
			m.queue_free()
			mountains.remove_at(i)

func spawnMountain():
	var sprite := Sprite2D.new()
	sprite.set_script(mountain)
	sprite.direction = [1, -1].pick_random()
	sprite.distance = randf_range(1, 2)   
	sprite.flip_h = randf() < 0.5 
	sprite.texture = sprites.pick_random()
	sprite.scale = Vector2(2,2)
	sprite.offset = Vector2(0,roundi(-sprite.texture.get_height()/2.0));
	sprite.position = Vector2(sprite.texture.get_width()/4.0 * -1,5)
	add_child(sprite)
	mountains.append(sprite)

func _on_tick():
	if speed < 1:
		return
	max_mountains += 1
	if max_mountains >= 5:
		timer.stop()
