extends Node

enum GAMES {CATERING, DRIVER, COAL, TICKETS}

signal activate_game
signal move_frame
signal game_over
signal catering_done
signal tickets_done
signal speed_changed(speed: int)
signal trip_done
