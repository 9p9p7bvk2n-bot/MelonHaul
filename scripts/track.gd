class_name Track
extends Node3D
## Дорога и рельеф строятся из одной функции высоты, поэтому картинка и физика совпадают.
## Трасса идёт вдоль +Z.

const LENGTH := 620.0
const HALF_ROAD := 4.5
const HALF_WIDTH := 70.0
const STEP := 2.0
## [начало по Z, высота, длина] — кочки, на которых подпрыгивает груз.
const BUMPS := [[90.0, 0.22, 5.0], [150.0, 0.28, 5.0], [158.0, 0.28, 5.0], [235.0, 0.4, 8.0],
	[330.0, 0.3, 5.0], [337.0, 0.3, 5.0], [344.0, 0.3, 5.0], [430.0, 0.6, 12.0], [520.0, 0.38, 7.0]]

static var _noise: FastNoiseLite

static func center_x(z: float) -> float:
	var t := smoothstep(25.0, 90.0, z)
	return t * (16.0 * sin(z * 0.017) + 7.0 * sin(z * 0.041 + 1.0))

static func road_y(z: float) -> float:
	var t := smoothstep(30.0, 100.0, z)
	var y := t * (7.0 * sin(z * 0.012) + 2.2 * sin(z * 0.035))
	for b in BUMPS:
		var u: float = (z - b[0]) / b[2]
		if u > 0.0 and u < 1.0:
			y += b[1] * 0.5 * (1.0 - cos(TAU * u))
	return y

static func height(x: float, z: float) -> float:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 7
		_noise.frequency = 0.018
	var d := absf(x - center_x(z))
	var off := smoothstep(HALF_ROAD + 1.0, 32.0, d)
	return road_y(z) + off * (_noise.get_noise_2d(x, z) * 16.0 + 5.0) - 0.25 * smoothstep(HALF_ROAD, HALF_ROAD + 1.5, d)

func _ready() -> void:
	_build_terrain()
	_build_props()
	_build_gate(12.0, Color("3ba55d"))
	_build_gate(LENGTH, Color("ef4444"))

func _build_terrain() -> void:
	var xs := PackedFloat32Array()
	var x := -HALF_WIDTH
	while x <= HALF_WIDTH + 0.01:
		xs.append(x)
		x += 1.5 if absf(x + 0.75) < 9.0 else 5.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	var rows := int((LENGTH + 120.0) / STEP)
	for r in rows:
		var z0 := -50.0 + r * STEP
		for i in xs.size() - 1:
			var a := _pt(xs[i], z0)
			var b := _pt(xs[i + 1], z0)
			var c := _pt(xs[i + 1], z0 + STEP)
			var d := _pt(xs[i], z0 + STEP)
			var mid := (xs[i] + xs[i + 1]) * 0.5
			for tri in [[a, b, c], [a, c, d]]:
				var n: Vector3 = (tri[2] - tri[0]).cross(tri[1] - tri[0]).normalized()
				st.set_normal(n)
				st.set_color(_color(mid, z0, n, r))
				for v in tri:
					st.add_vertex(v)
					faces.append(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = Color(0.78, 0.76, 0.74)
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	add_child(mi)
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var body := StaticBody3D.new()
	body.add_to_group("ground")
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	add_child(body)

func _pt(dx: float, z: float) -> Vector3:
	var x := center_x(z) + dx
	return Vector3(x, height(x, z), z)

func _color(dx: float, z: float, n: Vector3, r: int) -> Color:
	var d := absf(dx)
	if d < 0.8 and r % 4 < 2:
		return GameTheme.col("line")
	if d < HALF_ROAD:
		for b in BUMPS:
			if z >= b[0] - 1.0 and z < b[0] + b[2]:
				return GameTheme.col("bump")
		return GameTheme.col("road_a") if r % 2 == 0 else GameTheme.col("road_b")
	if d < HALF_ROAD + 2.0:
		return GameTheme.col("side")
	if n.y < 0.78:
		return GameTheme.col("cliff")
	return GameTheme.col("grass_a").lerp(GameTheme.col("grass_b"), 0.5 + 0.5 * sin(z * 0.13 + dx * 0.4))

func _build_props() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.2; trunk.bottom_radius = 0.3; trunk.height = 1.6; trunk.radial_segments = 6; trunk.rings = 1
	var crown := CylinderMesh.new()
	crown.top_radius = 0.0; crown.bottom_radius = 1.7; crown.height = 4.5; crown.radial_segments = 7; crown.rings = 1
	var rock := SphereMesh.new()
	rock.radius = 0.9; rock.height = 1.3; rock.radial_segments = 6; rock.rings = 3
	var trees: Array[Transform3D] = []
	var rocks: Array[Transform3D] = []
	for i in 420:
		var z := rng.randf_range(-30.0, LENGTH + 60.0)
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var x := center_x(z) + side * rng.randf_range(HALF_ROAD + 5.0, 60.0)
		var s := rng.randf_range(0.7, 1.7)
		var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, height(x, z) - 0.15, z))
		if rng.randf() < 0.8: trees.append(t)
		else: rocks.append(t)
	var leaves: PrimitiveMesh = crown
	match GameTheme.id:
		"light", "candy":  # круглые кроны: цветущие деревья и леденцы
			leaves = Kit.ball(1.7, 3.0 if GameTheme.id == "light" else 3.4, 9)
			trunk.height = 3.0
		"dark":  # тонкие кривые ели
			crown.bottom_radius = 1.1; crown.height = 6.0; crown.radial_segments = 5
	if GameTheme.id != "classic":
		var gem := CylinderMesh.new()
		gem.top_radius = 0.0; gem.bottom_radius = 0.55; gem.height = 2.2; gem.radial_segments = 5; gem.rings = 1
		_multi(gem if GameTheme.wagon() else rock, rocks, Vector3(0, 0.8 if GameTheme.wagon() else 0.3, 0), GameTheme.col("rock"), GameTheme.wagon())
	_multi(trunk, trees, Vector3(0, 0.8, 0), GameTheme.col("trunk"))
	_multi(leaves, trees, Vector3(0, 3.6, 0), GameTheme.col("crown"))
	if GameTheme.id == "classic": _multi(rock, rocks, Vector3(0, 0.3, 0), GameTheme.col("rock"))
	if GameTheme.wagon(): _build_castles()

func _build_castles() -> void:
	var wall := GameTheme.col("castle")
	var roof := GameTheme.col("roof")
	var glow := GameTheme.col("glow")
	var k := Kit.new()
	k.add(Kit.box(12, 7, 8), Vector3(0, 2, 0), wall)
	for i in 6: k.add(Kit.box(1.1, 1, 8.4), Vector3(-5.4 + i * 2.16, 6, 0), wall.darkened(0.08))
	for t: Array in [[-6.5, -4.0, 11.0], [6.5, -4.0, 13.0], [-6.5, 4.0, 13.0], [6.5, 4.0, 11.0], [0.0, 0.0, 19.0]]:
		var h: float = t[2]
		k.add(Kit.cone(2.0, 1.8, h + 4.0, 10), Vector3(t[0], h / 2.0 - 2.0, t[1]), wall.lightened(0.05))
		k.add(Kit.cone(2.5, 0.0, 5.5, 10), Vector3(t[0], h + 2.7, t[1]), roof)
		for a in 4: k.add(Kit.box(0.7, 1.3, 0.2), Vector3(t[0], h - 2.0, t[1]) + Basis(Vector3.UP, a * PI / 2.0) * Vector3(0, 0, 1.95), glow, Vector3(0, a * PI / 2.0, 0), true)
	var m := k.done()
	for c: Array in [[95.0, -1.0], [205.0, 1.0], [310.0, -1.0], [425.0, 1.0], [540.0, -1.0], [655.0, 1.0]]:
		var x: float = center_x(c[0]) + c[1] * 44.0
		var n := Kit.node(m, Vector3(x, height(x, c[0]) - 1.0, c[0]))
		n.rotation.y = c[1] * -0.5
		add_child(n)
	# Факелы вдоль дороги.
	var post: Array[Transform3D] = []
	var z := 20.0
	while z < LENGTH:
		for side: float in [-1.0, 1.0]:
			var px := center_x(z) + side * (HALF_ROAD + 1.6)
			post.append(Transform3D(Basis(), Vector3(px, height(px, z), z)))
		z += 24.0
	_multi(Kit.box(0.14, 2.4, 0.14), post, Vector3(0, 1.2, 0), GameTheme.col("frame"))
	_multi(Kit.ball(0.24, 0.62, 6), post, Vector3(0, 2.6, 0), glow, true)

func _multi(mesh: Mesh, at: Array[Transform3D], offset: Vector3, color: Color, glow := false) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i].translated_local(offset))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var mat := flat(color)
	if glow:
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 0.55
	n.material_override = mat
	add_child(n)

func _build_gate(z: float, color: Color) -> void:
	var c := Vector3(center_x(z), road_y(z), z)
	for side: float in [-1.0, 1.0]:
		_box(Vector3(0.4, 6.0, 0.4), c + Vector3(side * (HALF_ROAD + 0.8), 3.0, 0), color)
	_box(Vector3(HALF_ROAD * 2.0 + 2.0, 1.2, 0.4), c + Vector3(0, 6.0, 0), color)

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var m := BoxMesh.new()
	m.size = size
	var n := MeshInstance3D.new()
	n.mesh = m
	n.position = at
	n.material_override = flat(color)
	add_child(n)

static func flat(color: Color, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	return m
