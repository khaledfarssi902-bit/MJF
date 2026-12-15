extends CharacterBody2D
class_name MissionCharacter

signal interact_requested(actor: MissionCharacter)
signal ability_requested(actor: MissionCharacter)

const GRAVITY := 1650.0
const SPEED := 315.0
const ACCEL := 1850.0
const JUMP := -720.0

var role := "raed"
var slot := 0
var ai := false
var leader: MissionCharacter
var facing := 1
var phase := 0.0
var anim := "idle"
var crouching := false

func configure(new_role: String, new_slot: int, use_ai: bool, follow: MissionCharacter = null) -> void:
    role = new_role
    slot = new_slot
    ai = use_ai
    leader = follow

func _ready() -> void:
    collision_layer = 2
    collision_mask = 1
    var col := CollisionShape2D.new()
    var capsule := CapsuleShape2D.new()
    capsule.radius = 15.0
    capsule.height = 78.0
    col.shape = capsule
    col.position = Vector2(0, -40)
    add_child(col)

func _physics_process(delta: float) -> void:
    phase += delta
    var axis := 0.0
    var jump_now := false
    crouching = false
    if ai:
        if is_instance_valid(leader):
            var gap := leader.global_position.x - global_position.x
            if absf(gap) > 95.0:
                axis = signf(gap)
            jump_now = leader.global_position.y < global_position.y - 65.0 and is_on_floor()
    else:
        var prefix := "p1_" if slot == 0 else "p2_"
        axis = Input.get_axis(prefix + "left", prefix + "right")
        jump_now = Input.is_action_just_pressed(prefix + "jump")
        crouching = Input.is_action_pressed(prefix + "down")
        if Input.is_action_just_pressed(prefix + "interact"):
            interact_requested.emit(self)
        if Input.is_action_just_pressed(prefix + "ability"):
            ability_requested.emit(self)
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    if jump_now and is_on_floor() and not crouching:
        velocity.y = JUMP
    velocity.x = move_toward(velocity.x, axis * (SPEED * (0.45 if crouching else 1.0)), ACCEL * delta)
    if absf(axis) > 0.05:
        facing = 1 if axis > 0.0 else -1
        scale.x = float(facing)
    move_and_slide()
    if not is_on_floor():
        anim = "jump" if velocity.y < 0.0 else "fall"
    elif crouching:
        anim = "crouch"
    elif absf(axis) > 0.05:
        anim = "run" if absf(axis) > 0.75 else "walk"
    else:
        anim = "idle"
    queue_redraw()

func _draw() -> void:
    var bob := 0.0
    if anim == "idle":
        bob = sin(phase * 2.0) * 1.5
    elif anim in ["walk", "run"]:
        bob = absf(sin(phase * (8.0 if anim == "walk" else 12.0))) * 3.0
    var skin := Color("#efc49c") if role == "raed" else Color("#dcae91")
    var coat := Color("#d28a45") if role == "raed" else Color("#42a9a4")
    var dark := Color("#263b50")
    draw_circle(Vector2(0, -89 + bob), 15, skin)
    draw_rect(Rect2(-12, -74 + bob, 24, 34), coat)
    draw_rect(Rect2(-13, -45 + bob, 11, 31), dark)
    draw_rect(Rect2(2, -45 + bob, 11, 31), dark)
    draw_rect(Rect2(-18, -72 + bob, 9, 27), skin)
    draw_rect(Rect2(9, -72 + bob, 9, 27), skin)
    draw_rect(Rect2(-17, -16, 14, 7), Color("#e3e8e6"))
    draw_rect(Rect2(3, -16, 14, 7), Color("#e3e8e6"))
    draw_circle(Vector2(5, -92 + bob), 2.0, Color("#172b3a"))
    if role == "raed":
        draw_rect(Rect2(-11, -105 + bob, 22, 6), Color("#314e63"))
    else:
        draw_arc(Vector2(0, -91 + bob), 16, PI, TAU, 24, Color("#273c54"), 4.0)
    if anim in ["run", "walk"]:
        var swing := sin(phase * (9.0 if anim == "walk" else 13.0)) * 8.0
        draw_line(Vector2(-5, -42), Vector2(-7 + swing, -19), dark, 5.0)
        draw_line(Vector2(5, -42), Vector2(7 - swing, -19), dark, 5.0)
    else:
        draw_line(Vector2(-5, -42), Vector2(-7, -17), dark, 5.0)
        draw_line(Vector2(5, -42), Vector2(7, -17), dark, 5.0)
