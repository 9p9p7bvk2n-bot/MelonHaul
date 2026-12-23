class_name Truck
extends VehicleBody3D
## Пикап. Перёд смотрит в +Z.

const MAX_SPEED := 19.0
const BED_CENTER := Vector3(0, 0.95, -1.25)
const BED_SIZE := Vector3(1.9, 0.5, 2.5)

var throttle := 0.0  ## -1 тормоз/назад … 1 газ
var turn := 0.0      ## -1 вправо … 1 влево
var _visuals: Array[Node3D] = []

func _ready() -> void:
	mass = 1400.0
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, 0.25, 0.1)
	can_sleep = false
	angular_damp = 0.6
	var red := GameTheme.col("body")
	var dark := GameTheme.col("frame")
	_part(Vector3(1.9, 0.35, 4.9), Vector3(0, 0.55, 0.1), dark)
	_part(Vector3(1.9, 0.6, 1.3), Vector3(0, 0.95, 1.9), red)
	_part(Vector3(1.9, 0.75, 1.3), Vector3(0, 1.05, 0.65), red)
	_part(Vector3(1.65, 0.6, 1.1), Vector3(0, 1.7, 0.6), Color("a9d6e5"))
	_part(Vector3(1.75, 0.1, 1.2), Vector3(0, 2.03, 0.6), red)
	# Кузов: пол и борта. Борта толстые, чтобы арбузы не проходили насквозь.
	_part(Vector3(2.1, 0.2, 2.6), Vector3(0, 0.78, -1.25), dark)
	_part(Vector3(0.14, 0.5, 2.6), Vector3(1.0, 1.1, -1.25), red)
	_part(Vector3(0.14, 0.5, 2.6), Vector3(-1.0, 1.1, -1.25), red)
	_part(Vector3(2.1, 0.42, 0.14), Vector3(0, 1.06, -2.5), red)
	for s: float in [-0.7, 0.7]:
		_part(Vector3(0.35, 0.22, 0.08), Vector3(s, 1.0, 2.57), Color("fff3b0"), false)
		_part(Vector3(0.25, 0.2, 0.08), Vector3(s, 0.6, -2.38), Color("ff5a4f"), false)
	if GameTheme.wagon():
		var w := Wagon.new()
		w.truck = self
		add_child(w)
	for z: float in [1.65, -1.45]:
		for x: float in [-0.95, 0.95]:
			_wheel(Vector3(x, 0.55, z), z > 0.0)

func _part(size: Vector3, at: Vector3, color: Color, solid := true) -> void:
	# У повозки своя модель, от пикапа остаются только столкновения.
	if not GameTheme.wagon():
		var m := BoxMesh.new()
		m.size = size
		var mi := MeshInstance3D.new()
		mi.mesh = m
		mi.position = at
		mi.material_override = Track.flat(color, 0.45)
		add_child(mi)
	if solid:
		var s := BoxShape3D.new()
		s.size = size
		var c := CollisionShape3D.new()
		c.shape = s
		c.position = at
		add_child(c)

func _wheel(at: Vector3, front: bool) -> void:
	var w := VehicleWheel3D.new()
	w.position = at
	w.use_as_steering = front
	w.use_as_traction = true
	w.wheel_radius = 0.42
	w.wheel_rest_length = 0.25
	w.suspension_travel = 0.3
	w.suspension_stiffness = 32.0
	w.damping_compression = 1.6
	w.damping_relaxation = 2.4
	w.suspension_max_force = 16000.0
	w.wheel_friction_slip = 2.2
	w.wheel_roll_influence = 0.25
	if GameTheme.wagon():
		w.add_child(Kit.node(Wagon.wheel_mesh()))
		add_child(w)
		return
	var m := CylinderMesh.new()
	m.top_radius = 0.42; m.bottom_radius = 0.42; m.height = 0.3; m.radial_segments = 14; m.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.rotation.z = PI / 2
	mi.material_override = Track.flat(Color("1c1c20"))
	w.add_child(mi)
	var hub := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.34, 0.3, 0.3)
	hub.mesh = hm
	hub.material_override = Track.flat(Color("cfd3da"), 0.4)
	w.add_child(hub)
	add_child(w)

func forward_speed() -> float:
	return linear_velocity.dot(global_basis.z)

func _physics_process(delta: float) -> void:
	var v := forward_speed()
	engine_force = 0.0
	brake = 4.0
	if throttle > 0.05:
		brake = 0.0
		engine_force = throttle * 1900.0 * clampf((MAX_SPEED - v) / 6.0, 0.0, 1.0)
	elif throttle < -0.05:
		if v > 0.8:
			brake = 45.0
		else:
			brake = 0.0
			engine_force = -1100.0 * clampf((5.0 + v) / 3.0, 0.0, 1.0)
	# На скорости руль слабее, иначе машина опрокидывается от одного касания.
	var limit := lerpf(0.5, 0.13, clampf(absf(v) / MAX_SPEED, 0.0, 1.0))
	steering = move_toward(steering, turn * limit, delta * 1.3)

func holds(p: Vector3) -> bool:
	var l := to_local(p) - BED_CENTER
	return absf(l.x) < 1.1 and absf(l.z) < 1.45 and l.y > -0.3 and l.y < 1.5

func is_flipped() -> bool:
	return global_basis.y.y < 0.25
