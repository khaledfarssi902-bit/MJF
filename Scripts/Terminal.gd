extends Area2D
var required_role := "nour"
var activated := false
func _process(_delta: float) -> void:
    queue_redraw()
func _draw() -> void:
    var c := Color("#4de0cf") if activated else Color("#efb84d")
    draw_circle(Vector2.ZERO,42,Color(c,0.14))
    draw_arc(Vector2.ZERO,30,0,TAU,40,c,4)
    draw_rect(Rect2(-10,-10,20,20),c,false,3)
    draw_line(Vector2(-6,0),Vector2(6,0),c,2)
