extends Node3D

const NAVY := Color("#0D2440")
const CYAN := Color("#3BE8FF")
const ICE := Color("#CDEBFA")
const GOLD := Color("#E9B95B")

var day := 1
var hp := 100
var rage := 0
var coins := 35
var enemy_hp := 45
var in_battle := false
var player: CharacterBody3D
var camera: Camera3D
var day_text: Label
var status_text: Label
var message_text: Label
var battle_box: PanelContainer
var enemy_text: Label
var enemy_visual: Node3D

func _ready() -> void:
    _setup_input()
    _build_world()
    _build_player()
    _build_camera()
    _build_ui()
    _refresh()
    _say("День 1. Луна треснула. До Кровавого Полнолуния — 100 дней.")

func _process(_delta: float) -> void:
    if player and camera:
        var focus := player.global_position + Vector3(0, 1.0, 0)
        camera.global_position = camera.global_position.lerp(focus + Vector3(7, 7, 9), 0.07)
        camera.look_at(focus)

func _physics_process(delta: float) -> void:
    if not player or in_battle:
        return
    var axis := Vector2(Input.get_action_strength("move_right") - Input.get_action_strength("move_left"), Input.get_action_strength("move_back") - Input.get_action_strength("move_forward"))
    var direction := Vector3(axis.x, 0, axis.y).normalized()
    player.velocity.x = direction.x * 4.0
    player.velocity.z = direction.z * 4.0
    if not player.is_on_floor():
        player.velocity.y -= 20.0 * delta
    else:
        player.velocity.y = -0.2
    player.move_and_slide()
    if Input.is_action_just_pressed("interact"):
        _interact()

func _setup_input() -> void:
    var keys := {"move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A, "move_right": KEY_D, "interact": KEY_E}
    for action in keys:
        if not InputMap.has_action(action):
            InputMap.add_action(action)
        var event := InputEventKey.new()
        event.physical_keycode = keys[action]
        InputMap.action_add_event(action, event)

func _build_world() -> void:
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.48, 0.60, 0.72)
    env.ambient_light_energy = 0.7
    env.fog_enabled = true
    env.fog_light_color = Color(0.66, 0.78, 0.88)
    env.fog_density = 0.012
    env_node.environment = env
    add_child(env_node)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_color = Color(0.78, 0.88, 1.0)
    sun.light_energy = 1.1
    add_child(sun)

    var ground := StaticBody3D.new()
    ground.name = "SnowGround"
    add_child(ground)
    _box(ground, "Snowfield", Vector3(0, -0.35, 0), Vector3(48, 0.5, 48), ICE)
    var ground_shape := CollisionShape3D.new()
    var ground_box := BoxShape3D.new()
    ground_box.size = Vector3(48, 0.5, 48)
    ground_shape.shape = ground_box
    ground_shape.position = Vector3(0, -0.35, 0)
    ground.add_child(ground_shape)

    for i in range(12):
        var a := TAU * float(i) / 12.0
        var p := Vector3(cos(a) * 19.0, 0, sin(a) * 19.0)
        _cone(self, "Mountain", p + Vector3(0, 4.5, 0), 5.0, 9.0 + float(i % 3), Color("#40596E"))
        _cone(self, "Snowcap", p + Vector3(0, 9.0, 0), 2.8, 4.0, Color("#DCEAF0"))

    _building(Vector3(-7, 0, -5), Vector3(5, 3, 4), Color("#45596B"))
    _building(Vector3(7, 0, -6), Vector3(4, 2.4, 4), Color("#586B78"))
    _building(Vector3(0, 0, -9), Vector3(4.5, 2.5, 3), Color("#5A6570"))

    _box(self, "StallCounter", Vector3(3.5, 0.55, 2), Vector3(3.4, 1.1, 1.2), Color("#76553B"))
    _box(self, "Canopy", Vector3(3.5, 2.0, 2), Vector3(4.0, 0.25, 1.8), CYAN)
    for x in [1.9, 5.1]:
        for z in [1.35, 2.65]:
            _box(self, "StallPost", Vector3(x, 1.1, z), Vector3(0.12, 2.0, 0.12), Color("#493A32"))

    _box(self, "GateFrame", Vector3(-5, 1.3, 7), Vector3(3.6, 2.6, 0.6), Color("#27313D"))
    _box(self, "GateDoor", Vector3(-5, 1.15, 6.65), Vector3(2.4, 2.3, 0.15), Color("#111D2B"))
    _sphere(self, "SolomonCoin", Vector3(-5, 2.0, 6.35), 0.42, GOLD)

    for p in [Vector3(-3,0,2), Vector3(8,0,2), Vector3(-10,0,3)]:
        _box(self, "LanternPole", p + Vector3(0,1.2,0), Vector3(0.12,2.4,0.12), Color("#071421"))
        _sphere(self, "Lantern", p + Vector3(0,2.45,0), 0.25, CYAN)

func _building(pos: Vector3, size: Vector3, color: Color) -> void:
    _box(self, "TownBuilding", pos + Vector3(0,size.y/2,0), size, color)
    _cone(self, "Roof", pos + Vector3(0,size.y + 1.0,0), max(size.x,size.z) * 0.72, 2.0, Color("#263D55"))

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Hero"
    player.position = Vector3(0, 0.2, 5)
    add_child(player)
    var shape := CapsuleShape3D.new()
    shape.radius = 0.34
    shape.height = 1.6
    var collision := CollisionShape3D.new()
    collision.shape = shape
    collision.position.y = 0.8
    player.add_child(collision)
    _box(player, "Coat", Vector3(0,1.0,0), Vector3(0.62,0.82,0.38), Color("#263D55"))
    _sphere(player, "Head", Vector3(0,1.68,0), 0.29, Color("#C99B78"))
    _box(player, "Scarf", Vector3(0,1.34,-0.02), Vector3(0.7,0.14,0.42), CYAN)
    _box(player, "LeftBoot", Vector3(-0.16,0.34,0), Vector3(0.2,0.52,0.24), Color("#071421"))
    _box(player, "RightBoot", Vector3(0.16,0.34,0), Vector3(0.2,0.52,0.24), Color("#071421"))

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(7, 7, 14)
    camera.fov = 48
    add_child(camera)
    camera.current = true
    camera.look_at(player.global_position + Vector3(0,1,0))

func _build_ui() -> void:
    var ui := CanvasLayer.new()
    add_child(ui)
    var header := PanelContainer.new()
    header.position = Vector2(18, 16)
    header.custom_minimum_size = Vector2(460, 112)
    header.add_theme_stylebox_override("panel", _panel_style(NAVY, CYAN))
    ui.add_child(header)
    var col := VBoxContainer.new()
    header.add_child(col)
    day_text = Label.new()
    day_text.add_theme_color_override("font_color", CYAN)
    day_text.add_theme_font_size_override("font_size", 21)
    col.add_child(day_text)
    status_text = Label.new()
    status_text.add_theme_color_override("font_color", Color.WHITE)
    col.add_child(status_text)

    var actions := PanelContainer.new()
    actions.anchor_left = 1.0
    actions.anchor_top = 1.0
    actions.anchor_right = 1.0
    actions.anchor_bottom = 1.0
    actions.offset_left = -265
    actions.offset_top = -205
    actions.offset_right = -18
    actions.offset_bottom = -18
    actions.add_theme_stylebox_override("panel", _panel_style(NAVY, CYAN))
    ui.add_child(actions)
    var action_col := VBoxContainer.new()
    actions.add_child(action_col)
    _button(action_col, "Войти в данж", _enter_dungeon)
    _button(action_col, "Торговать (+10)", _trade)
    _button(action_col, "Завершить день", _end_day)
    _button(action_col, "Управление", _help)

    message_text = Label.new()
    message_text.position = Vector2(18, 145)
    message_text.custom_minimum_size = Vector2(560, 54)
    message_text.add_theme_color_override("font_color", Color.WHITE)
    message_text.add_theme_font_size_override("font_size", 16)
    ui.add_child(message_text)

    battle_box = PanelContainer.new()
    battle_box.position = Vector2(350, 455)
    battle_box.custom_minimum_size = Vector2(580, 180)
    battle_box.add_theme_stylebox_override("panel", _panel_style(Color("#101B2B"), CYAN))
    battle_box.visible = false
    ui.add_child(battle_box)
    var battle_col := VBoxContainer.new()
    battle_box.add_child(battle_col)
    var heading := Label.new()
    heading.text = "СТОЛКНОВЕНИЕ"
    heading.add_theme_color_override("font_color", CYAN)
    heading.add_theme_font_size_override("font_size", 22)
    battle_col.add_child(heading)
    enemy_text = Label.new()
    enemy_text.add_theme_color_override("font_color", Color.WHITE)
    battle_col.add_child(enemy_text)
    var row := HBoxContainer.new()
    battle_col.add_child(row)
    _button(row, "Атаковать", _attack)
    _button(row, "Защита", _guard)
    _button(row, "Отступить", _flee)

func _panel_style(bg: Color, edge: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = bg
    style.border_color = edge
    style.set_border_width_all(2)
    style.set_corner_radius_all(8)
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    return style

func _button(parent: Node, title: String, callback: Callable) -> void:
    var b := Button.new()
    b.text = title
    b.custom_minimum_size = Vector2(0, 36)
    b.add_theme_color_override("font_color", Color.WHITE)
    b.add_theme_color_override("font_hover_color", CYAN)
    b.add_theme_stylebox_override("normal", _panel_style(Color("#17314D"), CYAN))
    b.add_theme_stylebox_override("hover", _panel_style(Color("#234765"), CYAN))
    b.pressed.connect(callback)
    parent.add_child(b)

func _box(parent: Node, title: String, pos: Vector3, size: Vector3, color: Color) -> void:
    var instance := MeshInstance3D.new()
    instance.name = title
    var mesh := BoxMesh.new()
    mesh.size = size
    instance.mesh = mesh
    instance.position = pos
    instance.material_override = _material(color)
    parent.add_child(instance)

func _sphere(parent: Node, title: String, pos: Vector3, radius: float, color: Color) -> void:
    var instance := MeshInstance3D.new()
    instance.name = title
    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0
    mesh.radial_segments = 8
    mesh.rings = 4
    instance.mesh = mesh
    instance.position = pos
    instance.material_override = _material(color)
    parent.add_child(instance)

func _cone(parent: Node, title: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
    var instance := MeshInstance3D.new()
    instance.name = title
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.0
    mesh.bottom_radius = radius
    mesh.height = height
    mesh.radial_segments = 5
    instance.mesh = mesh
    instance.position = pos
    instance.material_override = _material(color)
    parent.add_child(instance)

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 1.0
    return mat

func _interact() -> void:
    if player.global_position.distance_to(Vector3(-5,0,6.5)) < 4.0:
        _enter_dungeon()
    elif player.global_position.distance_to(Vector3(3.5,0,2)) < 4.0:
        _trade()
    else:
        _say("Рядом нет объекта для взаимодействия.")

func _enter_dungeon() -> void:
    if in_battle:
        return
    in_battle = true
    enemy_hp = 45
    battle_box.visible = true
    _spawn_enemy()
    _update_battle()
    _say("Снежный скиталец преграждает путь!")

func _spawn_enemy() -> void:
    if enemy_visual:
        enemy_visual.queue_free()
    enemy_visual = Node3D.new()
    enemy_visual.position = Vector3(-5,0,9)
    add_child(enemy_visual)
    _sphere(enemy_visual, "WraithCore", Vector3(0,1.1,0), 0.65, Color("#91C8D9"))
    _box(enemy_visual, "WraithCloak", Vector3(0,0.72,0), Vector3(1.0,1.1,0.45), Color("#253C58"))
    _sphere(enemy_visual, "EyeL", Vector3(-0.2,1.25,-0.4), 0.08, CYAN)
    _sphere(enemy_visual, "EyeR", Vector3(0.2,1.25,-0.4), 0.08, CYAN)

func _attack() -> void:
    if not in_battle:
        return
    var damage := randi_range(12, 19)
    enemy_hp -= damage
    rage = mini(100, rage + 15)
    if enemy_hp <= 0:
        in_battle = false
        battle_box.visible = false
        coins += 20
        rage = mini(100, rage + 20)
        if enemy_visual:
            enemy_visual.queue_free()
        _say("Победа! Получено 20 монет.")
    else:
        _enemy_turn(false)
        _say("Ты нанёс %d урона." % damage)
    _refresh()
    _update_battle()

func _guard() -> void:
    if not in_battle:
        return
    rage = mini(100, rage + 10)
    _enemy_turn(true)
    _say("Защита снижает получаемый урон.")
    _refresh()
    _update_battle()

func _enemy_turn(guarding: bool) -> void:
    var damage := randi_range(7, 13)
    if guarding:
        damage = int(damage * 0.4)
    hp = maxi(0, hp - damage)
    if hp == 0:
        hp = 50
        in_battle = false
        battle_box.visible = false
        if enemy_visual:
            enemy_visual.queue_free()
        _say("Герой очнулся дома. HP восстановлено до 50.")

func _flee() -> void:
    in_battle = false
    battle_box.visible = false
    if enemy_visual:
        enemy_visual.queue_free()
    _say("Ты отступил из столкновения.")

func _update_battle() -> void:
    if enemy_text:
        enemy_text.text = "Снежный скиталец  //  HP: %d / 45" % enemy_hp

func _trade() -> void:
    coins += 10
    _say("Сделка на базаре: +10 монет.")
    _refresh()

func _end_day() -> void:
    if in_battle:
        return
    if day < 100:
        day += 1
        hp = mini(100, hp + 25)
        rage = maxi(0, rage - 10)
        _say("Наступил новый день. До Полнолуния: %d дней." % (101 - day))
    else:
        _say("Кровавое Полнолуние. Цикл достиг финала.")
    _refresh()

func _help() -> void:
    _say("WASD — движение. E — взаимодействие. Подойди к бирюзовой палатке или двери данжа.")

func _refresh() -> void:
    day_text.text = "ДЕНЬ %03d  //  ДО ПОЛНОЛУНИЯ: %03d" % [day, 101 - day]
    status_text.text = "HP %d/100    ЯРОСТЬ %d/100    МОНЕТЫ %d" % [hp, rage, coins]

func _say(value: String) -> void:
    if message_text:
        message_text.text = value
