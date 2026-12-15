extends RigidBody2D
func _draw() -> void:
    draw_rect(Rect2(-32,-32,64,64),Color("#a9764e"))
    draw_rect(Rect2(-26,-26,52,52),Color("#e6b27b"),false,3)
    draw_line(Vector2(-22,-22),Vector2(22,22),Color("#e6b27b"),3)
    draw_line(Vector2(22,-22),Vector2(-22,22),Color("#e6b27b"),3)
