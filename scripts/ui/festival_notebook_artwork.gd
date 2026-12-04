class_name FestivalNotebookArtwork
extends Control
## Small festival vignette drawn in the existing dark wood and brass palette.

var card_index := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	var inset := GameBalance.get_number("ui_notebook_art_inset")
	var scene := bounds.grow(-inset)
	var ink := ControlsDiagram.INK
	var gold := ControlsDiagram.GOLD
	var paper := ControlsDiagram.PAPER
	draw_rect(bounds, Color("#271E17"))
	draw_rect(bounds, Color("#9A7440"), false, GameBalance.get_int("ui_notebook_art_frame_width"))
	draw_rect(scene, Color("#34271D"))
	draw_rect(Rect2(scene.position, Vector2(scene.size.x, scene.size.y * 0.56)), Color("#493522"))
	var sun_center := Vector2(scene.position.x + scene.size.x * 0.77, scene.position.y + scene.size.y * 0.23)
	draw_circle(sun_center, scene.size.y * 0.11, gold)
	var ridge := PackedVector2Array([
		Vector2(scene.position.x, scene.position.y + scene.size.y * 0.56),
		Vector2(scene.position.x + scene.size.x * 0.24, scene.position.y + scene.size.y * 0.37),
		Vector2(scene.position.x + scene.size.x * 0.42, scene.position.y + scene.size.y * 0.54),
		Vector2(scene.position.x + scene.size.x * 0.61, scene.position.y + scene.size.y * 0.36),
		Vector2(scene.position.x + scene.size.x, scene.position.y + scene.size.y * 0.55),
		Vector2(scene.end.x, scene.end.y),
		Vector2(scene.position.x, scene.end.y),
	])
	draw_colored_polygon(ridge, Color("#6A5034"))
	var ground_y := scene.position.y + scene.size.y * 0.67
	draw_rect(Rect2(scene.position.x, ground_y, scene.size.x, scene.end.y - ground_y), Color("#2B2119"))
	_draw_arena_rails(scene, ground_y, gold)
	if card_index == 2:
		_draw_drum(scene, ground_y, gold, paper)
	else:
		_draw_buffalo(scene, ground_y, ink, gold, paper)
	if card_index == 1:
		_draw_procession_lanterns(scene, gold)
	else:
		_draw_festival_flag(scene, gold, paper)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(scene.position.x + scene.size.x * 0.07, scene.position.y + scene.size.y * 0.14), Language.t("HỘI ĐỒ SƠN"), HORIZONTAL_ALIGNMENT_LEFT, -1, GameBalance.get_int("ui_notebook_art_label_size"), gold)
	draw_string(font, Vector2(scene.position.x + scene.size.x * 0.07, scene.end.y - scene.size.y * 0.06), Language.t("PHẦN LỄ · PHẦN HỘI"), HORIZONTAL_ALIGNMENT_LEFT, -1, GameBalance.get_int("ui_notebook_art_label_size"), paper)


func _draw_arena_rails(scene: Rect2, ground_y: float, color: Color) -> void:
	var rail_y := ground_y + scene.size.y * 0.1
	for fraction in [0.14, 0.27, 0.73, 0.86]:
		var x : float = scene.position.x + scene.size.x * fraction
		draw_line(Vector2(x, ground_y - scene.size.y * 0.09), Vector2(x, scene.end.y), color, GameBalance.get_number("ui_notebook_art_line_width"), true)
	for fraction in [0.0, 0.12]:
		var y :  float = rail_y + scene.size.y * fraction
		draw_line(Vector2(scene.position.x + scene.size.x * 0.06, y), Vector2(scene.end.x - scene.size.x * 0.06, y), color, GameBalance.get_number("ui_notebook_art_line_width"), true)


func _draw_buffalo(scene: Rect2, ground_y: float, ink: Color, gold: Color, paper: Color) -> void:
	var center := Vector2(scene.position.x + scene.size.x * 0.49, ground_y + scene.size.y * 0.14)
	var dimensions := scene.size
	draw_circle(center + Vector2(-dimensions.x * 0.025, 0.0), dimensions.y * 0.105, ink)
	draw_circle(center + Vector2(dimensions.x * 0.085, -dimensions.y * 0.025), dimensions.y * 0.075, ink)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-dimensions.x * 0.02, -dimensions.y * 0.065),
		center + Vector2(dimensions.x * 0.16, -dimensions.y * 0.045),
		center + Vector2(dimensions.x * 0.125, dimensions.y * 0.025),
		center + Vector2(-dimensions.x * 0.09, dimensions.y * 0.04),
	]), ink)
	for hoof in [-0.07, 0.045, 0.13]:
		var x : float = center.x + dimensions.x * hoof
		draw_line(Vector2(x, center.y + dimensions.y * 0.04), Vector2(x - dimensions.x * 0.01, ground_y + dimensions.y * 0.1), ink, dimensions.y * 0.035, true)
	draw_polyline(PackedVector2Array([
		center + Vector2(dimensions.x * 0.05, -dimensions.y * 0.08),
		center + Vector2(dimensions.x * 0.12, -dimensions.y * 0.16),
		center + Vector2(dimensions.x * 0.17, -dimensions.y * 0.1),
	]), paper, dimensions.y * 0.018, true)
	draw_polyline(PackedVector2Array([
		center + Vector2(dimensions.x * 0.13, -dimensions.y * 0.095),
		center + Vector2(dimensions.x * 0.19, -dimensions.y * 0.17),
		center + Vector2(dimensions.x * 0.21, -dimensions.y * 0.09),
	]), gold, dimensions.y * 0.018, true)
	draw_circle(center + Vector2(dimensions.x * 0.12, -dimensions.y * 0.04), dimensions.y * 0.012, gold)


func _draw_drum(scene: Rect2, ground_y: float, gold: Color, paper: Color) -> void:
	var center := Vector2(scene.position.x + scene.size.x * 0.5, ground_y + scene.size.y * 0.08)
	var radius := scene.size.y * 0.17
	draw_rect(Rect2(center.x - radius, center.y - radius * 0.58, radius * 2.0, radius * 1.16), Color("#7A3F2F"))
	draw_circle(center + Vector2(0.0, -radius * 0.58), radius, paper)
	draw_arc(center + Vector2(0.0, -radius * 0.58), radius, 0.0, TAU, 48, gold, GameBalance.get_number("ui_notebook_art_line_width"), true)
	draw_line(center + Vector2(-radius * 1.35, -radius * 1.7), center + Vector2(radius * 1.2, -radius * 1.15), gold, GameBalance.get_number("ui_notebook_art_line_width"), true)


func _draw_festival_flag(scene: Rect2, gold: Color, paper: Color) -> void:
	var pole_x := scene.end.x - scene.size.x * 0.14
	var pole_top := scene.position.y + scene.size.y * 0.18
	var pole_bottom := scene.position.y + scene.size.y * 0.72
	draw_line(Vector2(pole_x, pole_top), Vector2(pole_x, pole_bottom), gold, GameBalance.get_number("ui_notebook_art_line_width"), true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(pole_x, pole_top),
		Vector2(pole_x - scene.size.x * 0.19, pole_top + scene.size.y * 0.035),
		Vector2(pole_x - scene.size.x * 0.12, pole_top + scene.size.y * 0.1),
		Vector2(pole_x, pole_top + scene.size.y * 0.13),
	]), paper)
	draw_line(Vector2(pole_x, pole_top), Vector2(pole_x, pole_top + scene.size.y * 0.13), gold, GameBalance.get_number("ui_notebook_art_line_width"), true)


func _draw_procession_lanterns(scene: Rect2, gold: Color) -> void:
	for fraction in [0.2, 0.32, 0.68, 0.8]:
		var point := Vector2(scene.position.x + scene.size.x * fraction, scene.position.y + scene.size.y * 0.53)
		draw_line(point + Vector2(0.0, -scene.size.y * 0.1), point + Vector2(0.0, -scene.size.y * 0.015), gold, GameBalance.get_number("ui_notebook_art_line_width"), true)
		draw_rect(Rect2(point.x - scene.size.x * 0.018, point.y - scene.size.y * 0.02, scene.size.x * 0.036, scene.size.y * 0.055), gold)
