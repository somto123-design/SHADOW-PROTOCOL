extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _ready() -> void:
    _setup_input()
    _make_environment()
    _make_rooftop()
    _make_player()
    _make_title()

func _setup_input() -> void:
    _add_key_action("move_forward", [KEY_W, KEY_UP])
    _add_key_action("move_back", [KEY_S, KEY_DOWN])
    _add_key_action("move_left", [KEY_A, KEY_LEFT])
    _add_key_action("move_right", [KEY_D, KEY_RIGHT])
    _add_key_action("jump", [KEY_SPACE])

func _add_key_action(action: String, keys: Array) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    for keycode in keys:
        var event := InputEventKey.new()
        event.physical_keycode = keycode
        InputMap.action_add_event(action, event)

func _make_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.015, 0.025, 0.07)
    sky_material.sky_horizon_color = Color(0.12, 0.16, 0.25)
    sky_material.ground_bottom_color = Color(0.015, 0.02, 0.035)
    sky_material.ground_horizon_color = Color(0.08, 0.1, 0.16)
    environment.sky.sky_material = sky_material
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.35, 0.4, 0.58)
    environment.ambient_light_energy = 0.65
    world.environment = environment
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.2
    add_child(sun)

func _make_rooftop() -> void:
    var roof := StaticBody3D.new()
    roof.name = "Rooftop"
    add_child(roof)

    var mesh := BoxMesh.new()
    mesh.size = Vector3(34, 1, 34)
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    visual.position.y = -0.5
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.15, 0.2)
    material.metallic = 0.25
    visual.material_override = material
    roof.add_child(visual)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = mesh.size
    collision.shape = shape
    collision.position.y = -0.5
    roof.add_child(collision)

    # Low rooftop edges make the first test area readable and safe to explore.
    _add_wall(Vector3(0, 0.65, -16.5), Vector3(34, 1.3, 0.5))
    _add_wall(Vector3(0, 0.65, 16.5), Vector3(34, 1.3, 0.5))
    _add_wall(Vector3(-16.5, 0.65, 0), Vector3(0.5, 1.3, 34))
    _add_wall(Vector3(16.5, 0.65, 0), Vector3(0.5, 1.3, 34))

    # Distant blocky skyline silhouettes.
    for i in range(9):
        var building := MeshInstance3D.new()
        var building_mesh := BoxMesh.new()
        building_mesh.size = Vector3(4.0 + float(i % 3), 5.0 + float(i % 4) * 2.0, 4.0)
        building.mesh = building_mesh
        building.position = Vector3(-22.0 + i * 5.5, building_mesh.size.y * 0.5 - 1.0, -25.0 - float(i % 2) * 5.0)
        var building_mat := StandardMaterial3D.new()
        building_mat.albedo_color = Color(0.035, 0.055, 0.095)
        building.material_override = building_mat
        add_child(building)

func _add_wall(pos: Vector3, size: Vector3) -> void:
    var wall := StaticBody3D.new()
    wall.position = pos
    add_child(wall)
    var mesh := BoxMesh.new()
    mesh.size = size
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.18, 0.22, 0.3)
    visual.material_override = mat
    wall.add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    wall.add_child(collision)

func _make_player() -> void:
    var player := CharacterBody3D.new()
    player.name = "Andrew"
    player.position = Vector3(0, 1.2, 3)
    player.set_script(PLAYER_SCRIPT)
    add_child(player)

func _make_title() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var label := Label.new()
    label.text = "SHADOW PROTOCOL  //  ROOFTOP TEST"
    label.position = Vector2(24, 20)
    label.add_theme_font_size_override("font_size", 22)
    label.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
    layer.add_child(label)
    var help := Label.new()
    help.text = "WASD / ARROWS: MOVE     SPACE: JUMP"
    help.position = Vector2(24, 54)
    help.add_theme_font_size_override("font_size", 16)
    help.add_theme_color_override("font_color", Color(0.8, 0.85, 0.95))
    layer.add_child(help)
