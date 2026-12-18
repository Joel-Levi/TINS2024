extends MiniGame

var ticketScene: PackedScene = preload("res://scenes/ticket.tscn")

@onready var bon := $Bon
@onready var non := $Non
@onready var zut := $Zut

@onready var date := $date

var lives := 3

var tickets: Array[bool]

var currentTicketIndex := 0
var currentTicket: Ticket
var changeTicket := true

var rng: RandomNumberGenerator

var handDown: bool = false
var handSpeed: float = 5
var handTime: float = .6

var currentHandAnimationTimer: float = 0

func _ready() -> void:
	rng = RandomNumberGenerator.new()

func setup(level:LevelData) -> void:
	tickets = level.tickets
	generate_ticket(tickets[0])

func _process(delta: float) ->void:
	date.text = current_date
	lives_label.text = str(lives)
	animateHand(delta)

	if !active || handDown: 
		return
		
	if Input.is_action_just_released('right') == true:
		if tickets[currentTicketIndex] == true:
			correct()
			bon.play()
		else:
			incorrect()
			
	if Input.is_action_just_released("left"):
		if tickets[currentTicketIndex] == false:
			non.play()
			correct()
		else:
			incorrect()

func correct() -> void:
	handDown = true

@onready var lives_label: Label = $lives

func incorrect() -> void:
	if currentTicket:
		currentTicket.shake()
		print('shaking')
	zut.play()
	lives -= 1

	if lives == 0:
		failed.emit('You failed to many ticket validations')

@onready var doneMessage: Label = $Done
func animateHand(delta: float) -> void:
	if currentTicket == null:
		return
		
	if handDown:
		currentHandAnimationTimer+= delta
		
		if currentHandAnimationTimer < handTime:
			currentTicket.rotation -=handSpeed*delta
		
		if currentHandAnimationTimer > handTime:
			if changeTicket:
				changeTicket = false
				currentTicketIndex += 1
				if currentTicketIndex == tickets.size():
					currentTicket.queue_free()
					doneMessage.visible = true
					complete()
					return
				else:
					currentTicket.set_label_text(generate_ticket_text(tickets[currentTicketIndex]))
			
			if (currentTicket.rotation + handSpeed*delta > .1):
				handDown = false
				currentHandAnimationTimer = 0
				changeTicket = true
			else:
				currentTicket.rotation +=handSpeed*delta
		
	if rng.randi_range(0,5) == 1:
		currentTicket.position.x = 94
		currentTicket.position.x = sway(currentTicket.position.x)
	if rng.randi_range(0,10) == 1:
		currentTicket.position.y = 137
		currentTicket.position.y = sway(currentTicket.position.y)

@onready var control: Control = $TicketContainer

func generate_ticket(valid: bool) -> void:
	var ticket := ticketScene.instantiate()
	control.add_child(ticket)
	ticket.set_label_text(generate_ticket_text(valid))
	ticket.position.x = 94
	ticket.position.y = 137
	currentTicket = ticket

var sway_magnitude: float = 3
var sway_timer: float = 0
var sway_period: float = 20
	
func sway(start:float)-> float:
	var displacement := sway_magnitude * sin(sway_timer / rng.randf_range(sway_period, 20))
	var v := start + displacement
	sway_timer += 1
	return v

var current_date := '2-5'
var current_month := 5
var months :=  [
'Jan',
'Fév',
'Mars',
'Avr',
'Mai',
'Juin',
'Juil',
'Août',
'Sept',
'Oct',
'Nov',
'Déc'
]

func generate_ticket_text(valid: bool) -> String:
	if valid:
		var type := rng.randi_range(1,2)
		if type == 2:
			return months[current_month-1]
		if type == 1:
			return current_date
	else:
		var type := rng.randi_range(1,2)
		if type == 2:
			var month := rng.randi_range(0,11)
			while month == current_month - 1:
				month = rng.randi_range(0,11)
			
			return months[month]
			
		if type == 1:
			var d := random_date()
			while d == current_date:
				d = random_date()
			
			return d
	return ""

func random_date() -> String:
	return "%d-%d" % [rng.randi_range(1,31), rng.randi_range(0,11)]
