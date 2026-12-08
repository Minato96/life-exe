class_name UITheme
extends RefCounted

const BG := Color("#080D18")
const BG_2 := Color("#0C1424")
const PANEL := Color("#141D33")
const PANEL_2 := Color("#1B2742")
const BORDER := Color("#2A3859")
const TEXT := Color("#F3F7FF")
const MUTED := Color("#92A2C2")
const DIM := Color("#61708F")
const ACCENT := Color("#5BF0C2")
const ACCENT_DARK := Color("#071A15")
const GOLD := Color("#FFC963")
const IVORY := Color("#F5ECD9")
const CORAL := Color("#FF7A7A")
const BLUE := Color("#72B6FF")
const PURPLE := Color("#B79CFF")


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

	# Labels
	theme.set_font("font", "Label", body)
	theme.set_font_size("font_size", "Label", 30)
	theme.set_color("font_color", "Label", TEXT)
	theme.set_font("normal_font", "RichTextLabel", body)
	theme.set_font_size("normal_font_size", "RichTextLabel", 25)
	theme.set_color("default_color", "RichTextLabel", MUTED)
	theme.set_stylebox("normal", "RichTextLabel", StyleBoxEmpty.new())
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.25))
	theme.set_constant("shadow_offset_x", "Label", 0)
	theme.set_constant("shadow_offset_y", "Label", 2)
	theme.set_font("font", "H1", serif)
	theme.set_font_size("font_size", "H1", 88)
	theme.set_color("font_color", "H1", TEXT)
	theme.set_font("font", "H2", serif)
	theme.set_font_size("font_size", "H2", 56)
	theme.set_color("font_color", "H2", TEXT)
	theme.set_font("font", "H3", display_med)
	theme.set_font_size("font_size", "H3", 36)
	theme.set_color("font_color", "H3", TEXT)
	theme.set_font("font", "Quote", serif)
	theme.set_font_size("font_size", "Quote", 34)
	theme.set_color("font_color", "Quote", IVORY)
	theme.set_font("font", "SerifSmall", serif)
	theme.set_font_size("font_size", "SerifSmall", 28)
	theme.set_color("font_color", "SerifSmall", TEXT)
	theme.set_font("font", "Overline", mono)
	theme.set_font_size("font_size", "Overline", 18)
	theme.set_color("font_color", "Overline", GOLD)
	theme.set_font("font", "Muted", body)
	theme.set_font_size("font_size", "Muted", 25)
	theme.set_color("font_color", "Muted", MUTED)
	theme.set_font("font", "Tiny", mono)
	theme.set_font_size("font_size", "Tiny", 20)
	theme.set_color("font_color", "Tiny", DIM)
	theme.set_font("font", "Mono", mono)
	theme.set_font_size("font_size", "Mono", 27)
	theme.set_color("font_color", "Mono", TEXT)
	theme.set_font("font", "MonoSmall", mono)
	theme.set_font_size("font_size", "MonoSmall", 23)
	theme.set_color("font_color", "MonoSmall", MUTED)
	theme.set_font("font", "Money", mono)
	theme.set_font_size("font_size", "Money", 48)
	theme.set_color("font_color", "Money", TEXT)
	theme.set_font("font", "Cash", mono)
	theme.set_font_size("font_size", "Cash", 64)
	theme.set_color("font_color", "Cash", ACCENT)
	theme.set_font("font", "Accent", mono)
	theme.set_font_size("font_size", "Accent", 24)
	theme.set_color("font_color", "Accent", ACCENT)

	# Panels / cards
	theme.set_stylebox("panel", "PanelContainer", _panel(PANEL, BORDER, 22))
	theme.set_stylebox("panel", "Card", _panel(PANEL, BORDER, 24, 22, 6))
	theme.set_stylebox("panel", "PanelSunken", _panel(BG_2, BORDER, 18, 16))
	theme.set_stylebox("panel", "PanelAccent", _panel(Color("#0F2B2A"), Color("#2B6D62"), 20, 18))
	theme.set_stylebox("panel", "PanelGold", _panel(Color("#2A2415"), Color("#6A5525"), 20, 18))
	theme.set_stylebox("panel", "PanelCoral", _panel(Color("#2A171B"), Color("#6D3038"), 20, 18))
	theme.set_stylebox("panel", "Toast", _panel(PANEL_2, BORDER, 16, 14, 10))
	theme.set_stylebox("panel", "Modal", _panel(PANEL, BORDER, 26, 24, 16))
	theme.set_stylebox("panel", "NavBar", _panel(Color("#0B1323"), BORDER, 0, 8))
	theme.set_stylebox("panel", "ArtCard", _panel(PANEL, BORDER, 24, 0, 8))
	theme.set_stylebox("panel", "Chip", _panel(Color("#1C2536"), GOLD.darkened(0.35), 20, 8, 0))
	theme.set_stylebox("panel", "ChipMuted", _panel(Color("#151D2C"), BORDER, 20, 8, 0))
	theme.set_stylebox("panel", "Glass", _panel(Color(0.043, 0.063, 0.106, 0.94), BORDER, 22, 18, 12))

	# Buttons
	_button_theme(theme, "", Color("#1C2843"), Color("#263657"), Color("#152039"), TEXT)
	_button_theme(theme, "PrimaryButton", GOLD, Color("#F6CE83"), Color("#D6A348"), Color("#241A08"))
	_button_theme(theme, "SecondaryButton", Color("#1B2947"), Color("#26395F"), Color("#142039"), TEXT)
	_button_theme(theme, "GhostButton", Color(0, 0, 0, 0), Color("#1A2742"), Color("#111B30"), MUTED)
	_button_theme(theme, "DangerButton", Color("#3A1B24"), Color("#522732"), Color("#2B131A"), CORAL)
	_button_theme(theme, "GoldButton", GOLD, Color("#FFD98B"), Color("#E4AF45"), Color("#231A07"))
	_button_theme(theme, "NavButton", Color(0, 0, 0, 0), Color("#15213A"), Color(0, 0, 0, 0), MUTED)
	_button_theme(theme, "NavActive", Color("#122A27"), Color("#193832"), Color("#0E221F"), ACCENT)
	_button_theme(theme, "ChoiceButton", Color("#192641"), Color("#243757"), Color("#111D34"), TEXT)
	# Origin selection cards (image-forward buttons).
	for variant in ["OriginCard", "OriginCardSelected"]:
		theme.set_font("font", variant, body)
		theme.set_font_size("font_size", variant, 28)
		theme.set_color("font_color", variant, TEXT)
		theme.set_color("font_hover_color", variant, TEXT)
		theme.set_color("font_pressed_color", variant, TEXT)
		theme.set_constant("outline_size", variant, 0)
		var origin_normal := _panel(PANEL, BORDER, 26, 0)
		var origin_hover := _panel(PANEL_2, GOLD.darkened(0.25), 26, 0)
		var origin_selected := _panel(Color("#181A1C"), GOLD, 26, 0, 10, 2)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			var style := origin_normal
			if variant == "OriginCardSelected":
				style = origin_selected
			elif state == "hover":
				style = origin_hover
			theme.set_stylebox(state, variant, style)
	theme.set_stylebox("focus", "OriginCard", _panel(Color(0, 0, 0, 0), GOLD, 26, 0, 0, 2))
	theme.set_font("font", "ChoiceButton", body)
	theme.set_font_size("font_size", "ChoiceButton", 28)
	# Focus style: a visible accent outline, not a default Godot dotted box.
	for variation in ["", "PrimaryButton", "SecondaryButton", "GhostButton", "DangerButton", "GoldButton", "NavButton", "NavActive", "ChoiceButton"]:
		var focus := _panel(Color(0, 0, 0, 0), ACCENT, 14, 8, 0, 2)
		theme.set_stylebox("focus", variation, focus)
	theme.set_constant("outline_size", "Button", 0)
	theme.set_font("font", "Button", body)
	theme.set_font_size("font_size", "Button", 30)
	theme.set_color("font_color", "Button", TEXT)
	theme.set_color("font_hover_color", "Button", TEXT)
	theme.set_color("font_pressed_color", "Button", TEXT)
	theme.set_color("font_disabled_color", "Button", DIM)
	for variation in ["PrimaryButton"]:
		theme.set_color("font_color", variation, ACCENT_DARK)
		theme.set_color("font_hover_color", variation, ACCENT_DARK)
		theme.set_color("font_pressed_color", variation, ACCENT_DARK)
		theme.set_color("font_disabled_color", variation, Color("#5F7E76"))
	theme.set_color("font_color", "GoldButton", Color("#221705"))
	theme.set_color("font_hover_color", "GoldButton", Color("#221705"))
	theme.set_color("font_pressed_color", "GoldButton", Color("#221705"))

	# Progress bars
	theme.set_stylebox("background", "ProgressBar", _panel(Color("#1B2740"), BORDER, 8, 0))
	theme.set_stylebox("fill", "ProgressBar", _panel(ACCENT, ACCENT, 8, 0))
	theme.set_stylebox("background", "EnergyBar", _panel(Color("#1B2740"), BORDER, 8, 0))
	theme.set_stylebox("fill", "EnergyBar", _panel(GOLD, GOLD, 8, 0))
	theme.set_stylebox("background", "MoodBar", _panel(Color("#1B2740"), BORDER, 8, 0))
	theme.set_stylebox("fill", "MoodBar", _panel(PURPLE, PURPLE, 8, 0))

	# LineEdit
	var le := _panel(Color("#0C1526"), BORDER, 14, 16)
	theme.set_stylebox("normal", "LineEdit", le)
	var le_focus := _panel(Color("#0C1526"), ACCENT, 14, 16)
	theme.set_stylebox("focus", "LineEdit", le_focus)
	theme.set_font("font", "LineEdit", body)
	theme.set_font_size("font_size", "LineEdit", 33)
	theme.set_color("font_color", "LineEdit", TEXT)
	theme.set_color("font_placeholder_color", "LineEdit", DIM)
	theme.set_color("caret_color", "LineEdit", ACCENT)
	theme.set_constant("minimum_character_width", "LineEdit", 8)

	# Scrollbars
	var grabber := _panel(Color("#384B70"), BORDER, 6, 0)
	var grabber_hl := _panel(ACCENT, ACCENT, 6, 0)
	theme.set_stylebox("scroll", "VScrollBar", _panel(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 0))
	theme.set_stylebox("grabber", "VScrollBar", grabber)
	theme.set_stylebox("grabber_highlight", "VScrollBar", grabber_hl)
	theme.set_stylebox("grabber_pressed", "VScrollBar", grabber_hl)

	# Separators
	theme.set_stylebox("separator", "HSeparator", _panel(BORDER, BORDER, 1, 0))
	theme.set_constant("separation", "HSeparator", 1)
	theme.set_stylebox("separator", "VSeparator", _panel(BORDER, BORDER, 1, 0))

	# Tooltips
	theme.set_stylebox("panel", "TooltipPanel", _panel(Color("#0B1323"), BORDER, 10, 10))
	theme.set_font("font", "TooltipLabel", body)
	theme.set_font_size("font_size", "TooltipLabel", 20)
	theme.set_color("font_color", "TooltipLabel", TEXT)

	# Register every custom type as a variation of its native base. Godot only
	# resolves theme_type_variation through registered base types.
	for variation in ["H1", "H2", "H3", "Quote", "SerifSmall", "Overline", "Muted", "Tiny", "Mono", "MonoSmall", "Money", "Cash", "Accent"]:
		theme.set_type_variation(variation, "Label")
	for variation in ["PrimaryButton", "SecondaryButton", "GhostButton", "DangerButton", "GoldButton", "NavButton", "NavActive", "ChoiceButton", "OriginCard", "OriginCardSelected"]:
		theme.set_type_variation(variation, "Button")
	for variation in ["Card", "PanelSunken", "PanelAccent", "PanelGold", "PanelCoral", "Toast", "Modal", "NavBar", "ArtCard", "Chip", "ChipMuted", "Glass"]:
		theme.set_type_variation(variation, "PanelContainer")
	for variation in ["EnergyBar", "MoodBar"]:
		theme.set_type_variation(variation, "ProgressBar")
	return theme


static func _button_theme(theme: Theme, variation: String, normal: Color, hover: Color, pressed: Color, font_color: Color) -> void:
	var type_name := variation if not variation.is_empty() else "Button"
	theme.set_stylebox("normal", type_name, _panel(normal, BORDER, 16, 18))
	theme.set_stylebox("hover", type_name, _panel(hover, BORDER.lightened(0.12), 16, 18))
	theme.set_stylebox("pressed", type_name, _panel(pressed, BORDER, 16, 18))
	theme.set_stylebox("disabled", type_name, _panel(normal.darkened(0.2), BORDER.darkened(0.15), 16, 18))
	theme.set_stylebox("focus", type_name, _panel(Color(0, 0, 0, 0), ACCENT, 16, 18, 0, 2))
	if type_name != "Button":
		theme.set_font("font", type_name, theme.default_font)
		theme.set_font_size("font_size", type_name, 30)
		theme.set_color("font_color", type_name, font_color)
		theme.set_color("font_hover_color", type_name, font_color)
		theme.set_color("font_pressed_color", type_name, font_color)
		theme.set_color("font_disabled_color", type_name, font_color.darkened(0.35))
		theme.set_constant("outline_size", type_name, 0)


static func _panel(bg: Color, border: Color, radius: int, margin: int = 0, shadow: int = 0, border_width: int = 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	if margin > 0:
		sb.content_margin_left = margin
		sb.content_margin_right = margin
		sb.content_margin_top = margin
		sb.content_margin_bottom = margin
	if shadow > 0:
		sb.shadow_color = Color(0, 0, 0, 0.28)
		sb.shadow_size = shadow
		sb.shadow_offset = Vector2(0, 4)
	sb.anti_aliasing = true
	return sb
