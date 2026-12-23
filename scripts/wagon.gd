class_name Wagon
extends Node3D
## Внешний вид повозки: деревянный кузов, возница и две скачущие лошади. Столкновения считает Truck.

var truck: Truck
var _horses: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _phase := 0.0

func _ready() -> void:
	var wood := GameTheme.col("body")
	var dark := GameTheme.col("frame")
	var trim := GameTheme.col("trim")
	var glow := GameTheme.col("glow")
	var k := Kit.new()
	k.add(Kit.box(1.5, 0.22, 4.6), Vector3(0, 0.6, 0.1), dark)
	k.add(Kit.box(2.1, 0.16, 2.6), Vector3(0, 0.8, -1.25), dark)
	# Борта из досок с золотой кромкой и стойками.
	for s: float in [-1.0, 1.0]:
		for i in 2: k.add(Kit.box(0.12, 0.2, 2.6), Vector3(s, 0.97 + i * 0.23, -1.25), wood.darkened(0.12 * i))
		k.add(Kit.box(0.17, 0.07, 2.7), Vector3(s, 1.35, -1.25), trim)
		for z: float in [-2.5, -1.25, 0.0]: k.add(Kit.box(0.18, 0.62, 0.14), Vector3(s, 1.06, z), dark)
	for i in 2: k.add(Kit.box(2.0, 0.17, 0.12), Vector3(0, 0.95 + i * 0.19, -2.5), wood.darkened(0.12 * i))
	k.add(Kit.box(2.15, 0.07, 0.17), Vector3(0, 1.27, -2.5), trim)
	k.add(Kit.box(0.36, 0.36, 0.06), Vector3(0, 1.05, -2.58), trim, Vector3(0, 0, PI / 4))
	k.add(Kit.box(0.2, 0.2, 0.06), Vector3(0, 1.05, -2.61), GameTheme.col("plume"), Vector3(0, 0, PI / 4))
	# Скамья возницы.
	k.add(Kit.box(1.9, 0.5, 1.5), Vector3(0, 0.95, 0.9), wood)
	k.add(Kit.box(1.9, 0.12, 0.6), Vector3(0, 1.26, 0.8), dark)
	k.add(Kit.box(1.9, 0.5, 0.1), Vector3(0, 1.45, 0.4), wood)
	k.add(Kit.box(2.0, 0.07, 0.15), Vector3(0, 1.72, 0.4), trim)
	# Фонари и дышло.
	for s: float in [-1.0, 1.0]:
		k.add(Kit.box(0.07, 0.85, 0.07), Vector3(s * 0.98, 1.75, 0.3), dark)
		k.add(Kit.box(0.2, 0.26, 0.2), Vector3(s * 0.98, 2.2, 0.3), glow, Vector3.ZERO, true)
		k.add(Kit.cone(0.19, 0.0, 0.16, 4), Vector3(s * 0.98, 2.41, 0.3), dark)
	k.add(Kit.box(0.1, 0.1, 3.4), Vector3(0, 0.75, 3.4), dark)
	add_child(Kit.node(k.done()))
	var driver := Kit.node(Melon.knight_mesh(), Vector3(0, 1.62, 0.8))
	driver.scale = Vector3.ONE * 1.5
	add_child(driver)
	for s: float in [-0.52, 0.52]: _horse(s)

func _horse(x: float) -> void:
	var coat := GameTheme.col("horse")
	var mane := GameTheme.col("mane")
	var is_dark := GameTheme.id == "dark"
	var h := Node3D.new()
	h.position = Vector3(x, 0, 3.9)
	add_child(h)
	var k := Kit.new()
	k.add(Kit.box(0.5, 0.58, 1.5), Vector3(0, 1.15, 0), coat)
	k.add(Kit.box(0.54, 0.4, 0.5), Vector3(0, 1.27, -0.05), GameTheme.col("plume"))
	k.add(Kit.box(0.3, 0.85, 0.4), Vector3(0, 1.65, 0.82), coat, Vector3(0.5, 0, 0))
	k.add(Kit.box(0.28, 0.32, 0.72), Vector3(0, 2.0, 1.2), coat, Vector3(0.35, 0, 0))
	k.add(Kit.box(0.1, 0.8, 0.22), Vector3(0, 1.78, 0.6), mane, Vector3(0.5, 0, 0), is_dark)
	k.add(Kit.box(0.14, 0.75, 0.14), Vector3(0, 1.05, -0.85), mane, Vector3(0.35, 0, 0), is_dark)
	for s: float in [-0.09, 0.09]: k.add(Kit.cone(0.06, 0.0, 0.2, 4), Vector3(s, 2.27, 0.95), coat)
	# В светлой теме это единороги.
	if not is_dark: k.add(Kit.cone(0.06, 0.0, 0.5, 6), Vector3(0, 2.4, 1.25), GameTheme.col("trim"), Vector3(0.4, 0, 0))
	h.add_child(Kit.node(k.done()))
	var leg := Kit.new()
	leg.add(Kit.box(0.15, 0.85, 0.17), Vector3(0, -0.4, 0), coat.darkened(0.08))
	leg.add(Kit.box(0.17, 0.14, 0.2), Vector3(0, -0.86, 0.01), GameTheme.col("frame"))
	var lm := leg.done()
	for z: float in [0.58, -0.58]:
		for s: float in [-0.16, 0.16]:
			var l := Kit.node(lm, Vector3(s, 0.93, z))
			h.add_child(l)
			_legs.append(l)
	_horses.append(h)

func _process(delta: float) -> void:
	var v := truck.forward_speed()
	_phase += delta * clampf(v, -6.0, 16.0) * 1.15
	var run := clampf(absf(v) / 5.0, 0.0, 1.0)
	for i in _legs.size():
		var front := i % 4 < 2
		_legs[i].rotation.x = sin(_phase + (0.0 if front else 2.4) + (i % 2) * 0.5 + (i / 4) * 0.9) * 0.75 * run
	var t := truck.get_global_transform_interpolated()
	for i in _horses.size():
		var h := _horses[i]
		var at := Vector3(h.position.x, 0, 3.9)
		var y := 0.0
		# Копыта идут по земле, даже если повозка наклонилась или подпрыгнула.
		if t.basis.y.y > 0.6:
			var g := t * at
			y = clampf((Track.height(g.x, g.z) - g.y) / t.basis.y.y, -0.7, 0.7)
		h.position.y = lerpf(h.position.y, y + absf(sin(_phase * 0.5 + i * 0.45)) * 0.12 * run, 1.0 - exp(-18.0 * delta))
		h.rotation.x = sin(_phase + i * 0.9) * 0.06 * run

## Колесо со спицами; ось вдоль X.
static func wheel_mesh() -> ArrayMesh:
	var k := Kit.new()
	var wood := GameTheme.col("frame")
	for i in 12:
		var a := TAU * i / 12.0
		k.add(Kit.box(0.16, 0.08, 0.24), Vector3(0, cos(a), sin(a)) * 0.38, wood.lightened(0.1), Vector3(a, 0, 0))
	for i in 4: k.add(Kit.box(0.08, 0.74, 0.06), Vector3.ZERO, GameTheme.col("body"), Vector3(PI * i / 4.0, 0, 0))
	k.add(Kit.box(0.24, 0.18, 0.18), Vector3.ZERO, GameTheme.col("trim"))
	return k.done()
