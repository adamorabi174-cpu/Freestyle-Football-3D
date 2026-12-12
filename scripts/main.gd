extends Node3D

var player: CharacterBody3D
var ball: RigidBody3D
var camera: Camera3D
var speed := 7.0
var jump_power := 5.0

func _ready() -> void:
    _make_world()
    _make_player()
    _make_ball()
    _make_camera()
    _make_ui()

func _make_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.sky.sky_material = ProceduralSkyMaterial.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.75, 0.8, 0.9)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)

    var floor_body := StaticBody3D.new()
    floor_body.name = "Pitch"
    add_child(floor_body)
    var floor_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(34, 34)
    floor_mesh.mesh = plane
    var grass := StandardMaterial3D.new()
    grass.albedo_color = Color(0.12, 0.42, 0.16)
    floor_mesh.material_override = grass
    floor_body.add_child(floor_mesh)
    var floor_shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(34, 0.2, 34)
    floor_shape.shape = box
    floor_shape.position.y = -0.1
    floor_body.add_child(floor_shape)

    _add_line(Vector3(0, 0.015, 0), Vector3(30, 0.03, 0.08))
    _add_line(Vector3(0, 0.015, -15), Vector3(0.08, 0.03, 30))
    _add_line(Vector3(0, 0.015, 15), Vector3(0.08, 0.03, 30))

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -25, 0)
    sun.light_energy = 1.2
    add_child(sun)

func _add_line(pos: Vector3, size: Vector3) -> void:
    var line := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    line.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.92, 0.92, 0.82)
    line.material_override = mat
    line.position = pos
    add_child(line)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 1, 3)
    add_child(player)

    var capsule := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.8
    capsule.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.08, 0.32, 0.9)
    capsule.material_override = mat
    player.add_child(capsule)

    var shape := CollisionShape3D.new()
    var capsule_shape := CapsuleShape3D.new()
    capsule_shape.radius = 0.42
    capsule_shape.height = 1.8
    shape.shape = capsule_shape
    player.add_child(shape)

func _make_ball() -> void:
    ball = RigidBody3D.new()
    ball.name = "Football"
    ball.position = Vector3(0, 0.45, 0)
    ball.mass = 0.45
    ball.linear_damp = 0.25
    add_child(ball)

    var sphere := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.36
    mesh.height = 0.72
    sphere.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.95, 0.95, 0.9)
    sphere.material_override = mat
    ball.add_child(sphere)

    var shape := CollisionShape3D.new()
    var sphere_shape := SphereShape3D.new()
    sphere_shape.radius = 0.36
    shape.shape = sphere_shape
    ball.add_child(shape)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.current = true
    camera.position = Vector3(0, 5, 9)
    camera.rotation_degrees = Vector3(-22, 0, 0)
    add_child(camera)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var label := Label.new()
    label.text = "WASD: Move   |   SPACE: Kick   |   ESC: Quit"
    label.position = Vector2(20, 20)
    label.add_theme_font_size_override("font_size", 22)
    layer.add_child(label)

func _physics_process(delta: float) -> void:
    if Input.is_key_pressed(KEY_ESCAPE):
        get_tree().quit()

    var direction := Vector3.ZERO
    if Input.is_key_pressed(KEY_W):
        direction.z -= 1
    if Input.is_key_pressed(KEY_S):
        direction.z += 1
    if Input.is_key_pressed(KEY_A):
        direction.x -= 1
    if Input.is_key_pressed(KEY_D):
        direction.x += 1
    direction = direction.normalized()

    player.velocity.x = direction.x * speed
    player.velocity.z = direction.z * speed
    if not player.is_on_floor():
        player.velocity.y -= 18.0 * delta
    else:
        player.velocity.y = 0
    player.move_and_slide()

    var target := player.global_position + Vector3(0, 4.2, 7.5)
    camera.global_position = camera.global_position.lerp(target, 5.0 * delta)
    camera.look_at(player.global_position + Vector3(0, 0.8, 0), Vector3.UP)

    if Input.is_key_pressed(KEY_SPACE):
        _kick_ball()

func _kick_ball() -> void:
    var offset := ball.global_position - player.global_position
    if offset.length() < 2.0:
        var kick_dir := Vector3(offset.x, 0.35, offset.z).normalized()
        ball.apply_central_impulse(kick_dir * 7.5)
