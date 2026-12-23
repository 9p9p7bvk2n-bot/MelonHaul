class_name Hud
extends CanvasLayer

signal restart
signal themes
signal theme_picked(id: String)
const TEXT := {
	"en": {"melons": "MELONS", "knights": "KNIGHTS", "candies": "CANDIES", "go_melons": "Deliver the melons!", "go_knights": "Deliver the knights!", "go_candies": "Deliver the candies!", "pick": "CHOOSE A WORLD", "classic": "Classic", "light": "Light Fantasy", "dark": "Dark Fantasy", "candy": "Candy Land", "themes": "WORLDS", "done": "DELIVERED!", "flip": "WRECKED!", "again": "PLAY AGAIN", "lost": "ALL GONE!"},
	"ru": {"melons": "АРБУЗЫ", "knights": "РЫЦАРИ", "candies": "КОНФЕТЫ", "go_melons": "Довези арбузы!", "go_knights": "Довези рыцарей!", "go_candies": "Довези конфеты!", "pick": "ВЫБЕРИ МИР", "classic": "Обычный", "light": "Светлое фэнтези", "dark": "Тёмное фэнтези", "candy": "Конфетная страна", "themes": "МИРЫ", "done": "ДОСТАВЛЕНО!", "flip": "АВАРИЯ!", "again": "ЕЩЁ РАЗ", "lost": "ВСЁ РАСТЕРЯЛ!"},
	"uz": {"melons": "TARVUZLAR", "knights": "RITSARLAR", "candies": "KONFETLAR", "go_melons": "Tarvuzlarni yetkazing!", "go_knights": "Ritsarlarni yetkazing!", "go_candies": "Konfetlarni yetkazing!", "pick": "DUNYONI TANLANG", "classic": "Oddiy", "light": "Yorug‘ fentezi", "dark": "Qorong‘i fentezi", "candy": "Konfetlar yurti", "themes": "DUNYOLAR", "done": "YETKAZILDI!", "flip": "AVARIYA!", "again": "YANA BIR BOR", "lost": "HAMMASI TUSHIB KETDI!"},
}
var lang := "en"
var steer := 0.0
var pedal := 0.0
var _count: Label
var _speed: Label
var _big: Label
var _bar: ProgressBar
var _panel: PanelContainer
var _title: Label
var _stars: Label
var _result: Label
var _pads := {}
var _touches := {}
var _root: Control

func _ready() -> void:
	var l := OS.get_locale_language()
	if TEXT.has(l): lang = l
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_root = root
	_count = _label(root, 54)
	_count.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_count.offset_top = 70
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.max_value = Track.LENGTH
	root.add_child(_bar)
	_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_bar.offset_left = 60; _bar.offset_right = -60; _bar.offset_top = 150; _bar.offset_bottom = 166
	_bar.add_theme_stylebox_override("background", _style(Color(0, 0, 0, 0.35), 8))
	_bar.add_theme_stylebox_override("fill", _style(Color("ffd23f"), 8))
	_speed = _label(root, 34)
	_speed.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_speed.offset_top = 176
	_big = _label(root, 60)
	_big.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_big.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_big.offset_left = 0; _big.offset_right = 0; _big.offset_top = 300
	_pad(root, "left", "◀", 24, false, Color("2b2d36"))
	_pad(root, "right", "▶", 190, false, Color("2b2d36"))
	_pad(root, "brake", "■", 190, true, Color("c62828"))
	_pad(root, "gas", "▲", 24, true, Color("2e9e4f"))
	_build_panel(root)

func t(k: String) -> String: return TEXT[lang][k]

func _style(c: Color, r: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	return s

func _label(p: Node, size: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("outline_size", 14)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	return l

func _pad(root: Control, id: String, sym: String, x: float, from_right: bool, color: Color) -> void:
	var p := Panel.new()
	color.a = 0.62
	p.add_theme_stylebox_override("panel", _style(color, 36))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	p.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT if from_right else Control.PRESET_BOTTOM_LEFT)
	p.offset_left = -x - 150 if from_right else x
	p.offset_right = p.offset_left + 150
	p.offset_top = -260; p.offset_bottom = -90
	var l := _label(p, 64)
	l.text = sym
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pads[id] = p

func _build_panel(root: Control) -> void:
	_panel = PanelContainer.new()
	var s := _style(Color(0.1, 0.11, 0.16, 0.93), 40)
	s.set_content_margin_all(44)
	_panel.add_theme_stylebox_override("panel", s)
	root.add_child(_panel)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 26)
	_panel.add_child(v)
	_title = _label(v, 54)
	_stars = _label(v, 96)
	_stars.add_theme_color_override("font_color", Color("ffd23f"))
	_result = _label(v, 44)
	_button(v, t("again"), Color("2e9e4f"), func(): restart.emit())
	_button(v, t("themes"), Color("4a5068"), func(): themes.emit())
	_panel.hide()

func _button(p: Node, text: String, color: Color, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(540, 120)
	b.add_theme_font_size_override("font_size", 46)
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(st, Color.WHITE)
	for st in ["normal", "hover", "focus"]: b.add_theme_stylebox_override(st, _style(color, 30))
	b.add_theme_stylebox_override("pressed", _style(color.darkened(0.25), 30))
	b.pressed.connect(action)
	p.add_child(b)

## Стартовый экран: за ним видна трасса последней выбранной темы.
func show_themes() -> void:
	hide_pads()
	for n: Control in [_count, _bar, _speed]: n.hide()
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.05, 0.1, 0.45)
	_root.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var c := CenterContainer.new()
	dim.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 28)
	c.add_child(v)
	_label(v, 92).text = "Melon Haul"
	_label(v, 44).text = t("pick")
	for id: String in GameTheme.ORDER:
		_button(v, t(id), Color(GameTheme.DATA[id].button), func(): theme_picked.emit(id))

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: _touches[e.index] = e.position
		else: _touches.erase(e.index)
	elif e is InputEventScreenDrag:
		_touches[e.index] = e.position

func _held(id: String) -> bool:
	var r: Rect2 = _pads[id].get_global_rect().grow(8)
	for p in _touches.values():
		if r.has_point(p): return true
	return false

func _process(_d: float) -> void:
	var k := func(a: Key, b: Key) -> bool: return Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b)
	var on := {
		"left": _held("left") or k.call(KEY_A, KEY_LEFT), "right": _held("right") or k.call(KEY_D, KEY_RIGHT),
		"gas": _held("gas") or k.call(KEY_W, KEY_UP), "brake": _held("brake") or k.call(KEY_S, KEY_DOWN)}
	for id in on: _pads[id].modulate = Color(1.5, 1.5, 1.5) if on[id] else Color.WHITE
	steer = float(on.left) - float(on.right)
	pedal = -1.0 if on.brake else float(on.gas)

func set_state(left: int, total: int, z: float, kmh: float) -> void:
	_count.text = "%s  %d / %d" % [t(GameTheme.cargo()), left, total]
	_bar.value = z
	_speed.text = "%d km/h" % roundi(kmh)

## Для съёмки роликов: кнопки в кадре не нужны.
func hide_pads() -> void:
	for p in _pads.values(): p.hide()

func bump_count() -> void:
	_count.pivot_offset = _count.size / 2
	_count.modulate = Color("ff6b5e")
	var tw := create_tween().set_parallel()
	_count.scale = Vector2.ONE * 1.25
	tw.tween_property(_count, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_count, "modulate", Color.WHITE, 0.35)

func shout(text: String) -> void:
	_big.text = text
	_big.modulate.a = 1.0
	create_tween().tween_property(_big, "modulate:a", 0.0, 0.8).set_delay(1.8)

func show_result(kind: String, left: int, total: int, stars: int) -> void:
	_title.text = t(kind)
	_stars.text = "★".repeat(stars) + "☆".repeat(3 - stars)
	_result.text = "%s  %d / %d" % [t(GameTheme.cargo()), left, total]
	for p in _pads.values(): p.hide()
	_panel.show()
	_panel.reset_size()
	_panel.pivot_offset = _panel.size / 2
	_panel.scale = Vector2.ONE * 0.3
	create_tween().tween_property(_panel, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
