extends SceneTree

func _initialize() -> void:
    call_deferred("_capture_scenes")

func _capture_scenes() -> void:
    var packed_scene: PackedScene = load("res://scenes/main.tscn")
    if packed_scene == null:
        push_error("CI screenshot: could not load main scene.")
        quit(1)
        return
    var scene: Node = packed_scene.instantiate()
    root.add_child(scene)
    var output_dir := ProjectSettings.globalize_path("res://artifacts")
    DirAccess.make_dir_recursive_absolute(output_dir)

    scene.set("zone", "village")
    scene.set("player_pos", Vector2(640, 470))
    await _save_frame(output_dir.path_join("gameplay.png"))

    scene.set("zone", "forest")
    scene.set("player_pos", Vector2(980, 720))
    scene.set("in_battle", false)
    scene.set("message", "Шепчущий лес — исследование")
    await _save_frame(output_dir.path_join("forest.png"))

    scene.set("zone", "ruins")
    scene.set("player_pos", Vector2(610, 450))
    scene.set("companion_eira", true)
    scene.set("quest_stage", 5)
    scene.set("message", "Северные руины — древняя печать")
    await _save_frame(output_dir.path_join("ruins.png"))

    scene.set("zone", "forest")
    scene.set("player_pos", Vector2(980, 720))
    scene.set("in_battle", true)
    scene.call("_start_battle")
    scene.set("battle_anim_kind", "combo")
    scene.set("battle_anim_time", 0.6)
    await _save_frame(output_dir.path_join("battle.png"))

    # Record a deterministic battle showcase as numbered PNG frames.
    scene.set("zone", "ruins")
    scene.set("quest_stage", 5)
    scene.set("companion_eira", true)
    scene.set("in_battle", false)
    scene.call("_start_battle")
    scene.set("world_time", 0.0)
    var video_dir := output_dir.path_join("battle_video_frames")
    DirAccess.make_dir_recursive_absolute(video_dir)
    var fps := 24
    for frame in range(fps * 7):
        var t := float(frame) / float(fps)
        scene.set("world_time", t)
        if t < 1.8:
            scene.set("battle_anim_kind", "combo")
            scene.set("battle_anim_time", 0.9 - fposmod(t, 0.9))
            scene.set("enemy_charge", false)
        elif t < 3.2:
            scene.set("battle_anim_kind", "")
            scene.set("battle_anim_time", 0.0)
            scene.set("enemy_charge", true)
        elif t < 4.0:
            scene.set("battle_anim_kind", "enemy_blast")
            scene.set("battle_anim_time", 0.7 - fposmod(t - 3.2, 0.7))
            scene.set("enemy_charge", false)
        else:
            scene.set("battle_anim_kind", "heavy")
            scene.set("battle_anim_time", 0.62 - fposmod(t - 4.0, 0.62))
            scene.set("enemy_charge", false)
        for subframe in range(1):
            await process_frame
        var viewport: Viewport = root.get_viewport()
        var image: Image = viewport.get_texture().get_image()
        var frame_path := video_dir.path_join("frame_%04d.png" % frame)
        var frame_error := image.save_png(frame_path)
        if frame_error != OK:
            push_error("CI video: failed to save " + frame_path)
            quit(1)
            return
    # Capture Arden moving in all four approved directions in the live Godot scene.
    scene.set("zone", "village")
    scene.set("in_battle", false)
    scene.set("dialog_open", false)
    scene.set("player_pos", Vector2(640, 450))
    var walk_dir := output_dir.path_join("walk_video_frames")
    DirAccess.make_dir_recursive_absolute(walk_dir)
    var walk_fps := 12
    var directions := [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
    for direction_index in range(directions.size()):
        scene.set("touch_vector", directions[direction_index])
        for frame_in_direction in range(walk_fps):
            var frame := direction_index * walk_fps + frame_in_direction
            scene.set("world_time", float(frame) / float(walk_fps))
            await process_frame
            var walk_viewport: Viewport = root.get_viewport()
            var walk_image: Image = walk_viewport.get_texture().get_image()
            var walk_path := walk_dir.path_join("frame_%04d.png" % frame)
            var walk_error := walk_image.save_png(walk_path)
            if walk_error != OK:
                push_error("CI walk video: failed to save " + walk_path)
                quit(1)
                return
    scene.set("touch_vector", Vector2.ZERO)
    print("CI screenshots, battle video and Arden walk-cycle frames saved.")
    quit(0)

func _save_frame(path: String) -> void:
    for frame in range(5):
        await process_frame
    var viewport: Viewport = root.get_viewport()
    var image: Image = viewport.get_texture().get_image()
    if image == null or image.is_empty():
        push_error("CI screenshot: empty viewport for " + path)
        quit(1)
        return
    var err := image.save_png(path)
    if err != OK:
        push_error("CI screenshot: failed to save " + path)
        quit(1)
        return
