extends Node
## Aims the pawn's shot at the resolved target or along the miss path.

## The level assigns the pawn this controller drives.
@export var pawn: PlayerPawn


func fire(target: Enemy) -> void:
	if target != null:
		pawn.show_laser(target.global_position, true)
	else:
		pawn.show_laser(pawn.global_position + Vector2.UP * 344.0, false)
