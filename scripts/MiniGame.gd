class_name MiniGame extends Node2D

signal failed(reason: String)
signal completed

var done := false
var active := false: set = set_active
func setup(level: LevelData) -> void: pass
func set_active(value: bool) -> void: active = value
func set_speed(speed: float) -> void: pass
func complete() -> void:
	done = true
	completed.emit()
