extends SceneTree

func _initialize() -> void:
    call_deferred("_capture_gameplay")

func _capture_gameplay() -> void:
    var packed_scene: PackedScene = load("res://scenes/main.tscn")
    if packed_scene == null:
        push_error("CI screenshot: could not load main scene.")
        quit(1)
        return

    var scene: Node = packed_scene.instantiate()
    root.add_child(scene)

    # Let the scene render several frames before capturing the viewport.
    for frame in range(8):
        await process_frame
    await create_timer(2.0).timeout

    var viewport: Viewport = root.get_viewport()
    var image: Image = viewport.get_texture().get_image()
    if image == null or image.is_empty():
        push_error("CI screenshot: viewport image is empty.")
        quit(1)
        return

    var output_dir := ProjectSettings.globalize_path("res://artifacts")
    var mkdir_error := DirAccess.make_dir_recursive_absolute(output_dir)
    if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
        push_error("CI screenshot: could not create artifacts directory.")
        quit(1)
        return

    var output_path := output_dir.path_join("gameplay.png")
    var save_error := image.save_png(output_path)
    if save_error != OK:
        push_error("CI screenshot: failed to save PNG.")
        quit(1)
        return

    print("CI screenshot saved: ", output_path)
    quit(0)
