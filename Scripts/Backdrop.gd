extends Node2D
var theme_id := 0
var level_width := 2600.0
func _draw() -> void:
    var colors := [Color("#10283b"),Color("#1a3042"),Color("#382e36"),Color("#123b35"),Color("#17233e"),Color("#191b34")]
    var c: Color = colors[clampi(theme_id,0,5)]
    draw_rect(Rect2(0,0,level_width,900),c)
    draw_rect(Rect2(0,450,level_width,450),Color(c.lightened(0.25).r,c.lightened(0.25).g,c.lightened(0.25).b,0.4))
    for i in range(14):
        var x := float(i)*220.0
        var h := 130.0 + float((i*73)%170)
        draw_colored_polygon(PackedVector2Array([Vector2(x,800),Vector2(x+110,800-h),Vector2(x+220,800)]),c.lightened(0.18))
    for i in range(36):
        var x := float((i*197)%int(level_width))
        var y := float(70+(i*113)%430)
        draw_circle(Vector2(x,y),float(1+(i%3)),Color("#c7f3e7",0.35))
