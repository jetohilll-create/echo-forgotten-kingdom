extends Node2D

const ARDEN_OVERWORLD_TEXTURE := preload("res://assets/arden_overworld.svg")
const ARDEN_WALK_TEXTURES := [
    preload("res://assets/arden_walk_1.svg"),
    preload("res://assets/arden_walk_2.svg"),
    preload("res://assets/arden_walk_3.svg"),
    preload("res://assets/arden_walk_4.svg")
]
const TILE := 32
const PLAYER_SPEED := 155.0
const WORLD_SIZE := Vector2i(40, 30)
const FOREST_SIZE := Vector2i(60, 45)
const RUINS_SIZE := Vector2i(38, 28)
const ARDEN_BATTLE_TEXTURES := [
    preload("res://assets/arden_battle.svg"),
    preload("res://assets/arden_battle_frame_1.svg"),
    preload("res://assets/arden_battle_frame_2.svg"),
    preload("res://assets/arden_battle_frame_3.svg"),
    preload("res://assets/arden_battle_uppercut.svg"),
    preload("res://assets/arden_battle_kick.svg")
]

var zone := "village"
var player_pos := Vector2(9 * TILE, 10 * TILE)
var facing := Vector2.DOWN
var quest_stage := 0
var hp := 30
var max_hp := 30
var spirit := 10
var gold := 12
var potions := 2
var companion_eira := false
var in_battle := false
var enemy_hp := 24
var enemy_max_hp := 24
var enemy_name := "Лесной слизень"
var enemy_kind := "slime"
var enemy_damage_min := 3
var enemy_damage_max := 6
var enemy_charge_min := 8
var enemy_charge_max := 11
var enemy_gold_reward := 8
var enemy_exp_reward := 18
var enemy_charge_interval := 3
var encounter_armed := true
var enemy_turn := 0
var arden_level := 1
var arden_exp := 0
var exp_to_next := 30
var guarding := false
var enemy_charge := false
var battle_anim_time := 0.0
var battle_anim_kind := ""
var battle_idle_time := 0.0
var battle_flash := 0.0
var impact_timer := 0.0
var impact_kind := "hit"
var message := "Ты прибыл в Лунный Ручей. Поговори с Мэрой у колодца."
var dialog_open := false
var dialog_text := ""
var nearby_npc := ""
var world_time := 0.0
var player_moving := false
var battle_log := "Лесной слизень преграждает путь."

# Android touch controls: left virtual stick + right action buttons.
var touch_vector := Vector2.ZERO
var joystick_finger := -1
var joystick_origin := Vector2.ZERO
var touch_attack := false
var touch_interact := false
var touch_potion := false
var touch_guard := false

var npcs := [
    {"name":"Мэра", "kind":"mayor", "pos":Vector2(214,302)},
    {"name":"Торен", "kind":"merchant", "pos":Vector2(486,382)},
    {"name":"Эйра", "kind":"eira", "pos":Vector2(366,302)},
    {"name":"Рудик", "kind":"farmer", "pos":Vector2(335,610)},
    {"name":"Нелли", "kind":"flower", "pos":Vector2(795,620)},
    {"name":"Мило", "kind":"child", "pos":Vector2(570,720)},
    {"name":"Хальд", "kind":"guard", "pos":Vector2(1135,360)}
]
var forest_npcs := [
    {"name":"Орин", "kind":"guide", "pos":Vector2(1090,1010)},
    {"name":"Тарен", "kind":"scout", "pos":Vector2(1370,790)},
    {"name":"Сава", "kind":"hermit", "pos":Vector2(730,930)}
]
var ruins_npcs := [{"name":"Эхо Стража", "kind":"guardian", "pos":Vector2(600,390)}]

func _ready() -> void:
    get_window().title = "Эхо Забытого Королевства — Godot"
    queue_redraw()

func _process(delta: float) -> void:
    world_time += delta
    battle_anim_time = maxf(0.0, battle_anim_time - delta)
    if in_battle and battle_anim_time <= 0.0:
        battle_idle_time += delta
    battle_flash = maxf(0.0, battle_flash - delta)
    impact_timer = maxf(0.0, impact_timer - delta)
    if not in_battle and not dialog_open:
        _move_player(delta)
    queue_redraw()

func _move_player(delta: float) -> void:
    player_moving = false
    var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if direction == Vector2.ZERO:
        direction = Vector2(
            float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
            float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
        ).normalized()
    if touch_vector.length() > 0.12:
        direction = touch_vector
    if direction != Vector2.ZERO:
        facing = direction
        var candidate := player_pos + direction * PLAYER_SPEED * delta
        if not _blocked(candidate):
            player_pos = candidate
            player_moving = true
    if zone == "forest":
        var encounter_distance := player_pos.distance_to(Vector2(20*TILE, 6*TILE))
        if encounter_distance > 88.0:
            encounter_armed = true
        elif quest_stage >= 3 and encounter_armed and encounter_distance < 28.0 and not in_battle:
            encounter_armed = false
            _start_battle()

func _blocked(pos: Vector2) -> bool:
    var world_px := Vector2(WORLD_SIZE * TILE) if zone == "village" else (Vector2(RUINS_SIZE * TILE) if zone == "ruins" else Vector2(FOREST_SIZE * TILE))
    if pos.x < 8 or pos.y < 8 or pos.x > world_px.x - 24 or pos.y > world_px.y - 32:
        return true
    # Solid house footprints and large trunks.
    if zone == "village":
        var solids := [
            Rect2(18, 8, 190, 150), Rect2(465, 10, 185, 150),
            Rect2(820, 250, 130, 110), Rect2(1030, 520, 130, 110)
        ]
        for rect in solids:
            if rect.has_point(pos + Vector2(16, 25)):
                return true
    return false

func _input(event: InputEvent) -> void:
    var view := get_viewport_rect().size
    var joy_center := Vector2(112, view.y - 132)
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.distance_to(joy_center) <= 112 and joystick_finger == -1:
                joystick_finger = event.index
                joystick_origin = joy_center
                _update_joystick(event.position)
                get_viewport().set_input_as_handled()
            else:
                _handle_touch_button(event.position)
                get_viewport().set_input_as_handled()
        elif event.index == joystick_finger:
            joystick_finger = -1
            touch_vector = Vector2.ZERO
            get_viewport().set_input_as_handled()
    elif event is InputEventScreenDrag and event.index == joystick_finger:
        _update_joystick(event.position)
        get_viewport().set_input_as_handled()

func _update_joystick(position: Vector2) -> void:
    var delta := position - joystick_origin
    touch_vector = delta.limit_length(58.0) / 58.0

func _handle_touch_button(position: Vector2) -> void:
    var view := get_viewport_rect().size
    var base := Vector2(view.x - 118, view.y - 130)
    if position.distance_to(base) < 54:
        if in_battle:
            _battle_action("hit")
        else:
            _interact()
    elif position.distance_to(base + Vector2(-105, 50)) < 43:
        _battle_action("potion")
    elif position.distance_to(base + Vector2(-10, -105)) < 43:
        _battle_action("guard")
    elif position.distance_to(base + Vector2(-112, -45)) < 43:
        if in_battle:
            _battle_action("heavy")
        else:
            _interact()
    elif position.distance_to(base + Vector2(-112, -105)) < 43:
        _battle_action("combo")

func _unhandled_key_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode in [KEY_E, KEY_SPACE, KEY_ENTER]:
            if in_battle:
                _battle_action("hit")
            elif dialog_open:
                dialog_open = false
            else:
                _interact()
        elif event.keycode == KEY_1 and in_battle:
            _battle_action("potion")
        elif event.keycode == KEY_2 and in_battle:
            _battle_action("guard")
        elif event.keycode == KEY_3 and in_battle:
            _battle_action("heavy")
        elif event.keycode == KEY_4 and in_battle:
            _battle_action("combo")
        elif event.keycode == KEY_ESCAPE:
            if dialog_open:
                dialog_open = false
            elif in_battle:
                battle_log = "Отступить сейчас нельзя. Выбери действие."

func _interact() -> void:
    var candidates := npcs if zone == "village" else (ruins_npcs if zone == "ruins" else forest_npcs)
    var nearest: Dictionary = {}
    var best := 76.0
    for npc in candidates:
        var d: float = player_pos.distance_to(npc.pos)
        if d < best:
            best = d
            nearest = npc
    if not nearest.is_empty():
        _talk(nearest)
    elif zone == "village" and player_pos.x > 1160:
        zone = "forest"
        player_pos = Vector2(3*TILE, 14*TILE)
        message = "Ты вошёл в Шепчущий лес."
    elif zone == "forest" and player_pos.x < 80:
        zone = "village"
        player_pos = Vector2(37*TILE, 14*TILE)
        message = "Ты вернулся в Лунный Ручей."
    elif zone == "forest" and player_pos.y < 48 and player_pos.x > 900 and quest_stage >= 4:
        zone = "ruins"
        player_pos = Vector2(19*TILE, 24*TILE)
        message = "Глава I: Северные руины. Камни откликаются на присутствие Эйры."
    elif zone == "ruins" and player_pos.y > (RUINS_SIZE.y*TILE-60):
        zone = "forest"
        player_pos = Vector2(33*TILE, 2*TILE)
        message = "Ты вернулся к северной опушке."

func _talk(npc: Dictionary) -> void:
    var name: String = npc.name
    if name == "Мэра":
        if quest_stage == 0:
            quest_stage = 1
            dialog_text = "Арден, хорошо, что ты пришёл. На восточной тропе появился странный слизень. Найди его в Шепчущем лесу и возвращайся."
        elif quest_stage == 1:
            dialog_text = "Слизень прячется на поляне к востоку от входа в лес. Будь осторожен: он раздувается перед сильной атакой."
        elif quest_stage == 2:
            quest_stage = 3
            dialog_text = "Ты вернулся! Значит, лесная тропа снова открыта. Но следы указывают на древние руины за северной чащей. Поговори с Эйрой — она знает старые предания."
            message = "Глава I: лесная тропа очищена. Поговори с Эйрой."
        else:
            dialog_text = "Лесная тропа открыта, но в чаще всё ещё встречаются опасные существа. Эйра поможет разобраться с тайной руин."
    elif name == "Эйра":
        if quest_stage >= 3:
            companion_eira = true
            quest_stage = maxi(quest_stage, 4)
            dialog_text = "Я обещала остаться в деревне, пока путь не станет безопаснее. Ты сдержал слово, Арден. Теперь я присоединяюсь к тебе. В руинах на севере скрыта история нашего королевства."
        else:
            dialog_text = "Руины на севере хранят старую тайну. Сначала помоги деревне и очисти восточную тропу."
    elif name == "Эхо Стража":
        if quest_stage == 4 and companion_eira:
            dialog_text = "Два голоса звучат в унисон. Каменная печать вспыхивает, открывая проход глубже в руины. Древнее испытание пробуждено."
            quest_stage = 5
            message = "Печать пробуждена. Впереди — испытание древнего королевства."
        elif quest_stage == 5:
            dialog_open = false
            _start_battle()
            return
        elif quest_stage >= 6:
            dialog_text = "Страж склонил голову. Печать признала вас хранителями древнего знания."
        else:
            dialog_text = "Камень безмолвен. Здесь не хватает второго голоса."
    elif name == "Торен":
        dialog_text = "Я чиню снаряжение и продаю припасы. Когда соберёшь немного золота, загляни ко мне."
    elif name == "Орин":
        dialog_text = "Старые деревья помнят дорогу к руинам. Ищи камни с вырезанным знаком короны."
    elif name == "Тарен":
        dialog_text = "Не шуми у пруда. Терновые огоньки слетаются на резкие звуки и яркий свет."
    elif name == "Сава":
        dialog_text = "Под корнями есть проходы, которых не видно с тропы. Мох растёт гуще там, где земля хранит воду."
    else:
        dialog_text = "%s: В Лунном Ручье всегда найдётся работа и добрая история." % name
    dialog_open = true

func _start_battle() -> void:
    in_battle = true
    battle_idle_time = 0.0
    battle_anim_time = 0.0
    battle_anim_kind = ""
    enemy_turn = 0
    guarding = false
    enemy_charge = false
    if zone == "ruins" and quest_stage == 5:
        enemy_kind = "guardian"
        enemy_name = "Страж Печати"
        enemy_max_hp = 92
        enemy_damage_min = 7
        enemy_damage_max = 10
        enemy_charge_min = 14
        enemy_charge_max = 18
        enemy_gold_reward = 35
        enemy_exp_reward = 65
        enemy_charge_interval = 3
        battle_log = "Страж древнего королевства пробуждается. Арден, приготовься!"
    elif quest_stage == 1:
        enemy_kind = "slime"
        enemy_name = "Лесной слизень"
        enemy_max_hp = 24
        enemy_damage_min = 3
        enemy_damage_max = 6
        enemy_charge_min = 8
        enemy_charge_max = 11
        enemy_gold_reward = 8
        enemy_exp_reward = 18
        enemy_charge_interval = 3
        battle_log = "Лесной слизень выпрыгивает из травы! Твой ход."
    else:
        var encounter := randi_range(0, 1)
        if encounter == 0:
            enemy_kind = "beetle"
            enemy_name = "Мшистый жук"
            enemy_max_hp = 34
            enemy_damage_min = 4
            enemy_damage_max = 7
            enemy_charge_min = 9
            enemy_charge_max = 12
            enemy_gold_reward = 12
            enemy_exp_reward = 25
            enemy_charge_interval = 2
            battle_log = "Из-под корней выбирается мшистый жук! Твой ход."
        else:
            enemy_kind = "wisp"
            enemy_name = "Терновый огонёк"
            enemy_max_hp = 20
            enemy_damage_min = 5
            enemy_damage_max = 8
            enemy_charge_min = 10
            enemy_charge_max = 13
            enemy_gold_reward = 10
            enemy_exp_reward = 22
            enemy_charge_interval = 4
            battle_log = "Между деревьями вспыхивает терновый огонёк! Твой ход."
    enemy_hp = enemy_max_hp

func _battle_action(action: String) -> void:
    if not in_battle:
        return
    var damage := 0
    var action_text := ""
    match action:
        "hit":
            damage = randi_range(5, 8) + arden_level - 1
            action_text = "Арден наносит удар кулаком: %d урона." % damage
        "heavy":
            if spirit < 3:
                battle_log = "Недостаточно духа: сильный удар требует 3."
                return
            spirit -= 3
            damage = randi_range(10, 14) + (arden_level - 1) * 2
            action_text = "Сильный удар! %d урона." % damage
        "combo":
            if spirit < 5:
                battle_log = "Недостаточно духа: Шквал требует 5."
                return
            spirit -= 5
            for i in range(4):
                damage += randi_range(4, 6) + arden_level - 1
            action_text = "Шквал ударов: четыре приёма, %d урона." % damage
        "potion":
            if potions <= 0 or hp >= max_hp:
                battle_log = "Зелье нельзя использовать сейчас."
                return
            potions -= 1
            var restored := mini(12, max_hp - hp)
            hp += restored
            action_text = "Зелье восстановило %d HP." % restored
        "guard":
            guarding = true
            action_text = "Арден защищается: следующий удар будет ослаблен."
        _:
            return

    if action != "guard":
        enemy_hp = maxi(0, enemy_hp - damage)
        battle_anim_kind = action
        battle_idle_time = 0.0
        battle_anim_time = 0.42 if action == "hit" else (0.62 if action == "heavy" else 0.9)
        battle_flash = 0.16
        impact_timer = 0.30 if action == "hit" else (0.42 if action == "heavy" else 0.58)
        impact_kind = action
    battle_log = action_text
    if enemy_hp <= 0:
        _win_battle()
        return

    enemy_turn += 1
    var incoming := randi_range(enemy_damage_min, enemy_damage_max) + int(enemy_turn / 4)
    var enemy_message := ""
    if enemy_charge:
        battle_anim_kind = "enemy_blast"
        battle_anim_time = 0.7
        battle_flash = 0.22
        incoming = randi_range(enemy_charge_min, enemy_charge_max)
        enemy_message = "Страж обрушивает каменный кулак!" if enemy_kind == "guardian" else ("Жук бросается всем телом!" if enemy_kind == "beetle" else ("Огонёк выпускает терновый импульс!" if enemy_kind == "wisp" else "Слизень выпускает заряженный плевок!"))
        enemy_charge = false
    elif enemy_turn % enemy_charge_interval == 0:
        enemy_charge = true
        enemy_message = "Страж собирает силу в каменной печати!" if enemy_kind == "guardian" else ("Жук пригибается и готовится к рывку!" if enemy_kind == "beetle" else ("Огонёк мерцает, собирая энергию!" if enemy_kind == "wisp" else "Слизень раздувается и готовит сильную атаку!"))
        incoming = 0
    else:
        enemy_message = "Страж наносит тяжёлый удар!" if enemy_kind == "guardian" else ("Жук щёлкает хитиновыми лапами!" if enemy_kind == "beetle" else ("Огонёк жалит вспышкой!" if enemy_kind == "wisp" else "Слизень атакует."))
    if guarding and incoming > 0:
        incoming = maxi(1, int(ceil(float(incoming) * 0.35)))
        battle_log += "\nЗащита снизила урон до %d. %s" % [incoming, enemy_message]
        guarding = false
    elif incoming > 0:
        battle_log += "\n%s Урон: %d." % [enemy_message, incoming]
    else:
        battle_log += "\n%s" % enemy_message
    hp = maxi(0, hp - incoming)
    if action == "hit":
        spirit = mini(10, spirit + 1)
    if hp <= 0:
        hp = max_hp
        in_battle = false
        player_pos = Vector2(9*TILE, 10*TILE)
        message = "Арден пришёл в себя в деревне. Здоровье восстановлено."

func _win_battle() -> void:
    in_battle = false
    guarding = false
    if enemy_kind == "slime" and quest_stage == 1:
        quest_stage = 2
    elif enemy_kind == "guardian" and quest_stage == 5:
        quest_stage = 6
    gold += enemy_gold_reward
    arden_exp += enemy_exp_reward
    var level_messages: Array[String] = []
    while arden_exp >= exp_to_next:
        arden_exp -= exp_to_next
        arden_level += 1
        exp_to_next = 30 + (arden_level - 1) * 20
        max_hp += 5
        hp = max_hp
        spirit = mini(10, spirit + 2)
        level_messages.append("Уровень %d!" % arden_level)
    var level_message := " " + " ".join(level_messages) if not level_messages.is_empty() else ""
    var return_hint := " Вернись к Мэре." if quest_stage == 2 else (" Глава I завершена: тайна печати раскрыта." if quest_stage == 6 else "")
    message = "%s побеждён! +%d золота, +%d опыта.%s%s" % [enemy_name,enemy_gold_reward,enemy_exp_reward,level_message,return_hint]

func _draw() -> void:
    var view := get_viewport_rect().size
    var world := Vector2(WORLD_SIZE*TILE) if zone == "village" else (Vector2(RUINS_SIZE*TILE) if zone == "ruins" else Vector2(FOREST_SIZE*TILE))
    var camera := Vector2(
        clamp(player_pos.x - view.x/2, 0.0, maxf(0.0, world.x-view.x)),
        clamp(player_pos.y - view.y/2, 0.0, maxf(0.0, world.y-view.y))
    )
    draw_set_transform(-camera)
    _draw_ground()
    if zone == "village": _draw_village()
    elif zone == "ruins": _draw_ruins()
    else: _draw_forest()
    _draw_people()
    _draw_arden()
    draw_set_transform(Vector2.ZERO)
    _draw_hud(view)
    if dialog_open: _draw_dialog(view)
    if in_battle: _draw_battle(view)
    if DisplayServer.is_touchscreen_available():
        _draw_touch_controls(view)

func _draw_ground() -> void:
    # Modular 32px ground tiles: restrained palette, crisp pixel clusters and deterministic variation.
    var size := WORLD_SIZE if zone == "village" else (RUINS_SIZE if zone == "ruins" else FOREST_SIZE)
    var base := Color("#78995c") if zone == "village" else (Color("#77745d") if zone == "ruins" else Color("#496f4d"))
    var mid := Color("#86a566") if zone == "village" else (Color("#8d876a") if zone == "ruins" else Color("#557b50"))
    var dark := Color("#58794d") if zone == "village" else (Color("#4b5148") if zone == "ruins" else Color("#385d43"))
    for y in range(size.y):
        for x in range(size.x):
            var p := Vector2(x*TILE,y*TILE)
            var h := posmod(x*37+y*71+x*y*3, 23)
            var c := base
            if h in [0, 8, 17]: c = mid
            elif h in [3, 12, 20]: c = dark
            draw_rect(Rect2(p,Vector2(TILE,TILE)),c)
            # Tiny stepped highlights/shadows read as pixel clusters, not noise.
            if h in [1, 7, 14]:
                draw_rect(Rect2(p+Vector2(5+(x%3)*5,7+(y%3)*4),Vector2(5,3)),Color("#a8bd79",0.78))
                draw_rect(Rect2(p+Vector2(9+(x%2)*7,11+(y%2)*5),Vector2(3,2)),Color("#c1cb83",0.62))
            elif h in [4, 10, 18]:
                draw_rect(Rect2(p+Vector2(7,20),Vector2(8,3)),Color("#3d6545",0.68))
                draw_rect(Rect2(p+Vector2(12,17),Vector2(3,3)),Color("#65864e",0.8))
            elif h == 6:
                draw_rect(Rect2(p+Vector2(22,8),Vector2(4,4)),Color("#d1c17a",0.7))
                draw_rect(Rect2(p+Vector2(19,12),Vector2(3,3)),Color("#9caf68",0.8))
            # Occasional tiny flowers and clover patches.
            if posmod(x*11+y*19, 47) == 0:
                draw_rect(Rect2(p+Vector2(13,13),Vector2(3,3)),Color("#e7c56e"))
                draw_rect(Rect2(p+Vector2(10,16),Vector2(3,3)),Color("#d77b79"))
                draw_rect(Rect2(p+Vector2(16,16),Vector2(3,3)),Color("#d77b79"))
    # Scattered grass blades are sparse and sit within their own tile.
    for y in range(1,size.y-1):
        for x in range(1,size.x-1):
            if posmod(x*17+y*29, 31) == 0:
                var p := Vector2(x*TILE+16,y*TILE+20)
                draw_line(p,p+Vector2(-4,-7),Color("#a6bd72"),2.0)
                draw_line(p,p+Vector2(1,-9),Color("#c0ca7e"),2.0)
                draw_line(p,p+Vector2(5,-6),Color("#91aa65"),2.0)

func _draw_village() -> void:
    # Main village plan: connected lanes, a central square and small residential yards.
    # The paths are deliberately narrower than the old empty cross-shaped roads.
    # Narrow, gently bending village lanes with irregular grassy shoulders.
    _draw_path_poly([
        Vector2(408,0), Vector2(468,0), Vector2(468,316), Vector2(506,360),
        Vector2(506,500), Vector2(480,548), Vector2(470,960), Vector2(410,960),
        Vector2(416,548), Vector2(382,516), Vector2(382,380), Vector2(408,330)
    ], Color("#b99a70"))
    # A narrow, slightly uneven village lane links the homes and gardens.
    _draw_path_poly([
        Vector2(0,448), Vector2(1280,448), Vector2(1280,496), Vector2(0,496)
    ], Color("#b99a70"))
    # The market square opens out around the well and stall, with soft corners.
    _draw_path_poly([
        Vector2(506,398), Vector2(908,398), Vector2(936,420), Vector2(936,534),
        Vector2(908,558), Vector2(506,534)
    ], Color("#c5a77c"))
    # Fine worn marks follow the lane; a few stones soften the hard edges.
    for i in range(28):
        var x := 24.0 + float((i * 79) % 1220)
        var y := 452.0 + float((i * 17) % 34)
        draw_rect(Rect2(x,y,5+(i%3)*2,2),Color("#8f7658",0.48))
    for p in [Vector2(390,345),Vector2(480,330),Vector2(480,540),Vector2(385,540),
        Vector2(910,420),Vector2(910,510),Vector2(250,448),Vector2(670,448)]:
        _draw_stone(p)

    # Distinct homes with porches, chimneys, window light and small gardens.
    _draw_house(Vector2(28,38), Color("#8d493d"), Color("#d6b77d"))
    _draw_house(Vector2(465,22), Color("#4d6574"), Color("#c7b17e"))
    _draw_house(Vector2(845,255), Color("#78523c"), Color("#d2b87e"))
    _draw_house(Vector2(1045,610), Color("#6d5948"), Color("#c8b27f"))
    _draw_house(Vector2(70,650), Color("#55734f"), Color("#c9b57f"))
    _draw_house(Vector2(1030,70), Color("#8a6045"), Color("#d8c28e"))

    # Central well, market and notice board create a readable village square.
    _draw_well(Vector2(278,190))
    _draw_stall(Vector2(440,290))
    _draw_notice_board(Vector2(585,575))
    _draw_bench(Vector2(700,545))
    _draw_bench(Vector2(820,545))
    _draw_lamp(Vector2(560,350))
    _draw_lamp(Vector2(925,540))
    _draw_lamp(Vector2(355,560))
    _draw_lamp(Vector2(505,650))

    # Layered trees around the outskirts; keep the central routes and buildings visible.
    for p in [Vector2(188,4),Vector2(760,80),Vector2(1160,120),Vector2(650,690),
        Vector2(1180,800),Vector2(40,850),Vector2(900,820),Vector2(270,700)]:
        _draw_tree(p, false)
    # Flower beds and bushes around paths and fences.
    for p in [Vector2(252,366),Vector2(402,365),Vector2(700,540),Vector2(1080,760),
        Vector2(610,210),Vector2(735,300),Vector2(970,315),Vector2(1120,520),
        Vector2(180,580),Vector2(930,700)]:
        _draw_flowers(p)
    for p in [Vector2(620,130),Vector2(680,160),Vector2(990,180),Vector2(1130,350),
        Vector2(140,560),Vector2(750,760),Vector2(900,740)]:
        _draw_bush(p)

    # Fenced vegetable gardens and a small orchard.
    _draw_fence_rect(Rect2(760,365,145,82))
    for row in range(3):
        for col in range(6):
            var bed := Vector2(775+col*20,380+row*18)
            draw_rect(Rect2(bed,Vector2(14,9)),Color("#765337"))
            draw_rect(Rect2(bed+Vector2(3,-3),Vector2(8,5)),
                [Color("#7da45c"),Color("#91ad58"),Color("#b7a24f")][(row+col)%3])
    for p in [Vector2(1120,670),Vector2(1170,670),Vector2(1120,730),Vector2(1170,730)]:
        _draw_tree(p,false)
    # Domestic details: woodpile, laundry, flower pots and a cart.
    _draw_woodpile(Vector2(920,320))
    _draw_laundry(Vector2(650,665))
    _draw_cart(Vector2(610,465))
    _draw_pot(Vector2(820,330),Color("#d77b79"))
    _draw_pot(Vector2(960,590),Color("#e7c56e"))
    _draw_fence_rect(Rect2(55,610,175,95))
    _draw_fence_rect(Rect2(1010,570,190,115))
    # Small lived-in yard clusters: herb rows, stepping stones and rain barrels.
    for p in [Vector2(245,105),Vector2(245,128),Vector2(690,90),Vector2(700,112),
        Vector2(980,275),Vector2(1002,275),Vector2(85,755),Vector2(108,755)]:
        _draw_bush(p)
    for p in [Vector2(235,145),Vector2(720,145),Vector2(1000,300),Vector2(115,775)]:
        _draw_pot(p,Color("#d77b79"))
    # Short fence runs define property edges without boxing in the walkways.
    _draw_fence_rect(Rect2(235,72,90,54))
    _draw_fence_rect(Rect2(690,185,112,48))
    _draw_fence_rect(Rect2(960,650,42,105))
    # A shallow pond in the far corner, safely away from the village paths.
    _draw_pond(Vector2(65,180),Vector2(125,75))

func _draw_forest() -> void:
    # Forest paths branch between clearings rather than forming a single cross.
    _draw_path_poly([
        Vector2(0,420),Vector2(1920,420),Vector2(1920,500),Vector2(0,500)
    ],Color("#987a55"))
    _draw_path_poly([
        Vector2(255,450),Vector2(345,450),Vector2(345,1040),Vector2(255,1040)
    ],Color("#987a55"))
    _draw_path_poly([
        Vector2(280,930),Vector2(1390,930),Vector2(1390,1015),Vector2(280,1015)
    ],Color("#987a55"))
    _draw_path_poly([
        Vector2(1000,460),Vector2(1090,460),Vector2(1090,800),Vector2(1000,800)
    ],Color("#987a55"))
    for p in [Vector2(90,115),Vector2(330,145),Vector2(1390,170),Vector2(1600,370),
        Vector2(90,900),Vector2(1510,1040),Vector2(700,90),Vector2(1000,120),
        Vector2(1740,760),Vector2(600,1100),Vector2(1280,1180),Vector2(30,520)]:
        _draw_tree(p,true)
    for p in [Vector2(345,620),Vector2(470,760),Vector2(1120,520),Vector2(1320,900),
        Vector2(560,1180),Vector2(850,700),Vector2(1500,650),Vector2(1800,1080)]:
        _draw_flowers(p)
    for p in [Vector2(410,560),Vector2(530,840),Vector2(1160,600),Vector2(1430,820),
        Vector2(920,1120),Vector2(1680,550)]:
        _draw_bush(p)
    _draw_house(Vector2(1500,930),Color("#604b36"),Color("#b38b58"))
    _draw_notice_board(Vector2(1610,930))
    _draw_woodpile(Vector2(1580,1000))
    _draw_pond(Vector2(1250,250),Vector2(175,105))
    _draw_bridge(Vector2(1284,316),108)
    _draw_fallen_log(Vector2(430,1080),110)
    _draw_fallen_log(Vector2(1180,760),95)
    # Small forest clearings: fern clusters, mushrooms and exposed roots.
    for p in [Vector2(185,560),Vector2(610,500),Vector2(760,820),Vector2(1460,500),
        Vector2(1660,940),Vector2(350,1120),Vector2(1040,1080)]:
        _draw_fern(p)
    for p in [Vector2(500,610),Vector2(900,600),Vector2(1370,1080),Vector2(1770,900)]:
        _draw_mushrooms(p)
    _draw_roots(Vector2(690,165),58)
    _draw_roots(Vector2(1460,300),72)
    # Mossy rock shelves and overgrown ground mark the forest's older, quieter corners.
    _draw_rock_cluster(Vector2(70,700),1.0)
    _draw_rock_cluster(Vector2(870,250),0.85)
    _draw_rock_cluster(Vector2(1530,690),1.15)
    _draw_moss_patch(Vector2(570,1010),1.0)
    _draw_moss_patch(Vector2(1150,1120),0.8)
    _draw_moss_patch(Vector2(1800,430),0.9)

func _draw_ruins() -> void:
    _draw_path_poly([Vector2(560,0),Vector2(660,0),Vector2(660,760),Vector2(560,760)],Color("#9b8e70"))
    _draw_path_poly([Vector2(160,330),Vector2(1060,330),Vector2(1060,420),Vector2(160,420)],Color("#9b8e70"))
    for p in [Vector2(150,110),Vector2(760,110),Vector2(150,590),Vector2(760,590)]:
        draw_rect(Rect2(p,Vector2(190,90)),Color("#3e4843"))
        draw_rect(Rect2(p+Vector2(12,10),Vector2(166,70)),Color("#777b6c"))
        for k in range(4): draw_rect(Rect2(p+Vector2(18+k*42,18),Vector2(5,54)),Color("#565e54"))
    for p in [Vector2(430,230),Vector2(760,230),Vector2(430,500),Vector2(760,500)]:
        draw_rect(Rect2(p,Vector2(34,64)),Color("#8c907e"))
        draw_rect(Rect2(p+Vector2(5,8),Vector2(24,48)),Color("#a8a58b"))
    draw_rect(Rect2(540,330,150,110),Color("#39433e"))
    draw_rect(Rect2(552,340,126,90),Color("#8a866d"))
    draw_rect(Rect2(580,360,70,50),Color("#4f6961"))
    draw_colored_polygon(PackedVector2Array([Vector2(615,365),Vector2(640,390),Vector2(615,415),Vector2(590,390)]),Color("#d4c17b"))
    draw_circle(Vector2(615,390),8+sin(world_time*2.0)*2.0,Color("#d9e8bb",0.7))

func _draw_house(pos: Vector2, roof: Color, wall: Color) -> void:
    # Shadow, timber frame and wall.
    draw_rect(Rect2(pos+Vector2(5,76),Vector2(116,12)),Color(0.08,0.10,0.08,0.22))
    draw_rect(Rect2(pos+Vector2(8,18),Vector2(104,62)),Color("#4a352b"))
    draw_rect(Rect2(pos+Vector2(13,20),Vector2(94,55)),wall)
    draw_rect(Rect2(pos+Vector2(13,20),Vector2(94,5)),wall.lightened(0.10))
    # Roof layers and visible eaves.
    draw_rect(Rect2(pos+Vector2(2,13),Vector2(116,12)),Color("#382820"))
    draw_rect(Rect2(pos+Vector2(9,2),Vector2(102,18)),roof)
    draw_rect(Rect2(pos+Vector2(16,-5),Vector2(88,10)),roof.lightened(0.08))
    draw_rect(Rect2(pos+Vector2(18,28),Vector2(18,20)),Color("#5a3b2a"))
    draw_rect(Rect2(pos+Vector2(21,31),Vector2(12,14)),Color("#9ed0c8"))
    draw_rect(Rect2(pos+Vector2(78,28),Vector2(18,20)),Color("#5a3b2a"))
    draw_rect(Rect2(pos+Vector2(81,31),Vector2(12,14)),Color("#9ed0c8"))
    draw_rect(Rect2(pos+Vector2(48,43),Vector2(22,37)),Color("#513326"))
    draw_rect(Rect2(pos+Vector2(56,57),Vector2(4,4)),Color("#e2b65f"))
    draw_rect(Rect2(pos+Vector2(44,78),Vector2(30,5)),Color("#b79a70"))
    draw_rect(Rect2(pos+Vector2(92,-18),Vector2(12,20)),Color("#71513a"))
    draw_rect(Rect2(pos+Vector2(89,-22),Vector2(18,5)),Color("#d5c6a0"))
    draw_rect(Rect2(pos+Vector2(9,22),Vector2(4,48)),Color("#76523a"))
    draw_rect(Rect2(pos+Vector2(111,22),Vector2(4,48)),Color("#76523a"))

    # Roof shingles, timber window frames and warm flower boxes.
    for row in range(2):
        for col in range(5):
            var shingle := pos+Vector2(16+col*18,5+row*9)
            draw_line(shingle,shingle+Vector2(12,0),roof.lightened(0.16),2.0)
    for wx in [18.0,78.0]:
        draw_line(pos+Vector2(wx+10,32),pos+Vector2(wx+10,47),Color("#624632"),2.0)
        draw_line(pos+Vector2(wx+3,39),pos+Vector2(wx+17,39),Color("#624632"),2.0)
        draw_rect(Rect2(pos+Vector2(wx-4,28),Vector2(4,23)),Color("#795438"))
        draw_rect(Rect2(pos+Vector2(wx+20,28),Vector2(4,23)),Color("#795438"))
    draw_rect(Rect2(pos+Vector2(43,81),Vector2(34,5)),Color("#b99a70"))
    draw_rect(Rect2(pos+Vector2(20,50),Vector2(17,4)),Color("#5c854e"))
func _draw_tree(pos: Vector2, dark: bool) -> void:
    # Chunky top-down tree sprite: stepped canopy, dark outline and readable trunk.
    var variant := posmod(int(pos.x*3.0 + pos.y*5.0),3)
    var green := Color("#3e6848") if dark else Color("#477b4b")
    if variant == 1:
        green = Color("#4b7547") if not dark else Color("#3b6248")
    elif variant == 2:
        green = Color("#557b4b") if not dark else Color("#456b4b")
    var shade := green.darkened(0.25)
    var light := green.lightened(0.14)
    draw_rect(Rect2(pos+Vector2(26,82),Vector2(86,18)),Color(0.08,0.12,0.08,0.20))
    draw_rect(Rect2(pos+Vector2(48,58),Vector2(32,74)),Color("#49382a"))
    draw_rect(Rect2(pos+Vector2(55,67),Vector2(17,58)),Color("#8b6340"))
    draw_rect(Rect2(pos+Vector2(44,94),Vector2(39,9)),Color("#6b4a32"))
    # Outer silhouette is stepped to avoid a smooth vector-circle appearance.
    draw_rect(Rect2(pos+Vector2(22,25),Vector2(88,63)),shade)
    draw_rect(Rect2(pos+Vector2(34,12),Vector2(64,78)),shade)
    draw_rect(Rect2(pos+Vector2(43,5),Vector2(47,79)),shade)
    draw_rect(Rect2(pos+Vector2(27,30),Vector2(78,57)),green)
    draw_rect(Rect2(pos+Vector2(39,17),Vector2(60,64)),green)
    draw_rect(Rect2(pos+Vector2(48,10),Vector2(42,65)),green)
    # Large leaf clusters and highlights.
    draw_rect(Rect2(pos+Vector2(34,28),Vector2(24,18)),light)
    draw_rect(Rect2(pos+Vector2(59,15),Vector2(26,20)),light)
    draw_rect(Rect2(pos+Vector2(77,34),Vector2(20,18)),green.lightened(0.10))
    draw_rect(Rect2(pos+Vector2(44,55),Vector2(24,17)),green.lightened(0.08))
    draw_rect(Rect2(pos+Vector2(78,59),Vector2(17,13)),shade)
    draw_rect(Rect2(pos+Vector2(28,66),Vector2(18,12)),shade)
    for glint in [Vector2(43,31),Vector2(66,24),Vector2(86,43),Vector2(54,58),Vector2(72,69)]:
        draw_rect(Rect2(pos+glint,Vector2(6,4)),green.lightened(0.25))
    # A few dark notches give the canopy a hand-built pixel-art edge.
    draw_rect(Rect2(pos+Vector2(19,48),Vector2(8,14)),shade)
    draw_rect(Rect2(pos+Vector2(105,50),Vector2(8,13)),shade)
    # Each tree gets a distinct crown silhouette and a few leaf clusters.
    if variant == 0:
        draw_rect(Rect2(pos+Vector2(15,39),Vector2(15,23)),green.darkened(0.08))
        draw_rect(Rect2(pos+Vector2(88,19),Vector2(17,19)),light)
        draw_rect(Rect2(pos+Vector2(51,4),Vector2(14,8)),light.lightened(0.05))
    elif variant == 1:
        draw_rect(Rect2(pos+Vector2(24,7),Vector2(23,18)),green.lightened(0.06))
        draw_rect(Rect2(pos+Vector2(88,53),Vector2(18,18)),green.darkened(0.10))
        draw_rect(Rect2(pos+Vector2(48,65),Vector2(20,9)),light)
    else:
        draw_rect(Rect2(pos+Vector2(17,56),Vector2(21,17)),green.lightened(0.04))
        draw_rect(Rect2(pos+Vector2(80,10),Vector2(24,17)),green.darkened(0.08))
        draw_rect(Rect2(pos+Vector2(59,42),Vector2(19,10)),light.lightened(0.04))

func _draw_path_poly(points: Array, color: Color) -> void:
    # Roads are rendered as layered thick strokes; this avoids invalid polygon
    # triangulation on the hand-drawn concave village and forest paths.
    if points.size() < 2:
        return
    for i in range(points.size()):
        var a: Vector2 = points[i]
        var b: Vector2 = points[(i + 1) % points.size()]
        draw_line(a,b,Color("#617f50",0.48),82.0,true)
        draw_line(a,b,color,72.0,true)
        draw_line(a,b,color.lightened(0.05),64.0,true)
        draw_line(a,b,color.darkened(0.12),3.0,true)
        # Repeated worn marks follow each edge and read as compact pixel clusters.
        var segment := b-a
        if segment.length() > 20.0:
            var normal := Vector2(-segment.y,segment.x).normalized()
            for k in range(1, int(segment.length()/44.0)):
                var t := float(k)*44.0/segment.length()
                var mark := a.lerp(b,t) + normal * (5.0 if (i+k)%2 == 0 else -5.0)
                draw_rect(Rect2(mark,Vector2(7+(k%3)*2,2)),Color("#806b50",0.52))
                draw_rect(Rect2(mark+Vector2(3,3),Vector2(3,2)),Color("#d2b58a",0.58))

func _draw_stone(pos: Vector2) -> void:
    # Small irregular pixel stones with a dark contact shadow and chipped highlights.
    draw_rect(Rect2(pos+Vector2(2,10),Vector2(21,5)),Color(0.12,0.16,0.12,0.22))
    draw_rect(Rect2(pos+Vector2(1,4),Vector2(19,9)),Color("#686c60"))
    draw_rect(Rect2(pos+Vector2(4,1),Vector2(15,10)),Color("#9a907d"))
    draw_rect(Rect2(pos+Vector2(7,2),Vector2(9,4)),Color("#c1b59a"))
    draw_rect(Rect2(pos+Vector2(3,7),Vector2(5,3)),Color("#7f8071"))
    draw_rect(Rect2(pos+Vector2(17,5),Vector2(3,4)),Color("#77796d"))
    draw_rect(Rect2(pos+Vector2(10,9),Vector2(6,2)),Color("#77796d"))

func _draw_lamp(pos: Vector2) -> void:
    draw_rect(Rect2(pos+Vector2(10,12),Vector2(5,38)),Color("#59402d"))
    draw_rect(Rect2(pos+Vector2(4,5),Vector2(17,14)),Color("#6b4b31"))
    draw_rect(Rect2(pos+Vector2(8,8),Vector2(9,8)),Color("#f0ca73"))
    draw_rect(Rect2(pos+Vector2(6,3),Vector2(13,3)),Color("#493526"))

func _draw_bush(pos: Vector2) -> void:
    # Compact layered shrub with stepped foliage and small berry pixels.
    draw_rect(Rect2(pos+Vector2(3,19),Vector2(39,9)),Color(0.08,0.12,0.08,0.20))
    draw_rect(Rect2(pos+Vector2(4,10),Vector2(33,18)),Color("#355f42"))
    draw_rect(Rect2(pos+Vector2(1,7),Vector2(18,16)),Color("#477b4b"))
    draw_rect(Rect2(pos+Vector2(13,1),Vector2(22,21)),Color("#56884e"))
    draw_rect(Rect2(pos+Vector2(28,8),Vector2(17,17)),Color("#416f46"))
    draw_rect(Rect2(pos+Vector2(7,6),Vector2(10,8)),Color("#6b9855"))
    draw_rect(Rect2(pos+Vector2(20,4),Vector2(9,7)),Color("#79a45c"))
    draw_rect(Rect2(pos+Vector2(31,12),Vector2(8,6)),Color("#65904f"))
    for berry in [Vector2(10,17),Vector2(25,14),Vector2(34,18)]:
        draw_rect(Rect2(pos+berry,Vector2(3,3)),Color("#d77b79"))
    draw_rect(Rect2(pos+Vector2(15,22),Vector2(4,2)),Color("#a9bd73"))

func _draw_fence_rect(area: Rect2) -> void:
    var step := 18.0
    var x := area.position.x
    while x <= area.end.x:
        draw_rect(Rect2(x,area.position.y,5,area.size.y),Color("#765237"))
        draw_rect(Rect2(x-2,area.position.y-2,9,5),Color("#a77a4b"))
        x += step
    draw_rect(Rect2(area.position.x,area.position.y+18,area.size.x,5),Color("#9a7046"))
    draw_rect(Rect2(area.position.x,area.end.y-18,area.size.x,5),Color("#9a7046"))

func _draw_woodpile(pos: Vector2) -> void:
    for i in range(5):
        draw_rect(Rect2(pos+Vector2(i*11,0),Vector2(9,25)),Color("#805438"))
        draw_rect(Rect2(pos+Vector2(i*11,0),Vector2(9,3)),Color("#b18454"))
    draw_rect(Rect2(pos+Vector2(4,27),Vector2(52,4)),Color("#5a3e2d"))

func _draw_laundry(pos: Vector2) -> void:
    draw_rect(Rect2(pos,Vector2(4,42)),Color("#674a32"))
    draw_rect(Rect2(pos+Vector2(125,0),Vector2(4,42)),Color("#674a32"))
    draw_line(pos+Vector2(2,5),pos+Vector2(127,5),Color("#e1d5bb"),2.0)
    draw_rect(Rect2(pos+Vector2(20,7),Vector2(19,25)),Color("#b96670"))
    draw_rect(Rect2(pos+Vector2(54,7),Vector2(18,25)),Color("#668ba2"))
    draw_rect(Rect2(pos+Vector2(88,7),Vector2(20,25)),Color("#d2b86e"))

func _draw_cart(pos: Vector2) -> void:
    draw_rect(Rect2(pos+Vector2(4,5),Vector2(52,26)),Color("#805638"))
    draw_rect(Rect2(pos+Vector2(9,0),Vector2(42,7)),Color("#a97a4a"))
    draw_circle(pos+Vector2(15,35),7,Color("#4b382b"))
    draw_circle(pos+Vector2(47,35),7,Color("#4b382b"))
    draw_line(pos+Vector2(55,15),pos+Vector2(76,31),Color("#6d4a30"),4.0)

func _draw_pot(pos: Vector2, flower: Color) -> void:
    draw_rect(Rect2(pos,Vector2(16,12)),Color("#9a6547"))
    draw_rect(Rect2(pos+Vector2(2,-7),Vector2(12,8)),flower)
    draw_rect(Rect2(pos+Vector2(7,-12),Vector2(3,8)),Color("#57884b"))

func _draw_rock_cluster(pos: Vector2, scale: float) -> void:
    # Layered angular boulders with chipped highlights and moss along the shaded edge.
    var s := scale
    draw_rect(Rect2(pos+Vector2(4,38)*s,Vector2(88,12)*s),Color(0.06,0.09,0.07,0.24))
    draw_colored_polygon(PackedVector2Array([
        pos+Vector2(2,30)*s,pos+Vector2(12,13)*s,pos+Vector2(31,5)*s,
        pos+Vector2(48,12)*s,pos+Vector2(58,29)*s,pos+Vector2(49,43)*s,
        pos+Vector2(12,43)*s
    ]),Color("#565e58"))
    draw_colored_polygon(PackedVector2Array([
        pos+Vector2(20,27)*s,pos+Vector2(27,10)*s,pos+Vector2(43,13)*s,
        pos+Vector2(51,29)*s,pos+Vector2(43,37)*s,pos+Vector2(19,37)*s
    ]),Color("#85877a"))
    draw_rect(Rect2(pos+Vector2(27,13)*s,Vector2(14,4)*s),Color("#b1ad96"))
    draw_rect(Rect2(pos+Vector2(8,31)*s,Vector2(15,4)*s),Color("#6e7766"))
    draw_rect(Rect2(pos+Vector2(35,38)*s,Vector2(25,4)*s),Color("#496c46"))
    draw_rect(Rect2(pos+Vector2(57,30)*s,Vector2(13,5)*s),Color("#5a7c49"))

func _draw_moss_patch(pos: Vector2, scale: float) -> void:
    # Irregular low moss and grass tufts blend into the forest floor.
    var s := scale
    draw_colored_polygon(PackedVector2Array([
        pos+Vector2(0,14)*s,pos+Vector2(13,5)*s,pos+Vector2(31,8)*s,
        pos+Vector2(46,2)*s,pos+Vector2(63,13)*s,pos+Vector2(51,23)*s,
        pos+Vector2(17,25)*s
    ]),Color("#456c45",0.76))
    for i in range(5):
        var x := float(i)*11.0
        draw_line(pos+Vector2(x+8,15)*s,pos+Vector2(x+4,5+(i%2)*3)*s,Color("#91aa60"),2.0)
        draw_rect(Rect2(pos+Vector2(x+10,16)*s,Vector2(4,3)*s),Color("#a3b96a"))

func _draw_fern(pos: Vector2) -> void:
    # Fan-shaped fern leaves with alternating greens and a visible central stem.
    draw_rect(Rect2(pos+Vector2(10,22),Vector2(28,5)),Color(0.08,0.12,0.08,0.20))
    draw_line(pos+Vector2(23,25),pos+Vector2(23,3),Color("#557b45"),3.0)
    for i in range(4):
        var y := 20.0-float(i)*5.0
        draw_line(pos+Vector2(23,y),pos+Vector2(7,y-7),Color("#477b49"),3.0)
        draw_line(pos+Vector2(23,y),pos+Vector2(39,y-7),Color("#56894c"),3.0)
        draw_rect(Rect2(pos+Vector2(6,y-9),Vector2(7,3)),Color("#83a95d"))
        draw_rect(Rect2(pos+Vector2(34,y-9),Vector2(7,3)),Color("#719d54"))
    draw_rect(Rect2(pos+Vector2(20,1),Vector2(6,5)),Color("#a3b96a"))

func _draw_mushrooms(pos: Vector2) -> void:
    # Tiny mushroom groups add scale and warm accents to shaded clearings.
    draw_rect(Rect2(pos+Vector2(2,20),Vector2(42,5)),Color(0.08,0.12,0.08,0.18))
    draw_rect(Rect2(pos+Vector2(11,10),Vector2(5,12)),Color("#e4d7b4"))
    draw_rect(Rect2(pos+Vector2(7,6),Vector2(13,6)),Color("#b85e54"))
    draw_rect(Rect2(pos+Vector2(9,4),Vector2(9,3)),Color("#d77b70"))
    draw_rect(Rect2(pos+Vector2(29,14),Vector2(4,8)),Color("#e4d7b4"))
    draw_rect(Rect2(pos+Vector2(25,11),Vector2(12,5)),Color("#d5b66e"))
    draw_rect(Rect2(pos+Vector2(28,10),Vector2(6,2)),Color("#f0d48a"))
    draw_rect(Rect2(pos+Vector2(11,7),Vector2(3,2)),Color("#f0d48a"))

func _draw_roots(pos: Vector2, width: float) -> void:
    # Exposed roots radiate from a trunk base without blocking the path silhouette.
    draw_rect(Rect2(pos+Vector2(8,18),Vector2(width-8,5)),Color("#493526"))
    draw_colored_polygon(PackedVector2Array([
        pos+Vector2(5,18),pos+Vector2(0,29),pos+Vector2(18,25),
        pos+Vector2(28,19),pos+Vector2(37,27),pos+Vector2(48,24),
        pos+Vector2(width,18),pos+Vector2(width-5,14)
    ]),Color("#765238"))
    draw_line(pos+Vector2(9,22),pos+Vector2(23,20),Color("#a0784e"),2.0)
    draw_line(pos+Vector2(43,22),pos+Vector2(57,19),Color("#98704a"),2.0)
    draw_rect(Rect2(pos+Vector2(16,25),Vector2(9,3)),Color("#5b7544"))

func _draw_pond(pos: Vector2, size: Vector2) -> void:
    # Irregular stepped shoreline, shallow rim and layered water highlights.
    _draw_ellipse(pos+Vector2(7,9),size+Vector2(16,12),Color("#536f4b"))
    _draw_ellipse(pos+Vector2(3,5),size+Vector2(8,6),Color("#8b8b62"))
    _draw_ellipse(pos,size,Color("#477f91"))
    _draw_ellipse(pos+Vector2(12,7),size*Vector2(0.72,0.62),Color("#528fa0"))
    _draw_ellipse(pos+Vector2(20,13),size*Vector2(0.42,0.30),Color("#609eaa"))
    # Pixel-like ripples and reflected sky.
    draw_rect(Rect2(pos+Vector2(size.x*0.18,size.y*0.28),Vector2(27,4)),Color("#b2d8ca"))
    draw_rect(Rect2(pos+Vector2(size.x*0.52,size.y*0.43),Vector2(18,3)),Color("#a8d0c4"))
    draw_rect(Rect2(pos+Vector2(size.x*0.34,size.y*0.68),Vector2(12,3)),Color("#3f788b"))
    # Pebbles and damp earth break up the shoreline into natural stepped clusters.
    for i in range(10):
        var angle := float(i) * TAU / 10.0
        var rim := pos + Vector2(cos(angle)*size.x*0.48,sin(angle)*size.y*0.46)
        if i % 2 == 0:
            draw_rect(Rect2(rim,Vector2(7,4)),Color("#777d66"))
            draw_rect(Rect2(rim+Vector2(1,-2),Vector2(4,2)),Color("#b0a487"))
        else:
            draw_rect(Rect2(rim,Vector2(5,3)),Color("#6f8058"))
    # Reeds at the edge, never across the water centre.
    for reed in [Vector2(-4,size.y*0.35),Vector2(size.x-8,size.y*0.56),Vector2(size.x*0.22,size.y-5)]:
        draw_line(pos+reed,pos+reed+Vector2(-2,-13),Color("#66884d"),3.0)
        draw_rect(Rect2(pos+reed+Vector2(-4,-15),Vector2(4,3)),Color("#b59a58"))

func _draw_ellipse(center: Vector2, size: Vector2, color: Color) -> void:
    draw_colored_polygon(PackedVector2Array([
        center+Vector2(-size.x*0.5,0),center+Vector2(-size.x*0.35,-size.y*0.35),
        center+Vector2(0,-size.y*0.5),center+Vector2(size.x*0.35,-size.y*0.35),
        center+Vector2(size.x*0.5,0),center+Vector2(size.x*0.35,size.y*0.35),
        center+Vector2(0,size.y*0.5),center+Vector2(-size.x*0.35,size.y*0.35)
    ]),color)

func _draw_bridge(pos: Vector2, width: float) -> void:
    # Narrow timber footbridge over the pond edge, built from distinct pixel planks.
    draw_rect(Rect2(pos+Vector2(0,20),Vector2(width,12)),Color(0.08,0.12,0.08,0.30))
    draw_rect(Rect2(pos+Vector2(0,7),Vector2(width,25)),Color("#493526"))
    draw_rect(Rect2(pos+Vector2(4,5),Vector2(width-8,22)),Color("#a77a4b"))
    draw_rect(Rect2(pos+Vector2(4,5),Vector2(width-8,4)),Color("#c09159"))
    for i in range(7):
        var x := pos.x + 7.0 + float(i) * (width-18.0) / 6.0
        draw_rect(Rect2(x,pos.y+9,4,15),Color("#795237"))
        draw_rect(Rect2(x+1,pos.y+10,1,11),Color("#bd9059"))
    # Low side rails and square posts.
    draw_rect(Rect2(pos+Vector2(0,2),Vector2(width,4)),Color("#68472f"))
    draw_rect(Rect2(pos+Vector2(0,25),Vector2(width,4)),Color("#68472f"))
    for x in [0.0,width-6.0]:
        draw_rect(Rect2(pos+Vector2(x,0),Vector2(6,31)),Color("#543a2a"))
        draw_rect(Rect2(pos+Vector2(x+1,1),Vector2(3,5)),Color("#c09159"))

func _draw_fallen_log(pos: Vector2, width: float) -> void:
    # Broken bark silhouette, cut ends and moss pixels.
    draw_rect(Rect2(pos+Vector2(4,12),Vector2(width-2,5)),Color(0.08,0.12,0.08,0.25))
    draw_rect(Rect2(pos+Vector2(2,3),Vector2(width-4,13)),Color("#493526"))
    draw_rect(Rect2(pos+Vector2(7,0),Vector2(width-14,13)),Color("#765238"))
    draw_rect(Rect2(pos+Vector2(11,2),Vector2(width-22,4)),Color("#98704a"))
    draw_rect(Rect2(pos+Vector2(3,5),Vector2(8,9)),Color("#b18a5c"))
    draw_rect(Rect2(pos+Vector2(width-11,5),Vector2(8,9)),Color("#b18a5c"))
    draw_rect(Rect2(pos+Vector2(22,8),Vector2(19,2)),Color("#5c7544"))
    draw_rect(Rect2(pos+Vector2(width*0.58,1),Vector2(13,3)),Color("#66834a"))
    for mark in [Vector2(35,5),Vector2(width*0.72,7)]:
        draw_rect(Rect2(pos+mark,Vector2(8,2)),Color("#563b2b"))

func _draw_notice_board(pos: Vector2) -> void:
    draw_rect(Rect2(pos+Vector2(0,7),Vector2(5,58)),Color("#60432e"))
    draw_rect(Rect2(pos+Vector2(48,7),Vector2(5,58)),Color("#60432e"))
    draw_rect(Rect2(pos,Vector2(54,36)),Color("#65432e"))
    draw_rect(Rect2(pos+Vector2(5,5),Vector2(44,25)),Color("#d8c18a"))
    draw_rect(Rect2(pos+Vector2(10,10),Vector2(34,3)),Color("#79513a"))
    draw_rect(Rect2(pos+Vector2(10,17),Vector2(27,3)),Color("#79513a"))

func _draw_bench(pos: Vector2) -> void:
    draw_rect(Rect2(pos+Vector2(5,5),Vector2(58,9)),Color("#9a7046"))
    draw_rect(Rect2(pos+Vector2(5,16),Vector2(58,7)),Color("#765237"))
    draw_rect(Rect2(pos+Vector2(11,23),Vector2(5,18)),Color("#59402d"))
    draw_rect(Rect2(pos+Vector2(51,23),Vector2(5,18)),Color("#59402d"))

func _draw_well(pos: Vector2) -> void:
    draw_rect(Rect2(pos,Vector2(58,42)),Color("#817d70"))
    draw_rect(Rect2(pos+Vector2(7,8),Vector2(44,26)),Color("#477e91"))
    draw_rect(Rect2(pos+Vector2(5,-8),Vector2(48,8)),Color("#63472f"))

func _draw_stall(pos: Vector2) -> void:
    draw_rect(Rect2(pos,Vector2(72,48)),Color("#805438"))
    draw_rect(Rect2(pos+Vector2(-5,-8),Vector2(82,14)),Color("#a94e43"))
    draw_rect(Rect2(pos+Vector2(8,15),Vector2(56,8)),Color("#d5bd79"))

func _draw_flowers(pos: Vector2) -> void:
    # Small readable flower clump: stems, leaves and varied blossoms.
    for i in range(5):
        var p := pos + Vector2((i%3)*9,(i/3)*10)
        var petal: Color = [Color("#e7c56e"),Color("#d77b79"),Color("#a9c5d0"),Color("#d8c4e7"),Color("#f0d7a1")][i]
        draw_line(p+Vector2(3,7),p+Vector2(3,14),Color("#547d49"),2.0)
        draw_rect(Rect2(p+Vector2(-2,10),Vector2(5,2)),Color("#719652"))
        draw_rect(Rect2(p+Vector2(1,1),Vector2(5,5)),petal)
        draw_rect(Rect2(p+Vector2(3,3),Vector2(2,2)),Color("#72543a"))

func _draw_people() -> void:
    var list := npcs if zone == "village" else (ruins_npcs if zone == "ruins" else forest_npcs)
    for i in range(list.size()):
        var npc: Dictionary = list[i]
        # Distinct silhouettes and clothing details make villagers readable at a glance.
        var phase := world_time*1.35 + float(i)*1.7
        var patrol := Vector2.ZERO
        var bob := absf(sin(phase*2.0))*1.5
        match npc.kind:
            "merchant":
                patrol = Vector2(sin(phase*0.42)*18.0, cos(phase*0.42)*3.0)
            "guard":
                patrol = Vector2(0.0, sin(phase*0.55)*13.0)
            "farmer":
                patrol = Vector2(sin(phase*0.32)*11.0, absf(sin(phase*1.7))*2.0)
                bob += absf(sin(phase*1.7))*2.0
            "child":
                patrol = Vector2(sin(phase*0.7)*24.0, cos(phase*0.9)*11.0)
                bob += absf(sin(phase*2.8))*2.0
            "flower":
                patrol = Vector2(sin(phase*0.5)*12.0, cos(phase*0.6)*8.0)
            "eira":
                patrol = Vector2(sin(phase*0.28)*9.0, cos(phase*0.38)*5.0)
            "guide", "scout":
                patrol = Vector2(sin(phase*0.38)*17.0, cos(phase*0.3)*7.0)
            "hermit":
                patrol = Vector2(sin(phase*0.2)*5.0, cos(phase*0.25)*3.0)
        var p: Vector2 = _npc_safe_position(npc.pos, patrol, i, list)
        var tint := Color("#5c8275")
        match npc.kind:
            "mayor": tint = Color("#557f76")
            "merchant": tint = Color("#8a6240")
            "eira": tint = Color("#8a789c")
            "farmer": tint = Color("#a57c4d")
            "flower": tint = Color("#d18a9a")
            "child": tint = Color("#7193b0")
            "guard": tint = Color("#657b88")
            "guide": tint = Color("#7e8754")
            "scout": tint = Color("#617b58")
            "hermit": tint = Color("#92704e")
            "guardian": tint = Color("#9b9b83")
        draw_rect(Rect2(p+Vector2(4,27),Vector2(24,6)),Color("#26352b",0.38))
        # Legs and boots remain visible below the tunic.
        draw_rect(Rect2(p+Vector2(9,27+bob),Vector2(7,8)),Color("#514033"))
        draw_rect(Rect2(p+Vector2(19,27+bob),Vector2(7,8)),Color("#514033"))
        draw_rect(Rect2(p+Vector2(7,10+bob),Vector2(20,19)),tint.darkened(0.08))
        draw_rect(Rect2(p+Vector2(9,11+bob),Vector2(16,14)),tint)
        draw_rect(Rect2(p+Vector2(10,bob),Vector2(14,14)),Color("#e7bd98"))
        draw_rect(Rect2(p+Vector2(8,-1+bob),Vector2(17,6)),Color("#543d31"))
        # Job-specific clothing and props.
        match npc.kind:
            "mayor":
                draw_rect(Rect2(p+Vector2(8,15+bob),Vector2(18,4)),Color("#d6bd79"))
                draw_rect(Rect2(p+Vector2(13,-3+bob),Vector2(8,3)),Color("#d6bd79"))
            "merchant":
                draw_rect(Rect2(p+Vector2(7,8+bob),Vector2(21,5)),Color("#c79b57"))
                draw_rect(Rect2(p+Vector2(23,16+bob),Vector2(8,10)),Color("#684b32"))
            "eira":
                draw_rect(Rect2(p+Vector2(7,8+bob),Vector2(4,20)),Color("#d8c6e8"))
                draw_rect(Rect2(p+Vector2(22,8+bob),Vector2(4,20)),Color("#d8c6e8"))
                draw_rect(Rect2(p+Vector2(12,-4+bob),Vector2(10,4)),Color("#b9a2d0"))
            "farmer":
                draw_rect(Rect2(p+Vector2(7,13+bob),Vector2(21,5)),Color("#d2b77a"))
                draw_rect(Rect2(p+Vector2(6,-4+bob),Vector2(20,5)),Color("#a77a43"))
                draw_rect(Rect2(p+Vector2(13,-7+bob),Vector2(8,4)),Color("#a77a43"))
            "flower":
                draw_rect(Rect2(p+Vector2(7,9+bob),Vector2(20,4)),Color("#e9c2c0"))
                draw_rect(Rect2(p+Vector2(12,-4+bob),Vector2(10,4)),Color("#d18a9a"))
                draw_rect(Rect2(p+Vector2(27,8+bob),Vector2(5,5)),Color("#e7c56e"))
            "child":
                draw_rect(Rect2(p+Vector2(11,14+bob),Vector2(12,4)),Color("#e6d18b"))
                draw_rect(Rect2(p+Vector2(12,-3+bob),Vector2(10,4)),Color("#8b674b"))
            "guard":
                draw_rect(Rect2(p+Vector2(7,10+bob),Vector2(21,5)),Color("#9aa9ad"))
                draw_rect(Rect2(p+Vector2(9,-5+bob),Vector2(16,6)),Color("#647b88"))
                draw_rect(Rect2(p+Vector2(14,13+bob),Vector2(7,7)),Color("#c3b77f"))
            "guide", "scout":
                draw_rect(Rect2(p+Vector2(8,12+bob),Vector2(18,4)),Color("#c5b27a"))
                draw_rect(Rect2(p+Vector2(23,18+bob),Vector2(5,9)),Color("#6a5137"))
            "guardian":
                draw_rect(Rect2(p+Vector2(6,8+bob),Vector2(22,18)),Color("#9a9b88"))
                draw_rect(Rect2(p+Vector2(10,-5+bob),Vector2(14,8)),Color("#b9b69a"))
                draw_rect(Rect2(p+Vector2(12,15+bob),Vector2(12,4)),Color("#d5c68b"))
            "hermit":
                draw_rect(Rect2(p+Vector2(6,7+bob),Vector2(22,6)),Color("#6b5039"))
                draw_rect(Rect2(p+Vector2(9,-4+bob),Vector2(18,6)),Color("#806345"))
        # Tiny eyes and a highlight keep faces readable at the game's scale.
        draw_rect(Rect2(p+Vector2(13,6+bob),Vector2(2,2)),Color("#49362d"))
        draw_rect(Rect2(p+Vector2(21,6+bob),Vector2(2,2)),Color("#49362d"))
        draw_string(ThemeDB.fallback_font,p+Vector2(-7,-10),npc.name,HORIZONTAL_ALIGNMENT_LEFT,80,10,Color("#fff1cc"))

func _npc_safe_position(origin: Vector2, offset: Vector2, npc_index: int, residents: Array) -> Vector2:
    var world_px := Vector2(WORLD_SIZE * TILE) if zone == "village" else (Vector2(RUINS_SIZE * TILE) if zone == "ruins" else Vector2(FOREST_SIZE * TILE))
    var candidate := origin + offset
    candidate.x = clampf(candidate.x, 24.0, world_px.x - 48.0)
    candidate.y = clampf(candidate.y, 24.0, world_px.y - 52.0)

    # Keep villagers out of building footprints, garden fences and major trunks.
    var obstacles: Array[Rect2] = []
    if zone == "village":
        obstacles = [
            Rect2(18, 8, 190, 150), Rect2(465, 10, 185, 150),
            Rect2(820, 250, 130, 110), Rect2(1030, 520, 130, 110),
            Rect2(70, 650, 150, 125), Rect2(1030, 70, 150, 125),
            Rect2(760, 365, 145, 82)
        ]
    else:
        obstacles = [
            Rect2(0, 0, 100, 100)
        ]
    var body := Rect2(candidate + Vector2(8, 8), Vector2(22, 25))
    for obstacle in obstacles:
        if body.intersects(obstacle):
            return origin
    # Avoid crowding another resident; their home positions act as soft reservations.
    for j in range(residents.size()):
        if j == npc_index:
            continue
        var other: Dictionary = residents[j]
        if candidate.distance_to(other.pos) < 31.0:
            return origin
    return candidate

func _draw_arden() -> void:
    # Four-step walk cycle: opposite arm/leg phases, fixed 48x64 canvas.
    # The animation advances only while movement succeeds; idle uses the neutral pose.
    var p := player_pos
    var sprite: Texture2D = ARDEN_OVERWORLD_TEXTURE
    if player_moving:
        var frame := int(floor(world_time * 8.0)) % ARDEN_WALK_TEXTURES.size()
        sprite = ARDEN_WALK_TEXTURES[frame]
    draw_texture_rect(sprite, Rect2(p + Vector2(-8, -29), Vector2(48, 64)), false)

func _draw_hud(view: Vector2) -> void:
    draw_rect(Rect2(12,12,300,76),Color("#17231e",0.88))
    draw_string(ThemeDB.fallback_font,Vector2(26,34),"АРДЕН  ·  Уровень %d" % arden_level,HORIZONTAL_ALIGNMENT_LEFT,280,16,Color("#f4e5bf"))
    draw_string(ThemeDB.fallback_font,Vector2(26,56),"Здоровье %d/%d   Дух %d/%d" % [hp,max_hp,spirit,10],HORIZONTAL_ALIGNMENT_LEFT,280,13,Color("#e8d8b2"))
    draw_string(ThemeDB.fallback_font,Vector2(26,77),"Золото %d   Зелья %d" % [gold,potions],HORIZONTAL_ALIGNMENT_LEFT,280,12,Color("#e8d8b2"))
    draw_rect(Rect2(12,view.y-48,view.x-24,36),Color("#17231e",0.78))
    draw_string(ThemeDB.fallback_font,Vector2(24,view.y-25),message,HORIZONTAL_ALIGNMENT_LEFT,view.x-48,14,Color("#f4e5bf"))
    var zone_label := "ЛУННЫЙ РУЧЕЙ" if zone == "village" else ("СЕВЕРНЫЕ РУИНЫ" if zone == "ruins" else "ШЕПЧУЩИЙ ЛЕС")
    draw_string(ThemeDB.fallback_font,Vector2(view.x-270,30),zone_label,HORIZONTAL_ALIGNMENT_RIGHT,250,14,Color("#f4e5bf"))

func _draw_touch_controls(view: Vector2) -> void:
    var joy := Vector2(112, view.y - 132)
    draw_circle(joy, 76, Color(0.06, 0.09, 0.08, 0.34))
    draw_arc(joy, 76, 0.0, TAU, 48, Color(0.85, 0.88, 0.78, 0.48), 3.0)
    var knob := joy + touch_vector * 48.0
    draw_circle(knob, 29, Color(0.78, 0.82, 0.72, 0.50))
    draw_arc(knob, 29, 0.0, TAU, 32, Color(1, 1, 1, 0.42), 2.0)

    var base := Vector2(view.x - 118, view.y - 130)
    _draw_touch_button(base, "E", Color("#d4a84e"), 48)
    _draw_touch_button(base + Vector2(-105, 50), "З", Color("#5b91a6"), 37)
    _draw_touch_button(base + Vector2(-10, -105), "Щ", Color("#718c70"), 37)
    _draw_touch_button(base + Vector2(-112, -45), "С", Color("#a66a59"), 34)
    _draw_touch_button(base + Vector2(-112, -105), "Ш", Color("#9a6aa0"), 34)

func _draw_touch_button(center: Vector2, label: String, tint: Color, radius: float) -> void:
    draw_circle(center, radius, Color(0.05, 0.07, 0.06, 0.48))
    draw_circle(center, radius - 5, Color(tint.r, tint.g, tint.b, 0.72))
    draw_arc(center, radius - 5, 0.0, TAU, 32, Color(1, 1, 1, 0.55), 2.0)
    draw_string(ThemeDB.fallback_font, center + Vector2(-radius + 8, 7), label,
        HORIZONTAL_ALIGNMENT_CENTER, radius * 2 - 16, 18, Color("#fff3d4"))

func _draw_dialog(view: Vector2) -> void:
    draw_rect(Rect2(80,view.y-190,view.x-160,140),Color("#17231e",0.96))
    draw_string(ThemeDB.fallback_font,Vector2(104,view.y-150),dialog_text,HORIZONTAL_ALIGNMENT_LEFT,view.x-210,17,Color("#f4e5bf"))
    draw_string(ThemeDB.fallback_font,Vector2(view.x-220,view.y-68),"E / Enter — продолжить",HORIZONTAL_ALIGNMENT_RIGHT,180,12,Color("#d5bd79"))

func _draw_battle(view: Vector2) -> void:
    draw_rect(Rect2(0,0,view.x,view.y),Color("#111b1c",0.98))
    draw_rect(Rect2(0,view.y*0.48,view.x,view.y*0.52),Color("#304b3b"))
    var pulse := sin(world_time * 2.2) * 2.0
    var arden_x := view.x * 0.36
    var arden_y := view.y * 0.50
    var lunge := 0.0
    if battle_anim_time > 0.0 and battle_anim_kind in ["hit","heavy","combo"]:
        lunge = 26.0 * (1.0 - battle_anim_time / (0.9 if battle_anim_kind == "combo" else (0.62 if battle_anim_kind == "heavy" else 0.42)))
    draw_circle(Vector2(arden_x+44-lunge,arden_y+108),13.0,Color("#202c2a",0.58))
    # Four-frame pixel-art attack pose cycle. The body remains anchored to one fixed canvas.
    var arden_frame := 0
    if battle_anim_time > 0.0 and battle_anim_kind in ["hit","heavy","combo"]:
        var anim_duration := 0.9 if battle_anim_kind == "combo" else (0.62 if battle_anim_kind == "heavy" else 0.42)
        var anim_progress := 1.0 - clampf(battle_anim_time / anim_duration,0.0,1.0)
        if battle_anim_kind == "combo":
            # Jab left, jab right, uppercut, spinning kick.
            var combo_frames := [1,2,4,5]
            arden_frame = combo_frames[mini(3,int(anim_progress * 4.0))]
        elif battle_anim_kind == "heavy":
            arden_frame = 4 if anim_progress < 0.72 else 0
        else:
            arden_frame = 1 if anim_progress < 0.5 else 0
    draw_texture_rect(ARDEN_BATTLE_TEXTURES[arden_frame],Rect2(arden_x-lunge,arden_y,88,112),false)
    # Subtle cloak flutter while waiting; brief fist-clap every five seconds.
    if battle_anim_time <= 0.0:
        var cloak_sway := sin(world_time * 1.7) * 2.0
        draw_rect(Rect2(arden_x+9+cloak_sway,arden_y+69,5,13),Color("#6c8098"))
        draw_rect(Rect2(arden_x+74-cloak_sway,arden_y+69,5,13),Color("#6c8098"))
        if fposmod(battle_idle_time,5.0) < 0.32:
            draw_rect(Rect2(arden_x+28,arden_y+65,12,9),Color("#ead6b4"))
            draw_rect(Rect2(arden_x+48,arden_y+65,12,9),Color("#ead6b4"))
            draw_rect(Rect2(arden_x+39,arden_y+66,10,7),Color("#b28d68"))
    if battle_anim_time > 0.0 and battle_anim_kind in ["hit","heavy","combo"]:
        var fist_x := arden_x + 80.0 - lunge
        var fist_y := arden_y + 70.0
        draw_rect(Rect2(fist_x,fist_y,20,16),Color("#ead6b4"))
        draw_rect(Rect2(fist_x+3,fist_y+4,15,3),Color("#b28d68"))
        if battle_anim_kind == "combo":
            draw_circle(Vector2(view.x*0.61,view.y*0.56),18.0,Color("#f4d36c",0.45))
            draw_circle(Vector2(view.x*0.64,view.y*0.52),11.0,Color("#fff0b0",0.65))
    var slime_x := view.x * 0.67
    var slime_y := view.y * 0.53
    var enemy_bob := sin(world_time * 2.8) * 2.0
    var slime_scale := 1.0 + pulse * 0.012
    var enemy_lunge := 0.0
    if enemy_charge:
        slime_scale += 0.13
        enemy_lunge = -7.0 + sin(world_time * 12.0) * 3.0
    if battle_anim_time > 0.0 and battle_anim_kind == "enemy_blast":
        slime_scale += 0.18
        enemy_lunge = -24.0
    slime_y += enemy_bob
    var slime_size := Vector2(100,60) * slime_scale
    if enemy_kind == "slime":
        draw_rect(Rect2(slime_x+enemy_lunge,slime_y+60-slime_size.y,slime_size.x,slime_size.y),Color("#d8cf42"))
        draw_rect(Rect2(slime_x+30+enemy_lunge,slime_y+5,10,10),Color("#17231e"))
        draw_rect(Rect2(slime_x+68+enemy_lunge,slime_y+5,10,10),Color("#17231e"))
        draw_rect(Rect2(slime_x+24+enemy_lunge,slime_y+30,52,5),Color("#9a8d31"))
    elif enemy_kind == "beetle":
        draw_rect(Rect2(slime_x+8+enemy_lunge,slime_y+12,84,48),Color("#426b43"))
        draw_rect(Rect2(slime_x+17+enemy_lunge,slime_y+4,66,48),Color("#628b4d"))
        draw_rect(Rect2(slime_x+27,slime_y+17,10,9),Color("#f0d47a"))
        draw_rect(Rect2(slime_x+64,slime_y+17,10,9),Color("#f0d47a"))
        draw_rect(Rect2(slime_x+3,slime_y+43,22,8),Color("#344c36"))
        draw_rect(Rect2(slime_x+75,slime_y+43,22,8),Color("#344c36"))
        draw_line(Vector2(slime_x+31,slime_y+7),Vector2(slime_x+50,slime_y-5),Color("#b0c477"),4.0)
        draw_line(Vector2(slime_x+69,slime_y+7),Vector2(slime_x+52,slime_y-5),Color("#b0c477"),4.0)
    elif enemy_kind == "guardian":
        # Страж Печати: one fixed silhouette and stable stone anatomy.
        # Only the right arm changes pose while charging and during the slam.
        var guardian_x := slime_x - 24.0 + enemy_lunge
        var guardian_y := slime_y - 58.0
        var guardian_raise := 0.0
        var guardian_slam := battle_anim_time > 0.0 and battle_anim_kind == "enemy_blast"
        if enemy_charge:
            guardian_raise = 18.0 + sin(world_time * 8.0) * 2.0
        elif guardian_slam:
            guardian_raise = -12.0
        # Ground shadow and two planted stone feet.
        draw_colored_polygon(PackedVector2Array([Vector2(guardian_x+12,guardian_y+145),Vector2(guardian_x+28,guardian_y+137),Vector2(guardian_x+122,guardian_y+137),Vector2(guardian_x+138,guardian_y+145),Vector2(guardian_x+122,guardian_y+153),Vector2(guardian_x+28,guardian_y+153)]),Color("#17211d",0.58))
        draw_rect(Rect2(guardian_x+39,guardian_y+111,31,29),Color("#4d4a4b"))
        draw_rect(Rect2(guardian_x+84,guardian_y+111,31,29),Color("#4d4a4b"))
        draw_rect(Rect2(guardian_x+35,guardian_y+128,38,13),Color("#81796d"))
        draw_rect(Rect2(guardian_x+81,guardian_y+128,38,13),Color("#81796d"))
        draw_rect(Rect2(guardian_x+42,guardian_y+113,25,5),Color("#b2a18a"))
        draw_rect(Rect2(guardian_x+88,guardian_y+113,25,5),Color("#b2a18a"))
        # Torso is a fixed broad silhouette; layered plates keep the same proportions in every pose.
        draw_rect(Rect2(guardian_x+35,guardian_y+48,84,70),Color("#514d4d"))
        draw_rect(Rect2(guardian_x+39,guardian_y+44,76,68),Color("#81786c"))
        draw_rect(Rect2(guardian_x+46,guardian_y+52,62,54),Color("#a49a85"))
        draw_rect(Rect2(guardian_x+48,guardian_y+58,25,18),Color("#bcb09a"))
        draw_rect(Rect2(guardian_x+80,guardian_y+57,23,17),Color("#6b655f"))
        draw_rect(Rect2(guardian_x+49,guardian_y+84,54,23),Color("#625c57"))
        # Chest seal remains centered and identical in every frame.
        draw_rect(Rect2(guardian_x+70,guardian_y+75,16,16),Color("#d58a32"))
        draw_rect(Rect2(guardian_x+73,guardian_y+78,10,10),Color("#ffcf62"))
        draw_rect(Rect2(guardian_x+76,guardian_y+80,4,6),Color("#fff0a6"))
        # Head and hood: fixed mask, eye spacing and moss placement.
        draw_rect(Rect2(guardian_x+53,guardian_y+15,49,42),Color("#514c4b"))
        draw_rect(Rect2(guardian_x+58,guardian_y+12,39,39),Color("#a69b87"))
        draw_rect(Rect2(guardian_x+63,guardian_y+20,29,25),Color("#272a29"))
        draw_rect(Rect2(guardian_x+66,guardian_y+29,8,6),Color("#ffbd4f"))
        draw_rect(Rect2(guardian_x+81,guardian_y+29,8,6),Color("#ffbd4f"))
        draw_rect(Rect2(guardian_x+67,guardian_y+30,4,3),Color("#fff0a6"))
        draw_rect(Rect2(guardian_x+82,guardian_y+30,4,3),Color("#fff0a6"))
        draw_rect(Rect2(guardian_x+57,guardian_y+10,11,7),Color("#d1c09b"))
        draw_rect(Rect2(guardian_x+82,guardian_y+9,12,8),Color("#c6b28d"))
        # Moss tufts are anchored to the same shoulder and crown positions.
        draw_rect(Rect2(guardian_x+43,guardian_y+18,18,7),Color("#6f8b42"))
        draw_rect(Rect2(guardian_x+47,guardian_y+12,15,8),Color("#91a94d"))
        draw_rect(Rect2(guardian_x+92,guardian_y+17,13,6),Color("#6f8b42"))
        draw_rect(Rect2(guardian_x+99,guardian_y+13,9,7),Color("#91a94d"))
        # Left arm stays planted; right arm pivots around a fixed shoulder socket.
        draw_rect(Rect2(guardian_x+12,guardian_y+57,35,48),Color("#514d4d"))
        draw_rect(Rect2(guardian_x+16,guardian_y+53,31,43),Color("#958a79"))
        draw_rect(Rect2(guardian_x+18,guardian_y+60,22,25),Color("#b3a58e"))
        var right_arm_y := guardian_y + 52.0 - guardian_raise
        draw_rect(Rect2(guardian_x+103, right_arm_y, 34, 48),Color("#514d4d"))
        draw_rect(Rect2(guardian_x+106, right_arm_y-4, 30, 43),Color("#938777"))
        draw_rect(Rect2(guardian_x+110, right_arm_y+4, 21, 25),Color("#b6a58d"))
        draw_rect(Rect2(guardian_x+112, right_arm_y+26, 22, 18),Color("#756b60"))
        # Small cracks and stone facets add readable pixel detail without changing the model.
        draw_line(Vector2(guardian_x+48,guardian_y+94),Vector2(guardian_x+56,guardian_y+101),Color("#d0bd9b"),2.0)
        draw_line(Vector2(guardian_x+100,guardian_y+93),Vector2(guardian_x+106,guardian_y+99),Color("#d0bd9b"),2.0)
        draw_rect(Rect2(guardian_x+31,guardian_y+48,8,6),Color("#6e8742"))
        draw_rect(Rect2(guardian_x+26,guardian_y+54,9,5),Color("#91a94d"))
    else:
        var wisp_y := slime_y + sin(world_time*4.0)*7.0
        draw_colored_polygon(PackedVector2Array([Vector2(slime_x+50,wisp_y-8),Vector2(slime_x+88,wisp_y+25),Vector2(slime_x+72,wisp_y+62),Vector2(slime_x+28,wisp_y+62),Vector2(slime_x+12,wisp_y+25)]),Color("#9b75c6"))
        draw_circle(Vector2(slime_x+38,wisp_y+24),5.0,Color("#f8e9b0"))
        draw_circle(Vector2(slime_x+63,wisp_y+24),5.0,Color("#f8e9b0"))
        draw_rect(Rect2(slime_x+42,wisp_y+42,18,4),Color("#543d70"))
    if battle_flash > 0.0:
        draw_rect(Rect2(slime_x-8,slime_y-8,116,76),Color("#fff1a8",0.32))
    # Impact feedback: expanding shock ring and directional sparks.
    if impact_timer > 0.0:
        var impact_duration := 0.30 if impact_kind == "hit" else (0.42 if impact_kind == "heavy" else 0.58)
        var impact_progress := 1.0 - impact_timer / impact_duration
        var impact_radius := 13.0 + impact_progress * (28.0 if impact_kind == "heavy" else 21.0)
        var impact_center := Vector2(slime_x + 50.0, slime_y + 28.0)
        var impact_alpha := clampf(impact_timer * 3.4, 0.0, 1.0)
        var impact_color := Color("#fff0a6", impact_alpha)
        draw_arc(impact_center, impact_radius, 0.0, TAU, 12, impact_color, 3.0)
        draw_line(impact_center + Vector2(-impact_radius-5,0), impact_center + Vector2(-impact_radius+3,0), impact_color, 3.0)
        draw_line(impact_center + Vector2(impact_radius-3,0), impact_center + Vector2(impact_radius+5,0), impact_color, 3.0)
        draw_line(impact_center + Vector2(0,-impact_radius-5), impact_center + Vector2(0,-impact_radius+3), impact_color, 3.0)
        if impact_kind in ["heavy","combo"]:
            draw_line(impact_center + Vector2(-18,-18), impact_center + Vector2(-29,-29), Color("#f4d36c",impact_alpha), 4.0)
            draw_line(impact_center + Vector2(18,-12), impact_center + Vector2(30,-23), Color("#f4d36c",impact_alpha), 4.0)
            draw_line(impact_center + Vector2(12,18), impact_center + Vector2(23,29), Color("#f4d36c",impact_alpha), 4.0)

    if enemy_charge:
        var charge_pulse := 8.0 + sin(world_time*9.0)*2.0
        if enemy_kind == "beetle":
            draw_arc(Vector2(slime_x+50,slime_y+27),35.0+charge_pulse,0.0,TAU,24,Color("#b8d47a"),3.0)
            draw_rect(Rect2(slime_x+42,slime_y-15,16,7),Color("#e2d99a"))
        elif enemy_kind == "wisp":
            draw_circle(Vector2(slime_x+50,slime_y+25),charge_pulse+9.0,Color("#d6a5ed",0.48))
            draw_circle(Vector2(slime_x+50,slime_y+25),charge_pulse,Color("#f5d7ff",0.75))
        else:
            draw_circle(Vector2(slime_x+50,slime_y-12),charge_pulse,Color("#f1e68b"))
    var py := view.y - 190.0
    draw_rect(Rect2(18,py,view.x-36,172),Color("#17231e",0.96))
    draw_string(ThemeDB.fallback_font,Vector2(34,py+25),
        "АРДЕН  Ур.%d  HP %d/%d  Дух %d/10  Опыт %d/%d" % [arden_level,hp,max_hp,spirit,arden_exp,exp_to_next],
        HORIZONTAL_ALIGNMENT_LEFT,view.x-68,14,Color("#f4e5bf"))
    draw_string(ThemeDB.fallback_font,Vector2(34,py+49),
        "%s  HP %d/%d" % [enemy_name.to_upper(),enemy_hp,enemy_max_hp],
        HORIZONTAL_ALIGNMENT_LEFT,view.x-68,14,Color("#e5d28f"))
    draw_string(ThemeDB.fallback_font,Vector2(34,py+78),battle_log,
        HORIZONTAL_ALIGNMENT_LEFT,view.x-68,13,Color("#e8d8b2"))
    # Readable compact health bars: dark track + proportional fill.
    var bar_width := minf(220.0,view.x*0.34)
    draw_rect(Rect2(34,py+31,bar_width,7),Color("#35443a"))
    draw_rect(Rect2(34,py+31,bar_width*clampf(float(hp)/float(max_hp),0.0,1.0),7),Color("#83b86a"))
    draw_rect(Rect2(34,py+55,bar_width,7),Color("#35443a"))
    draw_rect(Rect2(34,py+55,bar_width*clampf(float(enemy_hp)/float(enemy_max_hp),0.0,1.0),7),Color("#c46a52"))
    if enemy_charge:
        var warning_alpha := 0.72 + sin(world_time*10.0)*0.22
        draw_rect(Rect2(view.x-190,py+12,156,26),Color("#6b342b",warning_alpha))
        draw_string(ThemeDB.fallback_font,Vector2(view.x-180,py+30),"ОПАСНАЯ АТАКА!",HORIZONTAL_ALIGNMENT_LEFT,148,12,Color("#fff0c4"))
    draw_string(ThemeDB.fallback_font,Vector2(34,py+139),
        "E — Удар   1 — Зелье   2 — Защита   3 — Сильный удар   4 — Шквал",
        HORIZONTAL_ALIGNMENT_LEFT,view.x-68,12,Color("#f4e5bf"))
