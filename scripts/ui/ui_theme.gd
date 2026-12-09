class_name UITheme
extends RefCounted

## LIFE.EXE — Sunlit Tactile Toy Game World Design System
## Warm daylight storybook palette (Duolingo × BitLife × Good Pizza Great Pizza):
## crisp ivory cards with 3D bottom lips, chunky full-color toy buttons,
## glossy candy progress bars, and ExtraBold dark-plum ink typography.

const BG := Color("#F6F1E7")
const BG_2 := Color("#EFE7D8")
const PANEL := Color("#FFFDF8")
const PANEL_2 := Color("#FAF4E8")
const PANEL_WARM := Color("#FFFBEB")

const BORDER := Color("#E5D9C5")
const BORDER_LIP := Color("#D6C7B0")
const HAIRLINE := Color("#E5D9C5")
const HAIRLINE_GOLD := Color("#F59E0B")
const SHADOW_WARM := Color(0.55, 0.45, 0.33, 0.18)

const TEXT := Color("#1E1B2E")
const MUTED := Color("#6B647A")
const DIM := Color("#9A92A8")
const IVORY := Color("#1E1B2E")
const ON_COLOR := Color("#FFFFFF")
const ACCENT_DARK := Color("#451A03")

const ACCENT := Color("#22C55E")
const ACCENT_LIP := Color("#15803D")
const ACCENT_PRESS := Color("#16A34A")
const ACCENT_TINT := Color("#DCFCE7")

const GOLD := Color("#F59E0B")
const GOLD_BRIGHT := Color("#FBBF24")
const GOLD_LIP := Color("#B45309")
const GOLD_PRESS := Color("#D97706")
const GOLD_TINT := Color("#FEF3C7")

const BLUE := Color("#3B82F6")
const BLUE_LIP := Color("#1D4ED8")
const BLUE_PRESS := Color("#2563EB")
const BLUE_TINT := Color("#DBEAFE")

const CORAL := Color("#F43F5E")
const CORAL_LIP := Color("#BE123C")
const CORAL_PRESS := Color("#E11D48")
const CORAL_TINT := Color("#FFE4E6")

const PURPLE := Color("#8B5CF6")
const PURPLE_LIP := Color("#6D28D9")
const PURPLE_PRESS := Color("#7C3AED")
const PURPLE_TINT := Color("#EDE9FE")

const TRACK_BG := Color("#EAE0CE")
const TRACK_BORDER := Color("#D9CCB5")

## OpenType 4-byte integer tag for 'wght' ('w'<<24 | 'g'<<16 | 'h'<<8 | 't')
const OT_WGHT := 2003265652


static func _font(base: Font, weight: float) -> FontVariation:
	var fv := FontVariation.new()
	fv.base_font = base
	fv.variation_opentype = {OT_WGHT: weight}
	if weight >= 800.0:
		fv.variation_embolden = 0.30
	elif weight >= 700.0:
		fv.variation_embolden = 0.18
	return fv


static func build(space_font: Font, plex_font: Font, _serif_font: Font = null) -> Theme:
	var theme := Theme.new()
	var body := _font(space_font, 500.0)
	var display_med := _font(space_font, 600.0)
	var display_bold := _font(space_font, 700.0)
	var display_extra := _font(space_font, 800.0)
	var mono := _font(plex_font, 700.0)

	theme.default_font = body
	theme.default_font_size = 26

	# Labels — sharp dark ink on warm sunlit cream, ZERO muddy drop-shadows
	theme.set_font("font", "Label", body)
	theme.set_font_size("font_size", "Label", 26)
	theme.set_color("font_color", "Label", TEXT)
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0))
	theme.set_constant("shadow_offset_x", "Label", 0)
	theme.set_constant("shadow_offset_y", "Label", 0)

	theme.set_font("normal_font", "RichTextLabel", body)
	theme.set_font_size("normal_font_size", "RichTextLabel", 24)
	theme.set_color("default_color", "RichTextLabel", MUTED)
	theme.set_stylebox("normal", "RichTextLabel", StyleBoxEmpty.new())

	theme.set_font("font", "H1", display_extra)
	theme.set_font_size("font_size", "H1", 80)
	theme.set_color("font_color", "H1", TEXT)

	theme.set_font("font", "H2", display_extra)
	theme.set_font_size("font_size", "H2", 42)
	theme.set_color("font_color", "H2", TEXT)

	theme.set_font("font", "H3", display_bold)
	theme.set_font_size("font_size", "H3", 28)
	theme.set_color("font_color", "H3", TEXT)

	theme.set_font("font", "Quote", display_med)
	theme.set_font_size("font_size", "Quote", 30)
	theme.set_color("font_color", "Quote", TEXT)

	theme.set_font("font", "SerifSmall", display_bold)
	theme.set_font_size("font_size", "SerifSmall", 26)
	theme.set_color("font_color", "SerifSmall", TEXT)

	theme.set_font("font", "Overline", display_bold)
	theme.set_font_size("font_size", "Overline", 17)
	theme.set_color("font_color", "Overline", GOLD_LIP)

	theme.set_font("font", "Muted", body)
	theme.set_font_size("font_size", "Muted", 22)
	theme.set_color("font_color", "Muted", MUTED)

	theme.set_font("font", "Tiny", display_med)
	theme.set_font_size("font_size", "Tiny", 19)
	theme.set_color("font_color", "Tiny", MUTED)

	theme.set_font("font", "Mono", mono)
	theme.set_font_size("font_size", "Mono", 26)
	theme.set_color("font_color", "Mono", TEXT)

	theme.set_font("font", "MonoSmall", mono)
	theme.set_font_size("font_size", "MonoSmall", 21)
	theme.set_color("font_color", "MonoSmall", MUTED)

	theme.set_font("font", "Money", display_extra)
	theme.set_font_size("font_size", "Money", 44)
	theme.set_color("font_color", "Money", TEXT)

	theme.set_font("font", "Cash", display_extra)
	theme.set_font_size("font_size", "Cash", 54)
	theme.set_color("font_color", "Cash", ACCENT_LIP)

	theme.set_font("font", "Accent", display_bold)
	theme.set_font_size("font_size", "Accent", 22)
	theme.set_color("font_color", "Accent", ACCENT_LIP)

	# Tactile 3D Sunlit Cards — crisp #FFFDF8 with 2px border & 5px bottom lip
	theme.set_stylebox("panel", "PanelContainer", toy_card(PANEL, BORDER, BORDER_LIP, 24, 0, 10))
	theme.set_stylebox("panel", "Card", toy_card(PANEL, BORDER, BORDER_LIP, 24, 20, 10))
	theme.set_stylebox("panel", "ArtCard", toy_card(PANEL, BORDER, BORDER_LIP, 24, 0, 12))
	theme.set_stylebox("panel", "PanelSunken", _surface(PANEL_2, BORDER, 18, 16, 0, 2))
	theme.set_stylebox("panel", "PanelAccent", toy_card(Color("#F0FDF4"), ACCENT, ACCENT_LIP, 24, 18, 8))
	theme.set_stylebox("panel", "PanelGold", toy_card(PANEL_WARM, GOLD, GOLD_PRESS, 24, 18, 10))
	theme.set_stylebox("panel", "PanelCoral", toy_card(Color("#FFF1F2"), CORAL, CORAL_LIP, 24, 18, 8))
	theme.set_stylebox("panel", "Toast", toy_card(PANEL, GOLD, GOLD_PRESS, 20, 16, 12))
	theme.set_stylebox("panel", "Modal", toy_card(PANEL, BORDER, BORDER_LIP, 28, 24, 18))
	theme.set_stylebox("panel", "NavBar", toy_card(PANEL, BORDER, BORDER_LIP, 26, 6, 14))
	theme.set_stylebox("panel", "Chip", _pill(PANEL_WARM, GOLD, 18, 14, 6))
	theme.set_stylebox("panel", "ChipMuted", _pill(PANEL_2, BORDER, 16, 12, 6))
	theme.set_stylebox("panel", "Glass", toy_card(PANEL, BORDER, BORDER_LIP, 24, 16, 12))

	# Chunky 3D-Beveled Tactile Toy Buttons (6px lip -> 2px lip + 4px shift on press!)
	_tactile_button(theme, "", PANEL, PANEL_WARM, PANEL_2, BORDER_LIP, TEXT, display_extra, BORDER, false)
	_tactile_button(theme, "PrimaryButton", GOLD, GOLD_BRIGHT, GOLD_PRESS, GOLD_LIP, ACCENT_DARK, display_extra, Color(0, 0, 0, 0), true)
	_tactile_button(theme, "GoldButton", GOLD, GOLD_BRIGHT, GOLD_PRESS, GOLD_LIP, ACCENT_DARK, display_extra, Color(0, 0, 0, 0), true)
	_tactile_button(theme, "WorkButton", ACCENT, ACCENT.lightened(0.08), ACCENT_PRESS, ACCENT_LIP, ON_COLOR, display_extra, Color(0, 0, 0, 0), true)
	_tactile_button(theme, "StudyButton", BLUE, BLUE.lightened(0.08), BLUE_PRESS, BLUE_LIP, ON_COLOR, display_extra, Color(0, 0, 0, 0), true)
	_tactile_button(theme, "HealthButton", CORAL, CORAL.lightened(0.08), CORAL_PRESS, CORAL_LIP, ON_COLOR, display_extra, Color(0, 0, 0, 0), true)
	_tactile_button(theme, "SocialButton", PURPLE, PURPLE.lightened(0.08), PURPLE_PRESS, PURPLE_LIP, ON_COLOR, display_extra, Color(0, 0, 0, 0), true)
	_tactile_button(theme, "SecondaryButton", PANEL, PANEL_WARM, PANEL_2, BORDER_LIP, TEXT, display_bold, BORDER, false)
	_tactile_button(theme, "ChoiceButton", PANEL, PANEL_WARM, PANEL_2, BORDER_LIP, TEXT, display_bold, BORDER, false)
	_tactile_button(theme, "DangerButton", CORAL_TINT, Color("#FECDD3"), Color("#FDA4AF"), CORAL, CORAL_LIP, display_bold, CORAL, false)
	_tactile_button(theme, "GhostButton", PANEL_2, BG_2, BORDER, BORDER, MUTED, display_bold, BORDER, false)

	# Floating Nav Dock buttons
	var nav_idle := _surface(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 20, 0, 0, 0)
	var nav_hover := _surface(PANEL_2, Color(0, 0, 0, 0), 20, 0, 0, 0)
	var nav_active := _surface(GOLD_TINT, GOLD, 20, 0, 0, 2)
	for st in ["normal", "pressed", "disabled"]:
		theme.set_stylebox(st, "NavButton", nav_idle)
	theme.set_stylebox("hover", "NavButton", nav_hover)
	for st in ["normal", "hover", "pressed", "disabled"]:
		theme.set_stylebox(st, "NavActive", nav_active)
	theme.set_color("font_color", "NavButton", MUTED)
	theme.set_color("font_color", "NavActive", GOLD_LIP)

	# Origin selection cards (sunlit tactile toy cards)
	for variant in ["OriginCard", "OriginCardSelected"]:
		theme.set_font("font", variant, body)
		theme.set_font_size("font_size", variant, 24)
		theme.set_color("font_color", variant, TEXT)
		theme.set_color("font_hover_color", variant, TEXT)
		theme.set_color("font_pressed_color", variant, TEXT)
		theme.set_constant("outline_size", variant, 0)
		var origin_normal := toy_card(PANEL, BORDER, BORDER_LIP, 24, 0, 10)
		var origin_hover := toy_card(PANEL_WARM, GOLD, GOLD_PRESS, 24, 0, 12)
		var origin_selected := toy_card(PANEL_WARM, GOLD, GOLD_LIP, 24, 0, 14)
		origin_selected.border_width_left = 3
		origin_selected.border_width_right = 3
		origin_selected.border_width_top = 3
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			var style := origin_normal
			if variant == "OriginCardSelected":
				style = origin_selected
			elif state == "hover":
				style = origin_hover
			theme.set_stylebox(state, variant, style)

	var all_btn_vars := [
		"", "PrimaryButton", "GoldButton", "WorkButton", "StudyButton",
		"HealthButton", "SocialButton", "SecondaryButton", "GhostButton",
		"DangerButton", "NavButton", "NavActive", "ChoiceButton",
	]
	for variation in all_btn_vars:
		var focus := _surface(Color(0, 0, 0, 0), GOLD, 18, 6, 0, 2)
		theme.set_stylebox("focus", variation, focus)

	theme.set_constant("outline_size", "Button", 0)
	theme.set_font("font", "Button", display_extra)
	theme.set_font_size("font_size", "Button", 25)
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", TEXT)
	theme.set_color("font_pressed_color", "Button", TEXT)
	theme.set_color("font_disabled_color", "Button", MUTED)

	# Chunky Glossy Candy Progress Bars (14px-16px)
	theme.set_stylebox("background", "ProgressBar", candy_track())
	theme.set_stylebox("fill", "ProgressBar", candy_fill(ACCENT))
	theme.set_stylebox("background", "EnergyBar", candy_track())
	theme.set_stylebox("fill", "EnergyBar", candy_fill(GOLD))
	theme.set_stylebox("background", "MoodBar", candy_track())
	theme.set_stylebox("fill", "MoodBar", candy_fill(CORAL))

	# LineEdit — crisp sunlit input
	var le := _surface(PANEL, BORDER, 18, 16, 0, 2)
	theme.set_stylebox("normal", "LineEdit", le)
	var le_focus := _surface(PANEL, GOLD, 18, 16, 0, 3)
	theme.set_stylebox("focus", "LineEdit", le_focus)
	theme.set_font("font", "LineEdit", display_bold)
	theme.set_font_size("font_size", "LineEdit", 30)
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_color("font_placeholder_color", "LineEdit", DIM)
	theme.set_color("caret_color", "LineEdit", GOLD_PRESS)
	theme.set_constant("minimum_character_width", "LineEdit", 8)

	# Quiet warm scrollbars
	var grabber := _surface(BORDER_LIP, Color(0, 0, 0, 0), 6, 0, 0, 0)
	var grabber_hl := _surface(GOLD, Color(0, 0, 0, 0), 6, 0, 0, 0)
	theme.set_stylebox("scroll", "VScrollBar", _surface(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0, 0, 0))
	theme.set_stylebox("grabber", "VScrollBar", grabber)
	theme.set_stylebox("grabber_highlight", "VScrollBar", grabber_hl)
	theme.set_stylebox("grabber_pressed", "VScrollBar", grabber_hl)

	# Warm dividers
	theme.set_stylebox("separator", "HSeparator", _surface(BORDER, Color(0, 0, 0, 0), 0, 0, 0, 0))
	theme.set_constant("separation", "HSeparator", 2)
	theme.set_stylebox("separator", "VSeparator", _surface(BORDER, Color(0, 0, 0, 0), 0, 0, 0, 0))

	# Tooltips
	theme.set_stylebox("panel", "TooltipPanel", toy_card(PANEL, GOLD, GOLD_PRESS, 14, 10, 8))
	theme.set_font("font", "TooltipLabel", body)
	theme.set_font_size("font_size", "TooltipLabel", 20)
	theme.set_color("font_color", "TooltipLabel", TEXT)

	for variation in ["H1", "H2", "H3", "Quote", "SerifSmall", "Overline", "Muted", "Tiny", "Mono", "MonoSmall", "Money", "Cash", "Accent"]:
		theme.set_type_variation(variation, "Label")
	for variation in [
		"PrimaryButton", "SecondaryButton", "GhostButton", "DangerButton", "GoldButton",
		"WorkButton", "StudyButton", "HealthButton", "SocialButton",
		"NavButton", "NavActive", "ChoiceButton", "OriginCard", "OriginCardSelected",
	]:
		theme.set_type_variation(variation, "Button")
	for variation in ["Card", "PanelSunken", "PanelAccent", "PanelGold", "PanelCoral", "Toast", "Modal", "NavBar", "ArtCard", "Chip", "ChipMuted", "Glass"]:
		theme.set_type_variation(variation, "PanelContainer")
	for variation in ["EnergyBar", "MoodBar"]:
		theme.set_type_variation(variation, "ProgressBar")
	return theme


static func _tactile_button(
	theme: Theme,
	variation: String,
	normal: Color,
	hover: Color,
	pressed: Color,
	lip: Color,
	font_color: Color,
	btn_font: Font,
	side_border: Color = Color(0, 0, 0, 0),
	saturated: bool = false
) -> void:
	var type_name := variation if not variation.is_empty() else "Button"
	var use_side := side_border.a > 0.05
	var n_sb := _button_sb(normal, lip, 20, 18, 6, 8, false, side_border if use_side else lip)
	var h_sb := _button_sb(hover, lip, 20, 18, 6, 10, false, side_border if use_side else lip)
	var p_sb := _button_sb(pressed, lip, 20, 18, 2, 2, true, side_border if use_side else lip)
	var d_sb := _button_sb(BG_2, BORDER_LIP, 20, 18, 3, 0, false, BORDER)
	theme.set_stylebox("normal", type_name, n_sb)
	theme.set_stylebox("hover", type_name, h_sb)
	theme.set_stylebox("pressed", type_name, p_sb)
	theme.set_stylebox("disabled", type_name, d_sb)
	if type_name != "Button":
		theme.set_font("font", type_name, btn_font)
		theme.set_font_size("font_size", type_name, 25)
		theme.set_color("font_color", type_name, font_color)
		theme.set_color("font_hover_color", type_name, font_color)
		theme.set_color("font_pressed_color", type_name, font_color)
		theme.set_color("font_disabled_color", type_name, MUTED)
		if saturated and font_color == ON_COLOR:
			theme.set_color("font_outline_color", type_name, Color(0, 0, 0, 0.28))
			theme.set_constant("outline_size", type_name, 2)
		else:
			theme.set_constant("outline_size", type_name, 0)


static func _button_sb(
	bg: Color,
	lip: Color,
	radius: int,
	margin: int,
	bottom_lip: int,
	shadow: int,
	is_pressed: bool = false,
	edge_color: Color = Color(0, 0, 0, 0)
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = lip
	sb.border_width_bottom = bottom_lip
	if edge_color != lip and edge_color.a > 0.05:
		sb.border_width_top = 2
		sb.border_width_left = 2
		sb.border_width_right = 2
	else:
		sb.border_width_top = 0
		sb.border_width_left = 0
		sb.border_width_right = 0
	sb.set_corner_radius_all(radius)
	var pad_y := int(margin * 0.7)
	sb.content_margin_left = margin
	sb.content_margin_right = margin
	sb.content_margin_top = pad_y + (4 if is_pressed else 0)
	sb.content_margin_bottom = maxi(2, pad_y - (4 if is_pressed else 0))
	if shadow > 0:
		sb.shadow_color = SHADOW_WARM
		sb.shadow_size = shadow
		sb.shadow_offset = Vector2(0, 4)
	sb.anti_aliasing = true
	return sb


static func toy_card(bg: Color, border: Color, lip: Color, radius: int = 24, margin: int = 20, shadow: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = lip
	sb.border_width_top = 2
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 5
	sb.set_corner_radius_all(radius)
	if margin > 0:
		sb.content_margin_left = margin
		sb.content_margin_right = margin
		sb.content_margin_top = margin
		sb.content_margin_bottom = margin
	if shadow > 0:
		sb.shadow_color = SHADOW_WARM
		sb.shadow_size = shadow
		sb.shadow_offset = Vector2(0, 5)
	sb.anti_aliasing = true
	if border != lip and lip.a < 0.05:
		sb.border_color = border
	return sb


static func toy_pill(bg: Color, lip: Color, radius: int = 22, pad_x: int = 14, pad_y: int = 8, bottom_lip: int = 5) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = lip
	sb.border_width_top = 2
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_bottom = bottom_lip
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	sb.shadow_color = SHADOW_WARM
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 3)
	sb.anti_aliasing = true
	return sb


static func candy_track() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = TRACK_BG
	sb.border_color = TRACK_BORDER
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(99)
	sb.anti_aliasing = true
	return sb


static func candy_fill(fill: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = fill.lightened(0.35)
	sb.border_width_top = 3
	sb.border_width_left = 0
	sb.border_width_right = 0
	sb.border_width_bottom = 0
	sb.set_corner_radius_all(99)
	sb.anti_aliasing = true
	return sb


static func _surface(bg: Color, border: Color, radius: int, margin: int = 0, shadow: int = 0, border_width: int = 2) -> StyleBoxFlat:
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
		sb.shadow_color = SHADOW_WARM
		sb.shadow_size = shadow
		sb.shadow_offset = Vector2(0, 5)
	sb.anti_aliasing = true
	return sb


static func _pill(bg: Color, border: Color, radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2 if border.a > 0.05 else 0)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	sb.anti_aliasing = true
	return sb
