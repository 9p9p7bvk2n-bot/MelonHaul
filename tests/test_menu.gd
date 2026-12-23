extends SceneTree
## Меню тем: выбор запускает заезд, «Миры» возвращает к выбору, тема сохраняется.
## godot --headless --path . -s tests/test_menu.gd
var bad := 0
func check(ok: bool, what: String) -> void:
	if not ok: bad += 1
	print("ok  " if ok else "FAIL", " ", what)
func wait(n: int) -> void:
	for i in n: await physics_frame
func _initialize() -> void:
	var th: GDScript = load("res://scripts/game_theme.gd")
	change_scene_to_file("res://main.tscn")
	await wait(20)
	check(current_scene.waiting, "на старте открыт выбор темы")
	for id in ["classic", "light", "dark", "candy"]:
		current_scene.hud.theme_picked.emit(id)
		await wait(20)
		check(th.id == id and not current_scene.waiting, id + ": заезд начался")
		current_scene._finish("lost")
		await wait(5)
		check(current_scene.hud._panel.visible, id + ": окно итога")
		current_scene.hud.restart.emit()
		await wait(20)
		check(th.id == id and not current_scene.waiting and not current_scene.over, id + ": ещё раз в том же мире")
		current_scene.hud.themes.emit()
		await wait(20)
		check(current_scene.waiting, id + ": возврат к выбору")
	th.id = "classic"
	th.load_saved()
	check(th.id == "candy", "тема сохранилась")
	for lang in ["en", "ru", "uz"]:
		for key in current_scene.hud.TEXT.en: 
			if not current_scene.hud.TEXT[lang].has(key): check(false, lang + " " + key)
	print("RESULT bad=", bad)
	quit(1 if bad else 0)
