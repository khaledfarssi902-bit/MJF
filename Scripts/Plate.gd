extends Node2D
var active := false
func _process(_delta: float) -> void:
    queue_redraw()
func _draw() -> void:
    draw_rect(Rect2(-55,-8,110,16),Color("#4de0cf") if active else Color("#d59b48"))
    draw_circle(Vector2.ZERO,24,Color(0.3,0.8,0.7,0.15))
