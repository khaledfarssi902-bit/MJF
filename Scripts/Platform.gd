extends Node2D
var platform_size := Vector2(200,28)
var floor_piece := false
var theme_id := 0
func _draw() -> void:
    var colors := [Color("#315b6c"),Color("#58616b"),Color("#6b534a"),Color("#3f725f"),Color("#3c5870"),Color("#485b83")]
    var c: Color = colors[clampi(theme_id,0,5)]
    draw_rect(Rect2(-platform_size.x/2,-platform_size.y/2,platform_size.x,platform_size.y),c)
    draw_rect(Rect2(-platform_size.x/2,-platform_size.y/2,platform_size.x,6),Color("#68c8bd"))
    if floor_piece:
        for i in range(int(platform_size.x/55)):
            draw_circle(Vector2(-platform_size.x/2+float(i)*55+22,12),3,Color("#d0e2dd",0.55))
