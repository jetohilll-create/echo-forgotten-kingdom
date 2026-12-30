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

    print("CI screenshots saved: village, forest, ruins, battle")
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
