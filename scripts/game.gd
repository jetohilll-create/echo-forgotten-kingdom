extends Node2D

const ARDEN_WALK_ATLAS_PNG_B64 := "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"
var arden_walk_atlas: Texture2D
const GROUND_SPRITE_ATLAS := preload("res://assets/ground_sprite_atlas.svg")
const GRASS_TILE_TEXTURE := preload("res://assets/grass_tile_prepared.png")
const EXTRACTED_WORLD_SPRITES := preload("res://assets/world_sprites.png")
const TREE_SPRITE_ATLAS := preload("res://assets/tree_sprite_atlas.svg")
const WORLD_OBJECT_ATLAS := preload("res://assets/world_object_sprite_atlas.svg")
const ENEMY_SPRITE_ATLAS := preload("res://assets/enemy_sprite_atlas.svg")
const NPC_SPRITE_ATLAS := preload("res://assets/npc_sprite_atlas.svg")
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

func _draw_extracted_sprite(cell: int, pos: Vector2, size: Vector2) -> void:
    var source := Rect2((cell % 4) * 48, int(cell / 4) * 48, 48, 48)
    draw_texture_rect_region(EXTRACTED_WORLD_SPRITES, Rect2(pos, size), source, Color.WHITE, false)

func _draw_world_sprite(cell: int, pos: Vector2, size: Vector2, tint: Color = Color.WHITE) -> void:
    var source := Rect2((cell % 8) * 128, int(cell / 8) * 128, 128, 128)
    draw_texture_rect_region(WORLD_OBJECT_ATLAS, Rect2(pos, size), source, tint, false)

func _draw_ground_sprite(cell: int, pos: Vector2, size: Vector2) -> void:
    # Each cell is a complete authored sprite with transparent edges, not a repeating material texture.
    var source := Rect2((cell % 8) * 128, int(cell / 8) * 128, 128, 128)
    draw_texture_rect_region(GROUND_SPRITE_ATLAS, Rect2(pos, size), source, Color.WHITE, false)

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
    var arden_image := Image.new()
    var arden_error := arden_image.load_png_from_buffer(Marshalls.base64_to_raw(ARDEN_WALK_ATLAS_PNG_B64))
    if arden_error == OK:
        arden_walk_atlas = ImageTexture.create_from_image(arden_image)
    else:
        push_error("Could not load embedded approved Arden sprite atlas: %s" % arden_error)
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
    # Slightly elevated three-quarter world camera: compress world depth while
    # keeping sprites crisp and the HUD at native screen scale.
    const WORLD_DEPTH_SCALE := 0.86
    var world := Vector2(WORLD_SIZE*TILE) if zone == "village" else (Vector2(RUINS_SIZE*TILE) if zone == "ruins" else Vector2(FOREST_SIZE*TILE))
    var scaled_view := Vector2(view.x, view.y / WORLD_DEPTH_SCALE)
    var camera := Vector2(
        clamp(player_pos.x - scaled_view.x/2, 0.0, maxf(0.0, world.x-scaled_view.x)),
        clamp(player_pos.y - scaled_view.y/2, 0.0, maxf(0.0, world.y-scaled_view.y))
    )
    draw_set_transform(Vector2(-camera.x, -camera.y * WORLD_DEPTH_SCALE), 0.0, Vector2(1.0, WORLD_DEPTH_SCALE))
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
    # Repeat the prepared 32x32 grass tile at native size across the full world.
    var world_tiles := WORLD_SIZE if zone == "village" else (RUINS_SIZE if zone == "ruins" else FOREST_SIZE)
    var world_size := Vector2(world_tiles * TILE)
    const GRASS_TILE_SIZE := 32
    for y in range(0, int(world_size.y), GRASS_TILE_SIZE):
        for x in range(0, int(world_size.x), GRASS_TILE_SIZE):
            draw_texture_rect(
                GRASS_TILE_TEXTURE,
                Rect2(Vector2(x, y), Vector2(GRASS_TILE_SIZE, GRASS_TILE_SIZE)),
                false
            )

func _draw_village() -> void:
    # A smaller, legible village plan: narrow lanes, compact square and yards.
    _draw_path_poly([
        Vector2(420,0), Vector2(468,0), Vector2(468,330), Vector2(492,360),
        Vector2(492,760), Vector2(444,760), Vector2(444,378), Vector2(420,344)
    ], Color("#b99a70"))
    _draw_path_poly([
        Vector2(0,420), Vector2(1280,420), Vector2(1280,468), Vector2(0,468)
    ], Color("#b99a70"))
    # Market square is a modest widened junction, not a giant empty slab.
    _draw_path_poly([
        Vector2(492,390), Vector2(820,390), Vector2(850,414), Vector2(850,510),
        Vector2(820,534), Vector2(492,510), Vector2(472,486), Vector2(472,414)
    ], Color("#c5a77c"))
    for p in [Vector2(402,370),Vector2(470,370),Vector2(470,520),Vector2(402,520),
        Vector2(820,410),Vector2(820,500)]:
        _draw_stone(p)

    # Houses are set back from the lane and kept fully inside the visible world.
    _draw_house(Vector2(40,45), Color("#8d493d"), Color("#d6b77d"))
    _draw_house(Vector2(565,38), Color("#4d6574"), Color("#c7b17e"))
    _draw_house(Vector2(930,210), Color("#78523c"), Color("#d2b87e"))
    _draw_house(Vector2(1030,610), Color("#6d5948"), Color("#c8b27f"))
    _draw_house(Vector2(55,650), Color("#55734f"), Color("#c9b57f"))

    # Central well, market stall and village notice board.
    _draw_well(Vector2(275,205))
    _draw_stall(Vector2(535,300))
    _draw_notice_board(Vector2(610,555))
    _draw_bench(Vector2(705,555))
    _draw_bench(Vector2(790,555))
    _draw_lamp(Vector2(530,365))
    _draw_lamp(Vector2(865,520))
    _draw_lamp(Vector2(360,555))

    # Trees frame the settlement while leaving roads and house fronts open.
    for p in [Vector2(150,170),Vector2(760,145),Vector2(1135,150),
        Vector2(1135,700),Vector2(95,720),Vector2(850,735),Vector2(285,690)]:
        _draw_tree(p,false)
    for p in [Vector2(250,360),Vector2(380,350),Vector2(900,320),
        Vector2(1080,760),Vector2(610,205),Vector2(970,540),Vector2(180,580)]:
        _draw_flowers(p)
    for p in [Vector2(620,130),Vector2(680,160),Vector2(990,180),
        Vector2(1130,350),Vector2(140,560),Vector2(750,760)]:
        _draw_bush(p)

    # Vegetable beds sit in a fenced yard away from the central walkway.
    _draw_fence_rect(Rect2(900,390,150,92))
    # Vegetable beds are omitted until a prepared sprite is assigned.

    _draw_woodpile(Vector2(1070,300))
    _draw_laundry(Vector2(650,690))
    _draw_cart(Vector2(600,485))
    _draw_pot(Vector2(870,330),Color("#d77b79"))
    _draw_pot(Vector2(960,590),Color("#e7c56e"))
    _draw_fence_rect(Rect2(55,610,155,90))
    _draw_fence_rect(Rect2(1080,570,150,110))
    for p in [Vector2(245,105),Vector2(245,128),Vector2(690,90),
        Vector2(980,275),Vector2(1002,275),Vector2(85,755)]:
        _draw_bush(p)
    _draw_fence_rect(Rect2(235,72,90,54))
    _draw_fence_rect(Rect2(690,185,112,48))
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
    _draw_world_sprite(21, Vector2(150,110), Vector2(190,120))
    _draw_world_sprite(21, Vector2(760,110), Vector2(190,120))
    _draw_world_sprite(21, Vector2(150,590), Vector2(190,120))
    _draw_world_sprite(21, Vector2(760,590), Vector2(190,120))
    _draw_world_sprite(22, Vector2(540,330), Vector2(150,110))
    _draw_world_sprite(22, Vector2(580,360), Vector2(70,50))

func _draw_path_poly(points: Array, base_color: Color) -> void:
    # Build a fine 32px mask from the authored path polygon and choose the
    # matching prepared dirt/grass-edge sprite for each cell.
    if points.size() < 3:
        return
    var min_x := INF
    var min_y := INF
    var max_x := -INF
    var max_y := -INF
    for point in points:
        min_x = minf(min_x, point.x)
        min_y = minf(min_y, point.y)
        max_x = maxf(max_x, point.x)
        max_y = maxf(max_y, point.y)
    const PATH_TILE := 32
    var start_x := int(floor(min_x / PATH_TILE)) * PATH_TILE
    var start_y := int(floor(min_y / PATH_TILE)) * PATH_TILE
    var end_x := int(ceil(max_x / PATH_TILE)) * PATH_TILE
    var end_y := int(ceil(max_y / PATH_TILE)) * PATH_TILE
    var inside := {}
    for y in range(start_y, end_y, PATH_TILE):
        for x in range(start_x, end_x, PATH_TILE):
            var center := Vector2(x + PATH_TILE * 0.5, y + PATH_TILE * 0.5)
            if Geometry2D.is_point_in_polygon(center, points):
                inside[Vector2i(x, y)] = true
    for cell in inside:
        var x: int = cell.x
        var y: int = cell.y
        var top_open := not inside.has(Vector2i(x, y - PATH_TILE))
        var bottom_open := not inside.has(Vector2i(x, y + PATH_TILE))
        var left_open := not inside.has(Vector2i(x - PATH_TILE, y))
        var right_open := not inside.has(Vector2i(x + PATH_TILE, y))
        var sprite := 8
        if (top_open or bottom_open) and (left_open or right_open):
            sprite = 11
        elif top_open or bottom_open:
            sprite = 9
        elif left_open or right_open:
            sprite = 10
        else:
            sprite = 8
        _draw_ground_sprite(sprite, Vector2(x, y), Vector2(PATH_TILE, PATH_TILE))

func _draw_stone(pos: Vector2) -> void:
    _draw_ground_sprite(16, pos, Vector2(36,36))

func _draw_lamp(pos: Vector2) -> void:
    _draw_world_sprite(5, pos, Vector2(32,48))

func _draw_house(pos: Vector2, roof: Color, wall: Color) -> void:
    var sprite := 4
    if roof == Color("#4d6574"): sprite = 5
    elif roof == Color("#55734f"): sprite = 6
    elif roof == Color("#6d5948"): sprite = 5
    _draw_extracted_sprite(sprite, pos, Vector2(150,132))

func _draw_tree(pos: Vector2, dark: bool) -> void:
    var variant := posmod(int(pos.x * 3.0 + pos.y * 5.0), 3)
    _draw_extracted_sprite(variant, pos, Vector2(116,132))

func _draw_bush(pos: Vector2) -> void:
    _draw_ground_sprite(3, pos, Vector2(64,64))

func _draw_fence_rect(area: Rect2) -> void:
    var cols := maxi(1, int(ceil(area.size.x / 128.0)))
    var rows := maxi(1, int(ceil(area.size.y / 128.0)))
    for y in range(rows):
        for x in range(cols):
            _draw_world_sprite(4, area.position + Vector2(x*128,y*128), Vector2(128,128))

func _draw_woodpile(pos: Vector2) -> void:
    _draw_world_sprite(12, pos, Vector2(96,64))

func _draw_laundry(pos: Vector2) -> void:
    _draw_world_sprite(8, pos, Vector2(128,112))

func _draw_cart(pos: Vector2) -> void:
    _draw_world_sprite(7, pos, Vector2(96,96))

func _draw_pot(pos: Vector2, tint: Color = Color.WHITE) -> void:
    _draw_world_sprite(14, pos, Vector2(48,48), tint)

func _draw_rock_cluster(pos: Vector2, scale: float) -> void:
    _draw_world_sprite(19, pos, Vector2(112,96)*scale)

func _draw_moss_patch(pos: Vector2, scale: float) -> void:
    _draw_world_sprite(16, pos, Vector2(96,64)*scale)

func _draw_fern(pos: Vector2) -> void:
    _draw_ground_sprite(32, pos, Vector2(72,72))

func _draw_mushrooms(pos: Vector2) -> void:
    _draw_ground_sprite(34, pos, Vector2(64,64))

func _draw_roots(pos: Vector2, width: float) -> void:
    _draw_world_sprite(23, pos, Vector2(width,64))

func _draw_pond(pos: Vector2, size: Vector2) -> void:
    # Single prepared water sprite, stretched once instead of tiled.
    _draw_ground_sprite(24, pos, size * 2.0)

func _draw_ellipse(center: Vector2, size: Vector2, color: Color) -> void:
    _draw_world_sprite(19, center-size*0.5, size, color)

func _draw_bridge(pos: Vector2, width: float) -> void:
    _draw_world_sprite(20, pos, Vector2(width,64))

func _draw_fallen_log(pos: Vector2, width: float) -> void:
    _draw_world_sprite(12, pos, Vector2(width,48))

func _draw_notice_board(pos: Vector2) -> void:
    _draw_world_sprite(9, pos, Vector2(80,112))

func _draw_bench(pos: Vector2) -> void:
    _draw_world_sprite(11, pos, Vector2(80,64))

func _draw_well(pos: Vector2) -> void:
    _draw_world_sprite(5, pos, Vector2(112,112))

func _draw_stall(pos: Vector2) -> void:
    _draw_world_sprite(6, pos, Vector2(112,112))

func _draw_flowers(pos: Vector2) -> void:
    _draw_ground_sprite(33, pos, Vector2(48,48))

func _draw_people() -> void:
    var list := npcs if zone == "village" else (ruins_npcs if zone == "ruins" else forest_npcs)
    for i in range(list.size()):
        var npc: Dictionary = list[i]
        var phase := world_time * 1.35 + float(i) * 1.7
        var patrol := Vector2.ZERO
        match npc.kind:
            "merchant": patrol = Vector2(sin(phase*0.42)*18.0, cos(phase*0.42)*3.0)
            "guard": patrol = Vector2(0.0, sin(phase*0.55)*13.0)
            "farmer": patrol = Vector2(sin(phase*0.32)*11.0, absf(sin(phase*1.7))*2.0)
            "child": patrol = Vector2(sin(phase*0.7)*24.0, cos(phase*0.9)*11.0)
            "flower": patrol = Vector2(sin(phase*0.5)*12.0, cos(phase*0.6)*8.0)
            "eira": patrol = Vector2(sin(phase*0.28)*9.0, cos(phase*0.38)*5.0)
            "guide", "scout": patrol = Vector2(sin(phase*0.38)*17.0, cos(phase*0.3)*7.0)
            "hermit": patrol = Vector2(sin(phase*0.2)*5.0, cos(phase*0.25)*3.0)
        var p: Vector2 = _npc_safe_position(npc.pos, patrol, i, list)
        var tint := Color.WHITE
        match npc.kind:
            "mayor": tint = Color("#d7c6a2")
            "merchant": tint = Color("#c99a68")
            "eira": tint = Color("#c6a8df")
            "farmer": tint = Color("#c8a16b")
            "flower": tint = Color("#e7b4c0")
            "child": tint = Color("#a8c6e2")
            "guard": tint = Color("#a8b9c5")
            "guide": tint = Color("#b8c18c")
            "scout": tint = Color("#9dbb91")
            "hermit": tint = Color("#c6a17b")
            "guardian": tint = Color("#c8c8b7")
        var npc_cell := 0
        match npc.kind:
            "mayor": npc_cell = 0
            "merchant": npc_cell = 1
            "eira": npc_cell = 2
            "farmer": npc_cell = 3
            "flower": npc_cell = 4
            "child": npc_cell = 5
            "guard": npc_cell = 6
            "guide": npc_cell = 7
            "scout": npc_cell = 8
            "hermit": npc_cell = 9
            "guardian": npc_cell = 10
        var bob := absf(sin(phase * 2.0)) * 1.5
        var npc_source := Rect2((npc_cell % 4) * 64, int(npc_cell / 4) * 72, 64, 72)
        draw_texture_rect_region(NPC_SPRITE_ATLAS, Rect2(p + Vector2(-16,-28+bob),Vector2(48,54)), npc_source, tint, false)
        draw_string(ThemeDB.fallback_font, p + Vector2(-18,-31+bob), npc.name, HORIZONTAL_ALIGNMENT_LEFT, 100, 11, Color("#f4e5bf"))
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
    if arden_walk_atlas == null:
        return
    # Approved 4x4 atlas: rows are down, left, right, up; four frames per direction.
    var frame := int(floor(world_time * 8.0)) % 4 if player_moving else 0
    var row := 0
    if absf(facing.x) > absf(facing.y):
        row = 1 if facing.x < 0.0 else 2
    elif facing.y < 0.0:
        row = 3
    var source := Rect2(frame * 64, row * 72, 64, 72)
    draw_texture_rect_region(arden_walk_atlas, Rect2(player_pos + Vector2(-16, -34), Vector2(64, 72)), source, Color.WHITE, false)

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
    # Battle scenery and actors are rendered only from prepared sprite assets.
    const TILE_SIZE := 32
    for y in range(0, int(view.y), TILE_SIZE):
        for x in range(0, int(view.x), TILE_SIZE):
            draw_texture_rect(GRASS_TILE_TEXTURE, Rect2(Vector2(x, y), Vector2(TILE_SIZE, TILE_SIZE)), false)

    var arden_x := view.x * 0.34
    var arden_y := view.y * 0.46
    var arden_frame := 0
    if battle_anim_time > 0.0 and battle_anim_kind in ["hit", "heavy", "combo"]:
        var duration := 0.9 if battle_anim_kind == "combo" else (0.62 if battle_anim_kind == "heavy" else 0.42)
        var progress := 1.0 - clampf(battle_anim_time / duration, 0.0, 1.0)
        if battle_anim_kind == "combo":
            arden_frame = [1, 2, 4, 5][mini(3, int(progress * 4.0))]
        elif battle_anim_kind == "heavy":
            arden_frame = 4 if progress < 0.72 else 0
        else:
            arden_frame = 1 if progress < 0.5 else 0
    draw_texture_rect(ARDEN_BATTLE_TEXTURES[arden_frame], Rect2(arden_x, arden_y, 112, 144), false)

    var enemy_cell := 0
    match enemy_kind:
        "slime": enemy_cell = 0
        "beetle": enemy_cell = 1
        "guardian": enemy_cell = 2
        "wisp": enemy_cell = 3
    var enemy_size := Vector2(112, 112)
    if enemy_kind == "guardian":
        enemy_size = Vector2(142, 142)
    elif enemy_kind == "wisp":
        enemy_size = Vector2(100, 112)
    var enemy_pos := Vector2(view.x * 0.65, view.y * 0.48) - Vector2(enemy_size.x * 0.5, enemy_size.y)
    draw_texture_rect_region(ENEMY_SPRITE_ATLAS, Rect2(enemy_pos, enemy_size), Rect2(enemy_cell * 128, 0, 128, 128), Color.WHITE, false)

    # Text and status panels are interface elements, not world/character artwork.
    var py := view.y - 190.0
    draw_rect(Rect2(18, py, view.x - 36, 172), Color("#17231e", 0.96))
    draw_string(ThemeDB.fallback_font, Vector2(34, py + 25),
        "АРДЕН  Ур.%d  HP %d/%d  Дух %d/10  Опыт %d/%d" % [arden_level, hp, max_hp, spirit, arden_exp, exp_to_next],
        HORIZONTAL_ALIGNMENT_LEFT, view.x - 68, 14, Color("#f4e5bf"))
    draw_string(ThemeDB.fallback_font, Vector2(34, py + 49),
        "%s  HP %d/%d" % [enemy_name.to_upper(), enemy_hp, enemy_max_hp],
        HORIZONTAL_ALIGNMENT_LEFT, view.x - 68, 14, Color("#e5d28f"))
    draw_string(ThemeDB.fallback_font, Vector2(34, py + 78), battle_log,
        HORIZONTAL_ALIGNMENT_LEFT, view.x - 68, 13, Color("#e8d8b2"))
    var bar_width := minf(220.0, view.x * 0.34)
    draw_rect(Rect2(34, py + 31, bar_width, 7), Color("#35443a"))
    draw_rect(Rect2(34, py + 31, bar_width * clampf(float(hp) / float(max_hp), 0.0, 1.0), 7), Color("#83b86a"))
    draw_rect(Rect2(34, py + 55, bar_width, 7), Color("#35443a"))
    draw_rect(Rect2(34, py + 55, bar_width * clampf(float(enemy_hp) / float(enemy_max_hp), 0.0, 1.0), 7), Color("#c46a52"))
    draw_string(ThemeDB.fallback_font, Vector2(34, py + 139),
        "E — Удар   1 — Зелье   2 — Защита   3 — Сильный удар   4 — Шквал",
        HORIZONTAL_ALIGNMENT_LEFT, view.x - 68, 12, Color("#f4e5bf"))
