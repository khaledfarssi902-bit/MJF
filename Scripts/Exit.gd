extends Node2D
var phase := 0.0
func _process(delta: float) -> void:
    phase += delta
    queue_redraw()
func _draw() -> void:
    var pulse := 0.75 + 0.2 * sin(phase * 2.4)
    draw_circle(Vector2.ZERO, 60, Color(0.2,0.85,0.8,0.12))
    draw_arc(Vector2.ZERO, 48, 0.0, TAU, 56, Color(0.3,0.95,0.83,pulse), 5.0)
    draw_arc(Vector2.ZERO, 34, 0.4, TAU-0.4, 56, Color(0.95,0.73,0.34,pulse), 3.0)
    draw_line(Vector2(0,-25), Vector2(0,25), Color("#e8fff8"), 3.0)
    draw_line(Vector2(-20,0), Vector2(20,0), Color("#e8fff8"), 3.0)
