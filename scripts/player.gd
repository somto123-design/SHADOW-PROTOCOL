extends CharacterBody3D

const WALK_SPEED := 6.0
const SPRINT_SPEED := 9.0
const JUMP_VELOCITY := 6.5
const GRAVITY := 18.0
const JOYSTICK_RADIUS := 78.0
const LOOK_SENSITIVITY := 0.003

var _mobile_move := Vector2.ZERO
var _mobile_jump := false
var _mobile_sprint := false

var _camera_pivot: Node3D
var _camera_yaw := 0.0
var _camera_pitch := -0.18


class MobileHUD extends Control:
    signal movement_changed(value: Vector2)
    signal jump_requested
    signal sprint_changed(value: bool)
    signal camera_changed(value: Vector2)

    var joystick_center := Vector2.ZERO
    var joystick_knob := Vector2.ZERO

    var joystick_touch := -1
    var sprint_touch := -1
    var jump_touch := -1
    var camera_touch := -1

    var sprint_on := false
    var jump_rect := Rect2()
    var sprint_rect := Rect2()
    var radius := 78.0

    func _ready() -> void:
        mouse_filter = Control.MOUSE_FILTER_STOP
        set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        _layout_controls()
        get_viewport().size_changed.connect(_layout_controls)

    func _layout_controls() -> void:
        var size := get_viewport_rect().size

        joystick_center = Vector2(112.0, size.y - 118.0)
        jump_rect = Rect2(size.x - 116.0, size.y - 170.0, 92.0, 92.0)
        sprint_rect = Rect2(size.x - 220.0, size.y - 105.0, 86.0, 66.0)

        queue_redraw()

    func _draw() -> void:
        draw_circle(joystick_center, radius, Color(0.08, 0.12, 0.2, 0.42))
        draw_arc(joystick_center, radius, 0.0, TAU, 48, Color(0.55, 0.75, 0.95, 0.8), 3.0)

        var knob := joystick_center + joystick_knob
        draw_circle(knob, 34.0, Color(0.2, 0.65, 0.95, 0.72))
        draw_arc(knob, 34.0, 0.0, TAU, 32, Color(0.8, 0.95, 1.0, 0.95), 2.0)

        _draw_button(jump_rect, "JUMP", Color(0.05, 0.55, 0.95, 0.72))

        var sprint_color := Color(0.15, 0.65, 0.35, 0.72) if sprint_on else Color(0.12, 0.2, 0.28, 0.72)
        _draw_button(sprint_rect, "SPRINT", sprint_color)

    func _draw_button(rect: Rect2, label: String, color: Color) -> void:
        draw_rect(rect, color, true)
        draw_rect(rect, Color(0.85, 0.95, 1.0, 0.9), false, 2.0)

        var font := ThemeDB.fallback_font
        var font_size := 16
        var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)

        draw_string(
            font,
            rect.position + (rect.size - text_size) * 0.5 + Vector2(0, font.get_ascent(font_size)),
            label,
            HORIZONTAL_ALIGNMENT_LEFT,
            -1,
            font_size,
            Color.WHITE
        )

    func _gui_input(event: InputEvent) -> void:
        if event is InputEventScreenTouch:
            if event.pressed:
                if jump_rect.has_point(event.position):
                    jump_touch = event.index
                    jump_requested.emit()
                    accept_event()

                elif sprint_rect.has_point(event.position):
                    sprint_touch = event.index
                    sprint_on = true
                    sprint_changed.emit(true)
                    queue_redraw()
                    accept_event()

                elif event.position.x < get_viewport_rect().size.x * 0.55 and joystick_touch == -1:
                    joystick_touch = event.index
                    _update_joystick(event.position)
                    accept_event()

                elif event.position.x >= get_viewport_rect().size.x * 0.55 and camera_touch == -1:
                    camera_touch = event.index
                    accept_event()

            else:
                if event.index == joystick_touch:
                    joystick_touch = -1
                    joystick_knob = Vector2.ZERO
                    movement_changed.emit(Vector2.ZERO)
                    queue_redraw()
                    accept_event()

                if event.index == sprint_touch:
                    sprint_touch = -1
                    sprint_on = false
                    sprint_changed.emit(false)
                    queue_redraw()
                    accept_event()

                if event.index == jump_touch:
                    jump_touch = -1
                    accept_event()

                if event.index == camera_touch:
                    camera_touch = -1
                    accept_event()

        elif event is InputEventScreenDrag:
            if event.index == joystick_touch:
                _update_joystick(event.position)
                accept_event()

            elif event.index == camera_touch:
                camera_changed.emit(event.relative)
                accept_event()

    func _update_joystick(position: Vector2) -> void:
        var offset := position - joystick_center

        if offset.length() > radius:
            offset = offset.normalized() * radius

        joystick_knob = offset

        # Upward movement is forward (-Z).
        movement_changed.emit(Vector2(offset.x / radius, -offset.y / radius))

        queue_redraw()


func _ready() -> void:
    _build_character()
    _build_camera()
    _build_mobile_controls()


func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= GRAVITY * delta

    if Input.is_action_just_pressed("jump") or _mobile_jump:
        if is_on_floor():
            velocity.y = JUMP_VELOCITY

        _mobile_jump = false

    var keyboard_input := Input.get_vector(
        "move_left",
        "move_right",
        "move_forward",
        "move_back"
    )

    var input_dir := _mobile_move if _mobile_move.length() > 0.08 else keyboard_input

    var direction := Vector3(input_dir.x, 0.0, input_dir.y)
    direction = direction.rotated(Vector3.UP, _camera_yaw).normalized()

    var speed := SPRINT_SPEED if (_mobile_sprint or Input.is_key_pressed(KEY_SHIFT)) else WALK_SPEED

    if direction.length() > 0.01:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed

        rotation.y = lerp_angle(
            rotation.y,
            atan2(-direction.x, -direction.z),
            10.0 * delta
        )
    else:
        velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED * 5.0 * delta)

    move_and_slide()


func _build_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    layer.name = "MobileControlsLayer"
    add_child(layer)

    var hud := MobileHUD.new()
    hud.name = "MobileControls"

    hud.movement_changed.connect(_on_mobile_movement)
    hud.jump_requested.connect(_on_mobile_jump)
    hud.sprint_changed.connect(_on_mobile_sprint)
    hud.camera_changed.connect(_on_camera_drag)

    layer.add_child(hud)


func _on_mobile_movement(value: Vector2) -> void:
    _mobile_move = value


func _on_mobile_jump() -> void:
    _mobile_jump = true


func _on_mobile_sprint(value: bool) -> void:
    _mobile_sprint = value


func _on_camera_drag(value: Vector2) -> void:
    _camera_yaw -= value.x * LOOK_SENSITIVITY
    _camera_pitch -= value.y * LOOK_SENSITIVITY
    _camera_pitch = clamp(_camera_pitch, -0.75, 0.45)

    if _camera_pivot:
        _camera_pivot.rotation = Vector3(_camera_pitch, _camera_yaw, 0.0)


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
    _camera_pivot = Node3D.new()
    _camera_pivot.position = Vector3(0, 2.2, 0)
    _camera_pivot.rotation = Vector3(_camera_pitch, _camera_yaw, 0.0)

    add_child(_camera_pivot)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 0, 7.5)
    camera.current = true
    camera.fov = 70

    _camera_pivot.add_child(camera)
