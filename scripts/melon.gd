class_name Melon
extends RigidBody3D

signal lost(at: Vector3)

const RADIUS := 0.23
var truck: Truck
var is_lost := false
var _prev_v := Vector3.ZERO
var _outside := 0.0
static var _mat: ShaderMaterial
static var _knight: ArrayMesh
static var _knight_of := ""
static var _candy: Array[ArrayMesh] = []
var _upright: MeshInstance3D
var _turn := 0.0

func _ready() -> void:
	mass = 5.0
	contact_monitor = true
	max_contacts_reported = 3
	var pm := PhysicsMaterial.new()
	pm.friction = 0.75
	pm.bounce = 0.12
	physics_material_override = pm
	angular_damp = 1.2
	var s := SphereShape3D.new()
	s.radius = RADIUS
	var c := CollisionShape3D.new()
	c.shape = s
	add_child(c)
	match GameTheme.cargo():
		"knights":
			_upright = Kit.node(knight_mesh())
			_upright.top_level = true
			# Положение и так берётся сглаженным, второе сглаживание дало бы отставание.
			_upright.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			_turn = randf_range(-0.7, 0.7)
			add_child(_upright)
			return
		"candies":
			add_child(Kit.node(_candy_mesh()))
			return
	var m := SphereMesh.new()
	m.radius = RADIUS; m.height = RADIUS * 2; m.radial_segments = 14; m.rings = 7
	var mi := MeshInstance3D.new()
	mi.mesh = m
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = Shader.new()
		_mat.shader.code = "shader_type spatial;\nvoid fragment(){ float s = sin(UV.x*56.5 + sin(UV.y*30.0)*0.7); ALBEDO = mix(vec3(0.10,0.42,0.10), vec3(0.02,0.14,0.04), smoothstep(-0.1,0.3,s)); ROUGHNESS = 0.35; }"
	mi.material_override = _mat
	add_child(mi)

## Рыцарь катается как шар, но в кузове стоит прямо и качается; выпав, кувыркается.
func _process(_delta: float) -> void:
	if _upright == null: return
	var t := get_global_transform_interpolated()
	var b := t.basis
	if _outside == 0.0 and not is_lost:
		var lean := (linear_velocity - truck.linear_velocity) * 0.09
		b = truck.get_global_transform_interpolated().basis * Basis(Vector3.UP, _turn) * Basis.from_euler(Vector3(clampf(lean.z, -0.5, 0.5), 0, clampf(-lean.x, -0.5, 0.5)))
	_upright.global_transform = Transform3D(b.orthonormalized(), t.origin)

static func knight_mesh() -> ArrayMesh:
	if _knight_of == GameTheme.id: return _knight
	var steel := GameTheme.col("steel")
	var plume := GameTheme.col("plume")
	var k := Kit.new()
	k.add(Kit.cone(0.19, 0.15, 0.3, 8), Vector3(0, -0.08, 0), plume)
	for s: float in [-0.17, 0.17]: k.add(Kit.ball(0.085, 0.0, 6), Vector3(s, 0.03, 0), steel.darkened(0.1))
	k.add(Kit.cone(0.165, 0.15, 0.2, 10), Vector3(0, 0.18, 0), steel)
	k.add(Kit.ball(0.15, 0.2, 10), Vector3(0, 0.28, 0), steel.lightened(0.12))
	for z: float in [-0.155, 0.155]: k.add(Kit.box(0.2, 0.035, 0.03), Vector3(0, 0.2, z), Color("101018"))
	k.add(Kit.box(0.06, 0.16, 0.3), Vector3(0, 0.42, -0.02), plume.lightened(0.1))
	_knight = k.done()
	_knight_of = GameTheme.id
	return _knight

static func _candy_mesh() -> ArrayMesh:
	if _candy.is_empty():
		for c in ["ff3b6b", "ffd23f", "3fd0ff", "8cf05a", "b678ff"]:
			var k := Kit.new()
			k.add(Kit.ball(RADIUS, 0.0, 12), Vector3.ZERO, Color(c))
			k.add(Kit.cone(RADIUS * 1.02, RADIUS * 1.02, 0.07, 12), Vector3.ZERO, Color.WHITE)
			for s: float in [-1.0, 1.0]: k.add(Kit.cone(0.11, 0.02, 0.13, 6), Vector3(0, s * 0.26, 0), Color(c).lightened(0.3), Vector3(PI if s > 0 else 0.0, 0, 0))
			_candy.append(k.done())
	return _candy.pick_random()

func _physics_process(delta: float) -> void:
	if is_lost:
		return
	_outside = 0.0 if truck.holds(global_position) else _outside + delta
	var on_ground := false
	for b in get_colliding_bodies():
		if b.is_in_group("ground"):
			on_ground = true
	if on_ground or _outside > 1.5:
		is_lost = true
		lost.emit(global_position)
