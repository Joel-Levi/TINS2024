class_name Ticket
extends Node2D

@onready var label = $Node2D/Label
@onready var wrapper = $Node2D
func set_label_text(text):
	label.text = text
	
func shake(duration := 0.3, strength := 3.0):
	var tw := create_tween()
	for i in 6:
			tw.tween_property(wrapper, "position", Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), duration / 6)
	tw.tween_property(wrapper, "position", Vector2.ZERO, duration / 6)
