extends Node3D

func _ready() -> void:
    _build_ground()
    _build_forest()
    _build_house()
    _spawn_player()
    _build_lighting()

func mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 1.0
    return m

func box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> void:
    var mesh := BoxMesh.new()
    mesh.size = size
    var node := MeshInstance3D.new()
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    parent.add_child(node)

func static_box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    parent.add_child(body)
    var mesh := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mesh.mesh = bm
    mesh.material_override = material
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)

func _build_ground() -> void:
    static_box(self, Vector3(90, 1, 90), Vector3(0, -0.5, 0), mat(Color(0.09, 0.13, 0.11)))

func _build_forest() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = 19427
    var trunk := mat(Color(0.15, 0.105, 0.075))
    var leaves := mat(Color(0.055, 0.12, 0.09))
    for i in range(65):
        var x := rng.randf_range(-40, 40)
        var z := rng.randf_range(-40, 40)
        if Vector2(x, z).length() < 10:
            continue
        var tree := Node3D.new()
        tree.position = Vector3(x, 0, z)
        add_child(tree)
        box(tree, Vector3(0.55, 5.5, 0.55), Vector3(0, 2.5, 0), trunk)
        var crown := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = rng.randf_range(1.8, 2.8)
        sphere.height = sphere.radius * 2.0
        crown.mesh = sphere
        crown.position.y = 5.5
        crown.material_override = leaves
        tree.add_child(crown)

func _build_house() -> void:
    var house := Node3D.new()
    house.position = Vector3(0, 0, -16)
    add_child(house)
    var wall := mat(Color(0.22, 0.20, 0.16))
    var roof := mat(Color(0.07, 0.075, 0.08))
    static_box(house, Vector3(8, 4, 6), Vector3(0, 2, 0), wall)
    box(house, Vector3(9, 0.6, 7), Vector3(0, 4.3, 0), roof)
    box(house, Vector3(1.4, 2.5, 0.15), Vector3(0, 1.25, 3.08), roof)

func _build_lighting() -> void:
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-45, -25, 0)
    light.light_energy = 0.32
    light.shadow_enabled = true
    add_child(light)

func _spawn_player() -> void:
    var player := load("res://scenes/player.tscn").instantiate()
    player.position = Vector3(0, 0.1, 5)
    add_child(player)
