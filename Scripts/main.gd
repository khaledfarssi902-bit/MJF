extends Node2D

const CharacterScene = preload("res://Scenes/Character.tscn")
const STAGE_NAMES := ["الاستيقاظ", "الطريق المغلق", "الإشارة الأولى", "الأزقة", "المبنى المهجور", "سر الساحة", "المدخل الصناعي", "شبكة الطاقة", "المحطة المركزية", "حافة الغابة", "الكهف القديم", "الجسر المعلّق", "منطقة المراقبة", "المختبر", "الغرفة المركزية", "طريق العودة", "قلب الشبكة", "المهمة المزدوجة"]
const GROUND_Y := 800.0

var state := "menu"
var mode := "solo"
var active_role := "raed"
var stage := 1
var world_width := 2600.0
var hero_a: MissionCharacter
var hero_b: MissionCharacter
var active_hero: MissionCharacter
var buddy: MissionCharacter
var camera: Camera2D
var ui: CanvasLayer
var panel: VBoxContainer
var crate: RigidBody2D
var terminal: Area2D
var plate_visual: Node2D
var plate_x := 1050.0
var plate_on := false
var stage_complete := false
var status_label: Label
var objective_label: Label
var echoes := 0
var save_path := "user://dual_mission_save.json"
var world_nodes: Array[Node] = []

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _setup_inputs()
    _load_save()
    ui = CanvasLayer.new()
    add_child(ui)
    _menu()

func _setup_inputs() -> void:
    var binds := {
        "p1_left":[KEY_A], "p1_right":[KEY_D], "p1_jump":[KEY_W, KEY_SPACE], "p1_down":[KEY_S],
        "p1_interact":[KEY_E], "p1_ability":[KEY_Q], "p2_left":[KEY_LEFT], "p2_right":[KEY_RIGHT],
        "p2_jump":[KEY_UP, KEY_SHIFT], "p2_down":[KEY_DOWN], "p2_interact":[KEY_CTRL],
        "p2_ability":[KEY_ALT], "pause_game":[KEY_ESCAPE]
    }
    for action in binds:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        else:
            InputMap.action_erase_events(action)
        for code in binds[action]:
            var ev := InputEventKey.new()
            ev.physical_keycode = code
            InputMap.action_add_event(action, ev)
    for i in range(2):
        var prefix := "p1_" if i == 0 else "p2_"
        for pair in [["left", JOY_AXIS_LEFT_X, -1.0], ["right", JOY_AXIS_LEFT_X, 1.0]]:
            var motion := InputEventJoypadMotion.new()
            motion.axis = pair[1]
            motion.axis_value = pair[2]
            motion.device = i
            InputMap.action_add_event(prefix + pair[0], motion)
        for pair in [["jump", JOY_BUTTON_A], ["interact", JOY_BUTTON_X], ["ability", JOY_BUTTON_Y]]:
            var button := InputEventJoypadButton.new()
            button.button_index = pair[1]
            button.device = i
            InputMap.action_add_event(prefix + pair[0], button)

func _load_save() -> void:
    if not FileAccess.file_exists(save_path):
        return
    var f := FileAccess.open(save_path, FileAccess.READ)
    if f == null:
        return
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    f.close()
    if parsed is Dictionary:
        stage = clampi(int(parsed.get("stage", 1)), 1, 18)
        echoes = int(parsed.get("echoes", 0))
        mode = str(parsed.get("mode", "solo"))
        active_role = str(parsed.get("role", "raed"))

func _save() -> void:
    var f := FileAccess.open(save_path, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify({"stage":stage,"echoes":echoes,"mode":mode,"role":active_role}))
        f.close()

func _clear_ui() -> void:
    for child in ui.get_children():
        child.queue_free()

func _base_ui(title: String, subtitle: String = "") -> void:
    _clear_ui()
    var bg := ColorRect.new()
    bg.color = Color("#091a28")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(bg)
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(center)
    var card := PanelContainer.new()
    card.custom_minimum_size = Vector2(690, 650)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.055, 0.12, 0.18, 0.97)
    style.border_color = Color("#5cc8bd")
    style.set_border_width_all(2)
    style.set_corner_radius_all(22)
    style.content_margin_left = 34
    style.content_margin_right = 34
    style.content_margin_top = 26
    style.content_margin_bottom = 26
    card.add_theme_stylebox_override("panel", style)
    center.add_child(card)
    panel = VBoxContainer.new()
    panel.add_theme_constant_override("separation", 13)
    card.add_child(panel)
    panel.add_child(_label(title, 42, Color("#f0c35f")))
    if subtitle != "":
        panel.add_child(_label(subtitle, 19, Color("#79d9cf")))

func _label(text_value: String, size: int = 24, color: Color = Color("#eef7f5")) -> Label:
    var label := Label.new()
    label.text = text_value
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.custom_minimum_size = Vector2(0, 36)
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
    label.layout_direction = Control.LAYOUT_DIRECTION_RTL
    label.text_direction = Control.TEXT_DIRECTION_RTL
    return label

func _button(text_value: String, action: Callable) -> void:
    var b := Button.new()
    b.text = text_value
    b.custom_minimum_size = Vector2(0, 55)
    b.focus_mode = Control.FOCUS_ALL
    b.pressed.connect(action)
    panel.add_child(b)

func _menu() -> void:
    state = "menu"
    _base_ui("المهمة المزدوجة", "DUAL MISSION  •  أرض الأصداء")
    panel.add_child(_label("رحلة جانبية تعاونية بين رائد ونور لإعادة تشغيل شبكة العالم.", 20))
    _button("لعبة جديدة", _mode_menu)
    _button("متابعة اللعبة", _continue)
    _button("التحكم", _controls)
    _button("الخروج", func(): get_tree().quit())

func _mode_menu() -> void:
    _base_ui("اختر نمط اللعب", "اللعب الفردي مع رفيق ذكي أو لاعبان على الجهاز نفسه")
    _button("لاعب واحد", func(): mode = "solo"; _role_menu())
    _button("لاعبان محلياً", func(): mode = "coop"; _role_menu())
    _button("عودة", _menu)

func _role_menu() -> void:
    _base_ui("اختر الشخصية الرئيسية", "يمكن التبديل بين رائد ونور في اللعب الفردي بواسطة Tab")
    _button("رائد — القوة والآليات", func(): active_role = "raed"; stage = 1; _start_stage())
    _button("نور — التقنية والاستكشاف", func(): active_role = "nour"; stage = 1; _start_stage())
    _button("عودة", _mode_menu)

func _continue() -> void:
    _start_stage()

func _controls() -> void:
    _base_ui("التحكم", "اللاعب الأول")
    panel.add_child(_label("A / D: حركة   W أو Space: قفز   E: تفاعل   Q: قدرة", 19))
    panel.add_child(_label("اللاعب الثاني: الأسهم للحركة   Up: قفز   Right Ctrl: تفاعل", 19))
    panel.add_child(_label("Tab: تبديل الشخصية في النمط الفردي   Esc: إيقاف مؤقت", 19))
    _button("عودة", _menu)

func _start_stage() -> void:
    state = "playing"
    get_tree().paused = false
    plate_on = false
    stage_complete = false
    for n in world_nodes:
        if is_instance_valid(n):
            n.queue_free()
    world_nodes.clear()
    var chapter := int((stage - 1) / 3)
    world_width = 2500.0 + float(stage % 3) * 260.0
    var bg := Node2D.new()
    bg.set_script(load("res://Scripts/Backdrop.gd"))
    bg.set("theme_id", chapter)
    bg.set("level_width", world_width)
    add_child(bg)
    world_nodes.append(bg)
    _platform(Vector2(world_width * 0.5, 850), Vector2(world_width, 100), true)
    _platform(Vector2(500, 690), Vector2(300, 28))
    _platform(Vector2(920, 590), Vector2(270, 28))
    _platform(Vector2(1390, 680), Vector2(340, 28))
    _platform(Vector2(1810, 590), Vector2(310, 28))
    _platform(Vector2(2200, 720), Vector2(260, 28))
    _spawn_crate(Vector2(470, 768))
    plate_x = 1100.0 + float(stage % 3) * 65.0
    _draw_plate()
    var required_role := "nour" if stage % 2 == 1 else "raed"
    _spawn_terminal(Vector2(1510, 635), required_role)
    hero_a = CharacterScene.instantiate() as MissionCharacter
    hero_b = CharacterScene.instantiate() as MissionCharacter
    var first_role := active_role
    var second_role := "nour" if first_role == "raed" else "raed"
    hero_a.configure(first_role, 0, false)
    hero_b.configure(second_role, 1, mode == "solo", hero_a)
    hero_a.global_position = Vector2(150, GROUND_Y)
    hero_b.global_position = Vector2(235, GROUND_Y)
    add_child(hero_a)
    add_child(hero_b)
    world_nodes.append(hero_a)
    world_nodes.append(hero_b)
    active_hero = hero_a
    buddy = hero_b
    hero_a.interact_requested.connect(_interact)
    hero_b.interact_requested.connect(_interact)
    hero_a.ability_requested.connect(_ability)
    hero_b.ability_requested.connect(_ability)
    camera = Camera2D.new()
    camera.enabled = true
    camera.zoom = Vector2(0.9, 0.9)
    add_child(camera)
    camera.make_current()
    world_nodes.append(camera)
    _spawn_exit(Vector2(world_width - 115, 730))
    _make_hud()
    _save()

func _platform(pos: Vector2, size: Vector2, floor_piece: bool = false) -> void:
    var body := StaticBody2D.new()
    body.position = pos
    body.collision_layer = 1
    body.collision_mask = 2
    var col := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = size
    col.shape = shape
    body.add_child(col)
    add_child(body)
    world_nodes.append(body)
    var visual := Node2D.new()
    visual.position = pos
    visual.set_script(load("res://Scripts/Platform.gd"))
    visual.set("platform_size", size)
    visual.set("floor_piece", floor_piece)
    visual.set("theme_id", int((stage-1)/3))
    add_child(visual)
    world_nodes.append(visual)

func _spawn_crate(pos: Vector2) -> void:
    crate = RigidBody2D.new()
    crate.position = pos
    crate.mass = 2.0
    crate.linear_damp = 2.8
    crate.lock_rotation = true
    crate.collision_layer = 1
    crate.collision_mask = 1
    var shape := RectangleShape2D.new()
    shape.size = Vector2(65, 65)
    var col := CollisionShape2D.new()
    col.shape = shape
    crate.add_child(col)
    crate.set_script(load("res://Scripts/Crate.gd"))
    add_child(crate)
    world_nodes.append(crate)

func _draw_plate() -> void:
    plate_visual = Node2D.new()
    plate_visual.position = Vector2(plate_x, 792)
    plate_visual.set_script(load("res://Scripts/Plate.gd"))
    add_child(plate_visual)
    world_nodes.append(plate_visual)

func _spawn_terminal(pos: Vector2, role_needed: String) -> void:
    terminal = Area2D.new()
    terminal.position = pos
    terminal.set_script(load("res://Scripts/Terminal.gd"))
    terminal.set("required_role", role_needed)
    var shape := CircleShape2D.new()
    shape.radius = 65
    var col := CollisionShape2D.new()
    col.shape = shape
    terminal.add_child(col)
    add_child(terminal)
    world_nodes.append(terminal)

func _spawn_exit(pos: Vector2) -> void:
    var exit_node := Node2D.new()
    exit_node.position = pos
    exit_node.set_script(load("res://Scripts/Exit.gd"))
    add_child(exit_node)
    world_nodes.append(exit_node)

func _make_hud() -> void:
    _clear_ui()
    var bar := PanelContainer.new()
    bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
    bar.offset_bottom = 112
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 20)
    bar.add_child(row)
    var info := Label.new()
    info.text = "المرحلة %02d / 18   —   %s" % [stage, STAGE_NAMES[stage-1]]
    info.add_theme_font_size_override("font_size", 24)
    row.add_child(info)
    objective_label = _label("ادفع الصندوق إلى اللوحة ثم فعّل الجهاز بالشخصية المناسبة.", 18)
    row.add_child(objective_label)
    status_label = _label("الأصداء: %d    |    الشخصية: %s" % [echoes, _role_name(active_role)], 18, Color("#f0c35f"))
    row.add_child(status_label)
    var pause := Button.new()
    pause.text = "إيقاف"
    pause.pressed.connect(_pause)
    row.add_child(pause)
    ui.add_child(bar)

func _role_name(role: String) -> String:
    return "رائد" if role == "raed" else "نور"

func _interact(actor: MissionCharacter) -> void:
    if not is_instance_valid(terminal) or actor.global_position.distance_to(terminal.global_position) > 115:
        _status("اقترب من لوحة التحكم أولاً.")
        return
    if terminal.get("required_role") != actor.role:
        _status("هذه اللوحة تحتاج إلى " + _role_name(str(terminal.get("required_role"))) + ".")
        return
    terminal.set("activated", true)
    terminal.queue_redraw()
    _status("تم تفعيل الجهاز. ادفع الصندوق إلى لوحة الضغط.")

func _ability(actor: MissionCharacter) -> void:
    if actor.role == "nour":
        _status("حللت نور الإشارة: الجهاز يعمل بعد تفعيل لوحة الضغط.")
    else:
        _status("رائد مستعد لتحريك الأجسام الميكانيكية.")

func _status(message: String) -> void:
    if is_instance_valid(status_label):
        status_label.text = message

func _physics_process(_delta: float) -> void:
    if state != "playing":
        return
    if Input.is_action_just_pressed("pause_game"):
        _pause()
        return
    if not is_instance_valid(hero_a) or not is_instance_valid(hero_b):
        return
    var camera_target := (hero_a.global_position + hero_b.global_position) * 0.5
    camera.global_position = camera.global_position.lerp(Vector2(clampf(camera_target.x, 800, world_width-800), 610), 0.07)
    if is_instance_valid(crate):
        plate_on = absf(crate.global_position.x - plate_x) < 60 and crate.global_position.y < 835
    if is_instance_valid(plate_visual):
        plate_visual.set("active", plate_on)
    if plate_on and terminal.get("activated") and not stage_complete:
        stage_complete = true
        objective_label.text = "نجح التعاون! توجّه إلى بوابة الخروج عند يمين المنطقة."
        _status("انفتح المسار. اقترب من البوابة المضيئة.")
    if stage_complete and (hero_a.global_position.x > world_width - 180 or hero_b.global_position.x > world_width - 180):
        _finish_stage()

func _swap_solo() -> void:
    if mode != "solo" or state != "playing":
        return
    var temporary := hero_a
    hero_a = hero_b
    hero_b = temporary
    hero_a.configure(hero_a.role, 0, false)
    hero_b.configure(hero_b.role, 1, true, hero_a)
    active_hero = hero_a
    buddy = hero_b
    active_role = hero_a.role
    _status("أصبحت تتحكم بـ " + _role_name(active_role))

func _pause() -> void:
    if state != "playing":
        return
    state = "paused"
    get_tree().paused = true
    _base_ui("إيقاف مؤقت", "تم إيقاف اللعب")
    _button("متابعة", func(): get_tree().paused = false; state = "playing"; _make_hud())
    _button("إعادة المرحلة", func(): get_tree().paused = false; _start_stage())
    _button("القائمة الرئيسية", func(): get_tree().paused = false; _menu())

func _finish_stage() -> void:
    if state != "playing":
        return
    state = "result"
    stage_complete = true
    echoes += 1
    _save()
    _base_ui("اكتملت المرحلة!", "أعدتما تشغيل إحدى عقد شبكة الأصداء.")
    panel.add_child(_label("الأصداء التي جمعتها: %d" % echoes, 22, Color("#66d5c6")))
    if stage < 18:
        _button("المرحلة التالية", func(): stage += 1; _save(); _start_stage())
    else:
        _button("مشهد النهاية", _ending)
    _button("إعادة المرحلة", _start_stage)
    _button("القائمة الرئيسية", _menu)

func _ending() -> void:
    _base_ui("المهمة المزدوجة", "اكتملت الحملة")
    panel.add_child(_label("اكتشف رائد ونور أن ناظر نظام إدارة قديم نفّذ أوامر ببيانات تالفة. أصلحا سجلاته وأعادا التوازن إلى شبكة الطاقة.", 22))
    _button("العودة إلى القائمة", _menu)

func _unhandled_input(event: InputEvent) -> void:
    if state == "playing" and mode == "solo" and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
        _swap_solo()
