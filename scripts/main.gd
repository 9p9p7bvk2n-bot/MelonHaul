extends Node3D

signal finished(kind: String, left: int, stars: int)

const MELONS := 30
var truck: Truck
var hud: Hud
var cam: Camera3D
var melons: Array[Melon] = []
var left := MELONS
var over := false
var waiting := false  ## открыт выбор темы, заезд ещё не начался
## Автопилот для тестов и съёмки: `-- --auto=14` (скорость в м/с).
var auto_speed := 0.0
var _shake := 0.0
var _flip_time := 0.0
var _snd := {}
var _burst: Array[CPUParticles3D] = []
var _burst_i := 0

func _ready() -> void:
	var scripted := false
	if not GameTheme.picked: GameTheme.load_saved()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--theme="): GameTheme.id = a.get_slice("=", 1)
		if a.begins_with("--auto=") or a == "--film": scripted = true
	# Тесты и съёмка без явной темы идут в обычной.
	if scripted and not "--theme=" in " ".join(OS.get_cmdline_user_args()): GameTheme.id = "classic"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--auto="): auto_speed = a.get_slice("=", 1).to_float()
	_environment()
	add_child(Track.new())
	truck = Truck.new()
	truck.position = Vector3(Track.center_x(0), Track.road_y(0) + 0.35, 0)
	add_child(truck)
	_load_melons()
	cam = Camera3D.new()
	cam.fov = 62
	cam.far = 420
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(cam)
	cam.position = truck.position + Vector3(0, 5.2, -9.0)
	hud = Hud.new()
	add_child(hud)
	hud.restart.connect(func(): get_tree().reload_current_scene())
	hud.themes.connect(func():
		GameTheme.picked = false
		get_tree().reload_current_scene())
	hud.theme_picked.connect(func(id: String):
		GameTheme.pick(id)
		get_tree().reload_current_scene())
	waiting = not scripted and not GameTheme.picked
	if waiting: hud.show_themes()
	else: hud.shout(hud.t("go_" + GameTheme.cargo()))
	if "--film" in OS.get_cmdline_user_args(): hud.hide_pads()
	for n in ["engine", "splat", "win", "fail"]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://audio/%s.wav" % _sound(n))
		add_child(p)
		_snd[n] = p
	_snd.splat.max_polyphony = 6
	_snd.engine.volume_db = -14
	_snd.engine.finished.connect(_snd.engine.play)
	_snd.engine.play()
	for i in 6: _burst.append(_make_burst())

func _sound(n: String) -> String:
	if GameTheme.wagon(): return {"engine": "hooves", "splat": "clank"}.get(n, n)
	return n

func _environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_color = GameTheme.col("sun")
	sun.light_energy = GameTheme.num("sun_power")
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 45
	add_child(sun)
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = GameTheme.col("sky_top")
	sky.sky_horizon_color = GameTheme.col("sky_low")
	sky.ground_horizon_color = GameTheme.col("ground_low")
	sky.ground_bottom_color = GameTheme.col("ground")
	e.sky = Sky.new()
	e.sky.sky_material = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = GameTheme.col("ambient")
	e.ambient_light_energy = GameTheme.num("ambient_power")
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_light_color = GameTheme.col("fog")
	e.fog_density = GameTheme.num("fog_power")
	e.fog_sky_affect = 0.15
	var w := WorldEnvironment.new()
	w.environment = e
	add_child(w)

func _load_melons() -> void:
	# Слоями 4×5 в кузове; верхний слой выше бортов — его и легко растерять.
	for i in MELONS:
		var m := Melon.new()
		m.truck = truck
		var layer := i / 20
		var j := i % 20
		var cell := Vector3((j % 4 - 1.5) * 0.47, 0.18 + layer * 0.42, (j / 4 - 2.0) * 0.48)
		if layer > 0: cell = Vector3((j % 3 - 1.0) * 0.5, cell.y, (j / 3 - 1.5) * 0.5)
		m.position = truck.position + Truck.BED_CENTER + cell
		m.lost.connect(_on_lost)
		add_child(m)
		melons.append(m)

func _on_lost(at: Vector3) -> void:
	if over: return
	left -= 1
	hud.bump_count()
	_shake = minf(_shake + 0.25, 0.8)
	var b := _burst[_burst_i]
	_burst_i = (_burst_i + 1) % _burst.size()
	b.global_position = at
	b.restart()
	_snd.splat.pitch_scale = randf_range(0.85, 1.2)
	_snd.splat.play()
	if DisplayServer.is_touchscreen_available(): Input.vibrate_handheld(35)
	if left == 0: _finish("lost")

func _make_burst() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 18
	p.lifetime = 0.8
	p.direction = Vector3.UP
	p.spread = 70
	p.initial_velocity_min = 2.5
	p.initial_velocity_max = 6.0
	p.gravity = Vector3(0, -14, 0)
	var m := BoxMesh.new()
	m.size = Vector3.ONE * 0.13
	m.material = Track.flat(GameTheme.col("burst"), 0.4)
	p.mesh = m
	add_child(p)
	return p

func _physics_process(delta: float) -> void:
	if waiting:
		truck.throttle = 0.0
		return
	if over:
		truck.throttle = -1.0 if truck.forward_speed() > 1.0 else 0.0
		truck.turn = 0.0
		return
	if auto_speed > 0.0:
		_autopilot()
	else:
		truck.throttle = hud.pedal
		truck.turn = hud.steer
	_flip_time = _flip_time + delta if truck.is_flipped() else 0.0
	var z := truck.global_position.z
	if _flip_time > 1.5 or truck.global_position.y < Track.road_y(z) - 25.0: _finish("flip")
	elif z > Track.LENGTH: _finish("done")

func _autopilot() -> void:
	var p := truck.global_position
	var ahead := p.z + 7.0 + truck.forward_speed() * 0.6
	var to := truck.to_local(Vector3(Track.center_x(ahead), p.y, ahead))
	truck.turn = clampf(atan2(to.x, to.z) * 4.0, -1.0, 1.0)
	truck.throttle = clampf((auto_speed - truck.forward_speed()) * 0.6, -1.0, 1.0)

static func stars_for(n: int, total: int) -> int:
	var r := float(n) / total
	return 3 if r >= 0.9 else 2 if r >= 0.6 else 1 if r >= 0.3 else 0

func _finish(kind: String) -> void:
	if over: return
	over = true
	var s := stars_for(left, MELONS) if kind == "done" else 0
	hud.show_result(kind, left, MELONS, s)
	_snd["win" if s > 0 else "fail"].play()
	finished.emit(kind, left, s)

func _process(delta: float) -> void:
	var t := truck.get_global_transform_interpolated()
	var fwd := Vector3(t.basis.z.x, 0, t.basis.z.z).normalized()
	var goal := t.origin - fwd * 7.6 + Vector3.UP * 5.0
	goal.y = maxf(goal.y, Track.height(goal.x, goal.z) + 1.5)
	cam.position = cam.position.lerp(goal, 1.0 - exp(-5.0 * delta))
	cam.look_at(t.origin + fwd * 3.0 + Vector3.UP * 1.0)
	_shake = maxf(_shake - delta * 1.8, 0.0)
	cam.h_offset = randf_range(-1, 1) * _shake * _shake * 0.35
	cam.v_offset = randf_range(-1, 1) * _shake * _shake * 0.35
	var v := absf(truck.forward_speed())
	cam.fov = lerpf(cam.fov, 60.0 + v * 0.8, 1.0 - exp(-3.0 * delta))
	_snd.engine.pitch_scale = 0.7 + v / Truck.MAX_SPEED * 1.1 + maxf(truck.throttle, 0.0) * 0.15
	hud.set_state(left, MELONS, truck.global_position.z, v * 3.6)
