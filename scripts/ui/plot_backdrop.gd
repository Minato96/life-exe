class_name PlotBackdrop
extends Control

## Native, asset-friendly backdrop for isometric business tiles. Draws a deep
## navy field, a faint property-plan grid and a soft accent glow behind the
## transparent Kenney diorama.

var accent: Color = Color("#5BF0C2")


func setup(color: Color) -> void:
	accent = color
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, Color("#0A111C"))
	# Isometric plan lines at 30 degrees.
	var grid := Color(accent.r, accent.g, accent.b, 0.045)
	var step := 46.0
	for i in range(-10, 26):
		var x := i * step
		draw_line(Vector2(x, 0), Vector2(x + size.y * 0.58, size.y), grid, 1.0)
		draw_line(Vector2(x, 0), Vector2(x - size.y * 0.58, size.y), grid, 1.0)
	# Soft accent halo behind the diorama.
	var center := Vector2(size.x * 0.5, size.y * 0.58)
	for i in range(8, 0, -1):
		var radius := 70.0 + i * 34.0
		var alpha := 0.008 + (8 - i) * 0.003
		draw_circle(center, radius, Color(accent.r, accent.g, accent.b, alpha))
		# draw_circle is opaque blending; subtle layering still reads as a glow.
	# A quiet horizon line.
	draw_line(Vector2(24, size.y - 1), Vector2(size.x - 24, size.y - 1), Color(accent.r, accent.g, accent.b, 0.18), 1.0)
