extends Node3D
## Own the authored gate presentation/collision; the session supplies permission.

@onready var hinge: Node3D = $GateHinge
@onready var collision: CollisionShape3D = $GateHinge/Leaf/Collision
@onready var status: Label3D = $GateStatus

func refresh_access(allowed: bool) -> void:
	hinge.rotation.y = -atan(0.31) - (PI / 2 if allowed else 0.0)
	collision.set_deferred("disabled", allowed)
	status.text = "ENTRY OPEN" if allowed else "STUDENT ID / TODAY'S PASS"
