extends SceneTree
## Автопилот проезжает трассу: godot --headless --fixed-fps 60 --path . -s tests/test_run.gd -- --auto=11
var main: Node
var t := 0.0
var settled := false
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	main.finished.connect(func(kind, left, stars):
		print("RESULT kind=%s melons=%d stars=%d time=%.1f" % [kind, left, stars, t])
		quit(0))
func _physics_process(d: float) -> bool:
	t += d
	if fmod(t, 5.0) < d:
		print("t=%.0f z=%.0f v=%.1f left=%d up=%.2f dx=%.1f" % [t, main.truck.position.z, main.truck.forward_speed(), main.left, main.truck.global_basis.y.y, main.truck.position.x - Track.center_x(main.truck.position.z)])
	if t > 150.0:
		print("RESULT kind=timeout"); quit(1)
	return false
