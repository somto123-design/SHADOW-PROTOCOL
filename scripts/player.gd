extends CharacterBody3D

const SPEED := 6.0
const JUMP_VELOCITY := 6.5
const GRAVITY := 18.0
var camera_pivot: Node3D

func _ready() -> void:
    _build_character()
    _build_camera()

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= GRAVITY * delta
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_VELOCITY

    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := Vector3(input_dir.x, 0, input_dir.y).normalized()
    if direction.length() > 0.01:
        velocity.x = direction.x * SPEED
        velocity.z = direction.z * SPEED
        rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 10.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, SPEED * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, SPEED * 5.0 * delta)
    move_and_slide()

func _build_character() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    var visual := MeshInstance3D.new()
    visual.name = "AndrewVisual"
    visual.mesh = capsule
    visual.position.y = 0.9
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.035, 0.045, 0.075)
    mat.metallic = 0.35
    visual.material_override = mat
    add_child(visual)

    var body_shape := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    body_shape.shape = shape
    body_shape.position.y = 0.9
    add_child(body_shape)

    var marker := MeshInstance3D.new()
    var marker_mesh := BoxMesh.new()
    marker_mesh.size = Vector3(0.32, 0.12, 0.08)
    marker.mesh = marker_mesh
    marker.position = Vector3(0, 1.35, -0.39)
    var marker_mat := StandardMaterial3D.new()
    marker_mat.albedo_color = Color(0.0, 0.8, 1.0)
    marker_mat.emission_enabled = true
    marker_mat.emission = Color(0.0, 0.45, 1.0)
    marker.material_override = marker_mat
    add_child(marker)

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 2.2, 0)
    add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 3.0, 7.5)
    camera.rotation_degrees = Vector3(-15, 0, 0)
    camera.current = true
    camera.fov = 70
    camera_pivot.add_child(camera)
