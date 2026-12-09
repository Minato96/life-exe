class_name UITheme
extends RefCounted

## LIFE.EXE — Warm Twilight Diorama Design System
## Replaces cold SaaS navy wireframes with warm obsidian-plum surfaces,
## candlelight gold accents, sunlit parchment typography, and borderless depth.

const BG := Color("#0F0E15")
const BG_2 := Color("#16141F")
const PANEL := Color("#1C1927")
const PANEL_2 := Color("#252133")
const PANEL_WARM := Color("#231D24")
const BORDER := Color("#332D44")
const HAIRLINE := Color(1.0, 0.94, 0.84, 0.08)
const HAIRLINE_GOLD := Color(0.95, 0.72, 0.34, 0.28)
const TEXT := Color("#FAF4E8")
const MUTED := Color("#ABA3BD")
const DIM := Color("#7E7692")
const ACCENT := Color("#5ED6A8")
const ACCENT_DARK := Color("#1A1308")
const GOLD := Color("#F2B857")
const GOLD_BRIGHT := Color("#FFD27E")
const GOLD_LIP := Color("#B87B24")
const IVORY := Color("#F4E7D1")
const CORAL := Color("#EE7B72")
const BLUE := Color("#7DB5F0")
const PURPLE := Color("#B89BF2")


static func build(space_font: Font, plex_font: Font, serif_font: Font = null) -> Theme:
	var theme := Theme.new()
	var body := FontVariation.new()
	body.base_font = space_font
	body.variation_opentype = {"wght": 500.0}
	var display := FontVariation.new()
	display.base_font = space_font
	display.variation_opentype = {"wght": 700.0}
	var display_med := FontVariation.new()
	display_med.base_font = space_font
	display_med.variation_opentype = {"wght": 600.0}
	var mono := FontVariation.new()
	mono.base_font = plex_font
	mono.variation_opentype = {"wght": 500.0}
	var serif: Font = serif_font if serif_font != null else space_font
	theme.default_font = body
	theme.default_font_size = 26

	# Labels — editorial serif titles, warm readable sans body, crisp mono numerals
	theme.set_font("font", "Label", body)
	theme.set_font_size("font_size", "Label", 28)
	theme.set_color("font_color", "Label", TEXT)
	theme.set_font("normal_font", "RichTextLabel", body)
	theme.set_font_size("normal_font_size", "RichTextLabel", 24)
	theme.set_color("default_color", "RichTextLabel", MUTED)
	theme.set_stylebox("normal", "RichTextLabel", StyleBoxEmpty.new())
	theme.set_color("font_shadow_color", "Label", Color(0.03, 0.02, 0.06, 0.35))
	theme.set_constant("shadow_offset_x", "Label", 0)
	theme.set_constant("shadow_offset_y", "Label", 2)

	theme.set_font("font", "H1", serif)
	theme.set_font_size("font_size", "H1", 84)
	theme.set_color("font_color", "H1", TEXT)

	theme.set_font("font", "H2", serif)
	theme.set_font_size("font_size", "H2", 52)
	theme.set_color("font_color", "H2", TEXT)

	theme.set_font("font", "H3", display_med)
	theme.set_font_size("font_size", "H3", 32)
	theme.set_color("font_color", "H3", TEXT)

	theme.set_font("font", "Quote", serif)
	theme.set_font_size("font_size", "Quote", 34)
	theme.set_color("font_color", "Quote", IVORY)

	theme.set_font("font", "SerifSmall", serif)
	theme.set_font_size("font_size", "SerifSmall", 30)
	theme.set_color("font_color", "SerifSmall", TEXT)

	theme.set_font("font", "Overline", display_med)
	theme.set_font_size("font_size", "Overline", 18)
	theme.set_color("font_color", "Overline", GOLD)

	theme.set_font("font", "Muted", body)
	theme.set_font_size("font_size", "Muted", 24)
	theme.set_color("font_color", "Muted", MUTED)

	theme.set_font("font", "Tiny", body)
	theme.set_font_size("font_size", "Tiny", 20)
	theme.set_color("font_color", "Tiny", MUTED)

	theme.set_font("font", "Mono", mono)
	theme.set_font_size("font_size", "Mono", 27)
	theme.set_color("font_color", "Mono", TEXT)

	theme.set_font("font", "MonoSmall", mono)
	theme.set_font_size("font_size", "MonoSmall", 22)
	theme.set_color("font_color", "MonoSmall", MUTED)

	theme.set_font("font", "Money", mono)
	theme.set_font_size("font_size", "Money", 46)
	theme.set_color("font_color", "Money", TEXT)

	theme.set_font("font", "Cash", mono)
	theme.set_font_size("font_size", "Cash", 60)
	theme.set_color("font_color", "Cash", ACCENT)

	theme.set_font("font", "Accent", display_med)
	theme.set_font_size("font_size", "Accent", 23)
	theme.set_color("font_color", "Accent", ACCENT)

	# Surfaces — soft layered elevation instead of wireframe borders
	theme.set_stylebox("panel", "PanelContainer", _surface(PANEL, HAIRLINE, 24, 0, 10))
	theme.set_stylebox("panel", "Card", _surface(PANEL, HAIRLINE, 26, 22, 14))
	theme.set_stylebox("panel", "ArtCard", _surface(PANEL, HAIRLINE, 28, 0, 18))
	theme.set_stylebox("panel", "PanelSunken", _surface(Color(0.08, 0.07, 0.12, 0.72), Color(1, 1, 1, 0.04), 18, 16, 0))
	theme.set_stylebox("panel", "PanelAccent", _surface(Color("#162825"), Color(0.37, 0.84, 0.66, 0.22), 22, 18, 8))
	theme.set_stylebox("panel", "PanelGold", _surface(Color("#282118"), HAIRLINE_GOLD, 22, 18, 10))
	theme.set_stylebox("panel", "PanelCoral", _surface(Color("#2A1B20"), Color(0.93, 0.48, 0.45, 0.26), 22, 18, 8))
	theme.set_stylebox("panel", "Toast", _surface(Color(0.14, 0.12, 0.20, 0.96), HAIRLINE_GOLD, 20, 16, 14))
	theme.set_stylebox("panel", "Modal", _surface(Color("#171421"), HAIRLINE, 30, 24, 24))
	theme.set_stylebox("panel", "NavBar", _surface(Color(0.11, 0.10, 0.16, 0.96), HAIRLINE, 28, 6, 16))
	theme.set_stylebox("panel", "Chip", _pill(Color(0.10, 0.09, 0.15, 0.84), HAIRLINE_GOLD, 18, 14, 6))
	theme.set_stylebox("panel", "ChipMuted", _pill(Color(0.14, 0.12, 0.20, 0.85), Color(1, 1, 1, 0.06), 16, 12, 6))
	theme.set_stylebox("panel", "Glass", _surface(Color(0.09, 0.08, 0.14, 0.88), HAIRLINE, 26, 18, 18))

	# Tactile game buttons
	_tactile_button(theme, "", Color("#272336"), Color("#322D45"), Color("#1E1A2A"), Color("#181523"), TEXT)
	_tactile_button(theme, "PrimaryButton", GOLD, GOLD_BRIGHT, Color("#DDA140"), GOLD_LIP, ACCENT_DARK)
	_tactile_button(theme, "GoldButton", GOLD, GOLD_BRIGHT, Color("#DDA140"), GOLD_LIP, ACCENT_DARK)
	_tactile_button(theme, "SecondaryButton", Color("#282438"), Color("#342F48"), Color("#1E1B2B"), Color("#161321"), TEXT)
	_tactile_button(theme, "GhostButton", Color(0.16, 0.14, 0.22, 0.55), Color(0.22, 0.19, 0.30, 0.85), Color(0.12, 0.11, 0.18, 0.85), Color(0, 0, 0, 0), IVORY)
	_tactile_button(theme, "DangerButton", Color("#3E2027"), Color("#522A33"), Color("#2E161C"), Color("#231015"), CORAL)
	_tactile_button(theme, "ChoiceButton", Color("#242033"), Color("#302B43"), Color("#1B1827"), Color("#14121E"), TEXT)

	# Floating Nav Dock buttons (no boxy borders!)
	var nav_idle := _surface(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 22, 0, 0, 0)
	var nav_hover := _surface(Color(1.0, 0.94, 0.85, 0.05), Color(0, 0, 0, 0), 22, 0, 0, 0)
	var nav_active := _surface(Color(0.95, 0.72, 0.34, 0.16), Color(0.95, 0.72, 0.34, 0.30), 22, 0, 0, 1)
	for st in ["normal", "pressed", "disabled"]:
		theme.set_stylebox(st, "NavButton", nav_idle)
	theme.set_stylebox("hover", "NavButton", nav_hover)
	for st in ["normal", "hover", "pressed", "disabled"]:
		theme.set_stylebox(st, "NavActive", nav_active)
	theme.set_color("font_color", "NavButton", DIM)
	theme.set_color("font_color", "NavActive", GOLD)

	# Origin selection cards (image-forward tactile cards)
	for variant in ["OriginCard", "OriginCardSelected"]:
		theme.set_font("font", variant, body)
		theme.set_font_size("font_size", variant, 26)
		theme.set_color("font_color", variant, TEXT)
		theme.set_color("font_hover_color", variant, TEXT)
		theme.set_color("font_pressed_color", variant, TEXT)
		theme.set_constant("outline_size", variant, 0)
		var origin_normal := _surface(PANEL, HAIRLINE, 26, 0, 12, 1)
		var origin_hover := _surface(PANEL_2, HAIRLINE_GOLD, 26, 0, 14, 1)
		var origin_selected := _surface(Color("#251F2B"), GOLD, 26, 0, 18, 2)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			var style := origin_normal
			if variant == "OriginCardSelected":
				style = origin_selected
			elif state == "hover":
				style = origin_hover
			theme.set_stylebox(state, variant, style)

	theme.set_font("font", "ChoiceButton", body)
	theme.set_font_size("font_size", "ChoiceButton", 26)

	for variation in ["", "PrimaryButton", "SecondaryButton", "GhostButton", "DangerButton", "GoldButton", "NavButton", "NavActive", "ChoiceButton"]:
		var focus := _surface(Color(0, 0, 0, 0), Color(1.0, 0.94, 0.84, 0.25), 18, 8, 0, 1)
		theme.set_stylebox("focus", variation, focus)

	theme.set_constant("outline_size", "Button", 0)
	theme.set_font("font", "Button", display_med)
	theme.set_font_size("font_size", "Button", 27)
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", TEXT)
	theme.set_color("font_pressed_color", "Button", TEXT)
	theme.set_color("font_disabled_color", "Button", DIM)

	for variation in ["PrimaryButton", "GoldButton"]:
		theme.set_font("font", variation, display)
		theme.set_font_size("font_size", variation, 26)
		theme.set_color("font_color", variation, ACCENT_DARK)
		theme.set_color("font_hover_color", variation, ACCENT_DARK)
		theme.set_color("font_pressed_color", variation, ACCENT_DARK)
		theme.set_color("font_disabled_color", variation, Color("#66563D"))

	# Sleek pill progress meters (no harsh borders)
	theme.set_stylebox("background", "ProgressBar", _surface(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 99, 0, 0, 0))
	theme.set_stylebox("fill", "ProgressBar", _surface(ACCENT, Color(0, 0, 0, 0), 99, 0, 0, 0))
	theme.set_stylebox("background", "EnergyBar", _surface(Color(1, 1, 1, 0.09), Color(0, 0, 0, 0), 99, 0, 0, 0))
	theme.set_stylebox("fill", "EnergyBar", _surface(GOLD, Color(0, 0, 0, 0), 99, 0, 0, 0))
	theme.set_stylebox("background", "MoodBar", _surface(Color(1, 1, 1, 0.08), Color(0, 0, 0, 0), 99, 0, 0, 0))
	theme.set_stylebox("fill", "MoodBar", _surface(CORAL, Color(0, 0, 0, 0), 99, 0, 0, 0))

	# LineEdit
	var le := _surface(Color("#12101A"), HAIRLINE, 18, 18, 0, 1)
	theme.set_stylebox("normal", "LineEdit", le)
	var le_focus := _surface(Color("#14111E"), GOLD, 18, 18, 0, 2)
	theme.set_stylebox("focus", "LineEdit", le_focus)
	theme.set_font("font", "LineEdit", display_med)
	theme.set_font_size("font_size", "LineEdit", 32)
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_color("font_placeholder_color", "LineEdit", DIM)
	theme.set_color("caret_color", "LineEdit", GOLD)
	theme.set_constant("minimum_character_width", "LineEdit", 8)

	# Quiet scrollbars
	var grabber := _surface(Color(1, 0.94, 0.85, 0.16), Color(0, 0, 0, 0), 6, 0, 0, 0)
	var grabber_hl := _surface(GOLD, Color(0, 0, 0, 0), 6, 0, 0, 0)
	theme.set_stylebox("scroll", "VScrollBar", _surface(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0, 0, 0))
	theme.set_stylebox("grabber", "VScrollBar", grabber)
	theme.set_stylebox("grabber_highlight", "VScrollBar", grabber_hl)
	theme.set_stylebox("grabber_pressed", "VScrollBar", grabber_hl)

	# Delicate hairlines
	theme.set_stylebox("separator", "HSeparator", _surface(HAIRLINE, Color(0, 0, 0, 0), 0, 0, 0, 0))
	theme.set_constant("separation", "HSeparator", 1)
	theme.set_stylebox("separator", "VSeparator", _surface(HAIRLINE, Color(0, 0, 0, 0), 0, 0, 0, 0))

	# Tooltips
	theme.set_stylebox("panel", "TooltipPanel", _surface(Color("#15121F"), HAIRLINE_GOLD, 12, 10, 8, 1))
	theme.set_font("font", "TooltipLabel", body)
	theme.set_font_size("font_size", "TooltipLabel", 20)
	theme.set_color("font_color", "TooltipLabel", TEXT)

	for variation in ["H1", "H2", "H3", "Quote", "SerifSmall", "Overline", "Muted", "Tiny", "Mono", "MonoSmall", "Money", "Cash", "Accent"]:
		theme.set_type_variation(variation, "Label")
	for variation in ["PrimaryButton", "SecondaryButton", "GhostButton", "DangerButton", "GoldButton", "NavButton", "NavActive", "ChoiceButton", "OriginCard", "OriginCardSelected"]:
		theme.set_type_variation(variation, "Button")
	for variation in ["Card", "PanelSunken", "PanelAccent", "PanelGold", "PanelCoral", "Toast", "Modal", "NavBar", "ArtCard", "Chip", "ChipMuted", "Glass"]:
		theme.set_type_variation(variation, "PanelContainer")
	for variation in ["EnergyBar", "MoodBar"]:
		theme.set_type_variation(variation, "ProgressBar")
	return theme


static func _tactile_button(theme: Theme, variation: String, normal: Color, hover: Color, pressed: Color, lip: Color, font_color: Color) -> void:
	var type_name := variation if not variation.is_empty() else "Button"
	var has_lip := lip.a > 0.05
	var n_sb := _button_sb(normal, lip if has_lip else HAIRLINE, 18, 18, 3 if has_lip else 1, 6 if has_lip else 0)
	var h_sb := _button_sb(hover, lip.lightened(0.08) if has_lip else HAIRLINE_GOLD, 18, 18, 3 if has_lip else 1, 8 if has_lip else 0)
	var p_sb := _button_sb(pressed, lip if has_lip else HAIRLINE, 18, 18, 1, 2)
	var d_sb := _button_sb(Color(normal.r * 0.45 + 0.08, normal.g * 0.45 + 0.07, normal.b * 0.45 + 0.10, 0.65), Color(1, 1, 1, 0.05), 18, 18, 1, 0)
	theme.set_stylebox("normal", type_name, n_sb)
	theme.set_stylebox("hover", type_name, h_sb)
	theme.set_stylebox("pressed", type_name, p_sb)
	theme.set_stylebox("disabled", type_name, d_sb)
	if type_name != "Button":
		theme.set_font("font", type_name, theme.default_font)
		theme.set_font_size("font_size", type_name, 26)
		theme.set_color("font_color", type_name, font_color)
		theme.set_color("font_hover_color", type_name, font_color)
		theme.set_color("font_pressed_color", type_name, font_color)
		theme.set_color("font_disabled_color", type_name, font_color.darkened(0.42))
		theme.set_constant("outline_size", type_name, 0)


static func _button_sb(bg: Color, lip: Color, radius: int, margin: int, bottom_lip: int, shadow: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = lip
	sb.border_width_bottom = bottom_lip
	if bottom_lip <= 1:
		sb.set_border_width_all(bottom_lip)
	else:
		sb.border_width_top = 1
		sb.border_width_left = 0
		sb.border_width_right = 0
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = margin
	sb.content_margin_right = margin
	sb.content_margin_top = int(margin * 0.75)
	sb.content_margin_bottom = int(margin * 0.75)
	if shadow > 0:
		sb.shadow_color = Color(0.02, 0.01, 0.05, 0.36)
		sb.shadow_size = shadow
		sb.shadow_offset = Vector2(0, 4)
	sb.anti_aliasing = true
	return sb


static func _surface(bg: Color, border: Color, radius: int, margin: int = 0, shadow: int = 0, border_width: int = 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	if border_width > 0 and border.a > 0.0:
		sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	if margin > 0:
		sb.content_margin_left = margin
		sb.content_margin_right = margin
		sb.content_margin_top = margin
		sb.content_margin_bottom = margin
	if shadow > 0:
		sb.shadow_color = Color(0.02, 0.01, 0.05, 0.42)
		sb.shadow_size = shadow
		sb.shadow_offset = Vector2(0, 6)
	sb.anti_aliasing = true
	return sb


static func _pill(bg: Color, border: Color, radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	sb.anti_aliasing = true
	return sb
