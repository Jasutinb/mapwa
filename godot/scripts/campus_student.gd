extends InteractionTarget
## A friendly campus student who gives the player a reason to wander.

@export var idle_phase := 0.0
var home_y := 0.0

func _ready() -> void:
	super._ready()
	home_y = position.y

func _process(delta: float) -> void:
	idle_phase += delta
	$Model.position.y = sin(idle_phase * 1.4) * 0.025
