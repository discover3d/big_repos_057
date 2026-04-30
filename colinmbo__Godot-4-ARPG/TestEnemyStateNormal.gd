extends State


var enemy : Enemy


func _ready():
	super()
	enemy = owner as Enemy


# Called when first entering state
func enter():
	# animation travel to idle state
	pass


# Called once per frame
func update(delta):
	pass


# Called once per physics frame
func physics_update(delta):
	pass


# Called when exiting state
func exit():
	pass
