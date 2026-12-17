
extends Node3D

var player: CharacterBody3D
var speed = 7.0
var gravity = 18.0
var move_dir = Vector2.ZERO

func _ready():
    create_world()
    create_soldier()
    create_controls()

func create_world():
    var ground = MeshInstance3D.new()
    var mesh = PlaneMesh.new()
    mesh.size = Vector2(100, 100)
    ground.mesh = mesh
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.25, 0.43, 0.22)
    ground.material_override = mat
    ground.position.y = -0.1
    add_child(ground)

    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-50, -30, 0)
    add_child(sun)

    var world = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    world.environment = env
    add_child(world)

func create_soldier():
    player = CharacterBody3D.new()
    player.position = Vector3(0, 1, 0)
    add_child(player)

    var collision = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    shape.radius = 0.4
    shape.height = 1.8
    collision.shape = shape
    player.add_child(collision)

    var body = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    capsule.radius = 0.4
    capsule.height = 1.5
    body.mesh = capsule

    var uniform = StandardMaterial3D.new()
    uniform.albedo_color = Color(0.19, 0.29, 0.13)
    body.material_override = uniform
    body.position.y = 0.9
    player.add_child(body)

    var head = MeshInstance3D.new()
    var sphere = SphereMesh.new()
    sphere.radius = 0.25
    sphere.height = 0.5
    head.mesh = sphere
    head.position.y = 1.85

    var skin = StandardMaterial3D.new()
    skin.albedo_color = Color(0.72, 0.48, 0.32)
    head.material_override = skin
    player.add_child(head)

    var camera = Camera3D.new()
    camera.position = Vector3(0, 4, 7)
    camera.rotation_degrees.x = -20
    player.add_child(camera)
    camera.current = true

func create_controls():
    var ui = CanvasLayer.new()
    add_child(ui)

    var panel = Control.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    ui.add_child(panel)

    add_button(panel, "▲", Vector2(100, -190), "up")
    add_button(panel, "▼", Vector2(100, -90), "down")
    add_button(panel, "◀", Vector2(20, -90), "left")
    add_button(panel, "▶", Vector2(180, -90), "right")

func add_button(parent, label, pos, direction):
    var btn = Button.new()
    btn.text = label
    btn.size = Vector2(70, 65)
    btn.position = Vector2(pos.x, 1280 + pos.y)
    parent.add_child(btn)

    btn.button_down.connect(func():
        match direction:
            "up": move_dir.y = -1
            "down": move_dir.y = 1
            "left": move_dir.x = -1
            "right": move_dir.x = 1
    )

    btn.button_up.connect(func():
        move_dir = Vector2.ZERO
    )

func _physics_process(delta):
    if player == null:
        return

    var direction = Vector3(
        move_dir.x,
        0,
        move_dir.y
    )

    if direction.length() > 1:
        direction = direction.normalized()

    player.velocity.x = direction.x * speed
    player.velocity.z = direction.z * speed

    if not player.is_on_floor():
        player.velocity.y -= gravity * delta
    else:
        player.velocity.y = 0

    player.move_and_slide()
