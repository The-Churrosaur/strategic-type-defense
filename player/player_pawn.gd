class_name PlayerPawn
extends Node2D
## Owns the player's in-world representation and response to player commands.

var _laser_fade: Tween

@onready var laser: Line2D = $Laser


func show_laser(impact_point: Vector2, hit: bool) -> void:
	# Stop the previous fade so a quick follow-up shot starts at full opacity.
	if _laser_fade != null:
		_laser_fade.kill()
	laser.points = PackedVector2Array([Vector2(0, -18), to_local(impact_point)])
	laser.default_color = Color("8ef5dd") if hit else Color("ff966f")
	laser.modulate.a = 1.0
	_laser_fade = create_tween()
	_laser_fade.tween_property(laser, "modulate:a", 0.0, 0.16)
