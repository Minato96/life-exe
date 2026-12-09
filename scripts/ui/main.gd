extends Control

## Portrait-first UI shell. Reads GameState through Game; all mutations are Game
## intents. No gameplay rules or financial calculations live here.

const SPACE_FONT := preload("res://assets/fonts/SpaceGrotesk-Variable.ttf")
const PLEX_FONT := preload("res://assets/fonts/IBM-Plex-Mono-Regular.ttf")
const SERIF_FONT := preload("res://assets/fonts/InstrumentSerif-Regular.ttf")
const GAME_ICON := preload("res://assets/icon.svg")
const BACKGROUND := preload("res://assets/ui/background.svg")
const ICON_PATHS := {
	"briefcase": "res://assets/icons/briefcase.svg",
	"book": "res://assets/icons/book.svg",
	"dumbbell": "res://assets/icons/dumbbell.svg",
	"users": "res://assets/icons/users.svg",
	"coffee": "res://assets/icons/coffee.svg",
	"laptop": "res://assets/icons/laptop.svg",
	"home": "res://assets/icons/home.svg",
	"chart": "res://assets/icons/chart.svg",
	"heart": "res://assets/icons/heart.svg",
	"spark": "res://assets/icons/spark.svg",
	"cash": "res://assets/icons/chart.svg",
}
const PAPER := preload("res://assets/textures/paper_grain.webp")
const HERO_ART := "res://assets/illustrations/hero/hero_life_path.webp"
const ORIGIN_ART := {
	"ordinary": "res://assets/illustrations/origins/origin_ordinary.webp",
	"struggling": "res://assets/illustrations/origins/origin_struggling.webp",
	"middle_class": "res://assets/illustrations/origins/origin_middle_class.webp",
	"wealthy": "res://assets/illustrations/origins/origin_wealthy.webp",
}
const CAREER_ART := {
	"technology": "res://assets/illustrations/careers/career_technology.webp",
	"business": "res://assets/illustrations/careers/career_business.webp",
	"finance": "res://assets/illustrations/careers/career_finance.webp",
	"creative": "res://assets/illustrations/careers/career_creative.webp",
	"service": "res://assets/illustrations/careers/career_service.webp",
	"entrepreneurship": "res://assets/illustrations/careers/career_entrepreneurship.webp",
}
const PROPERTY_ART := {
	"studio": "res://assets/illustrations/properties/property_studio.webp",
	"city_apartment": "res://assets/illustrations/properties/property_city_apartment.webp",
	"family_house": "res://assets/illustrations/properties/property_family_house.webp",
	"garden_duplex": "res://assets/illustrations/properties/property_garden_duplex.webp",
	"country_estate": "res://assets/illustrations/properties/property_country_estate.webp",
}
const EVENT_ART := {
	"unexpected_opportunity": "res://assets/illustrations/events/event_opportunity.webp",
	"friend_in_need": "res://assets/illustrations/events/event_family.webp",
	"family_emergency": "res://assets/illustrations/events/event_family.webp",
	"concert_tickets": "res://assets/illustrations/events/event_celebration.webp",
	"mentor_coffee": "res://assets/illustrations/events/event_opportunity.webp",
	"freelance_gig": "res://assets/illustrations/events/event_training.webp",
	"extra_hours": "res://assets/illustrations/events/event_employee.webp",
	"health_scare": "res://assets/illustrations/events/event_health.webp",
	"pitch_contest": "res://assets/illustrations/events/event_celebration.webp",
	"client_trouble": "res://assets/illustrations/events/event_competition.webp",
	"competitor": "res://assets/illustrations/events/event_competition.webp",
	"employee_idea": "res://assets/illustrations/events/event_employee.webp",
	"property_deal": "res://assets/illustrations/events/event_property.webp",
	"old_friend": "res://assets/illustrations/events/event_opportunity.webp",
	"burnout_warning": "res://assets/illustrations/events/event_setback.webp",
	"viral_moment": "res://assets/illustrations/events/event_celebration.webp",
	"charity_gala": "res://assets/illustrations/events/event_celebration.webp",
	"course_discount": "res://assets/illustrations/events/event_training.webp",
	"rent_notice": "res://assets/illustrations/events/event_setback.webp",
	"street_festival": "res://assets/illustrations/events/event_celebration.webp",
}
const AVATAR_ART := [
	"res://assets/illustrations/avatars/avatar_01.webp",
	"res://assets/illustrations/avatars/avatar_02.webp",
	"res://assets/illustrations/avatars/avatar_03.webp",
	"res://assets/illustrations/avatars/avatar_04.webp",
	"res://assets/illustrations/avatars/avatar_05.webp",
	"res://assets/illustrations/avatars/avatar_06.webp",
]
const ACHIEVEMENT_ART := {
	"first_job": "res://assets/illustrations/achievements/badge_employed.webp",
	"first_salary": "res://assets/illustrations/achievements/badge_payday.webp",
	"first_skill": "res://assets/illustrations/achievements/badge_practice.webp",
	"liquid_10k": "res://assets/illustrations/achievements/badge_liquid.webp",
	"first_business": "res://assets/illustrations/achievements/badge_founder.webp",
	"first_upgrade": "res://assets/illustrations/achievements/badge_upgrade.webp",
	"first_event": "res://assets/illustrations/achievements/badge_life.webp",
	"first_employee": "res://assets/illustrations/achievements/badge_payroll.webp",
	"positive_cashflow": "res://assets/illustrations/achievements/badge_sleeps.webp",
	"first_property": "res://assets/illustrations/achievements/badge_property.webp",
	"romance": "res://assets/illustrations/achievements/badge_romance.webp",
	"life_partner": "res://assets/illustrations/achievements/badge_partner.webp",
	"net_worth_1l": "res://assets/illustrations/achievements/badge_six_figures.webp",
	"two_businesses": "res://assets/illustrations/achievements/badge_portfolio.webp",
}
const PLOT_ART := {
	"freelance_agency": "res://assets/business_plots/business_agency_%s.webp",
	"retail_store": "res://assets/business_plots/business_retail_%s.webp",
	"software_startup": "res://assets/business_plots/business_startup_%s.webp",
}
const FRAME_ORNATE := preload("res://assets/ui/frame_brass.png")
const ROUNDED_ART_SHADER := """
shader_type canvas_item;
uniform float radius = 22.0;
uniform vec2 rect_size = vec2(600.0, 240.0);
void fragment() {
	vec2 p = UV * rect_size;
	vec2 half_size = rect_size * 0.5;
	vec2 q = abs(p - half_size) - (half_size - vec2(radius));
	float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
	if (d > 0.0) {
		COLOR.a = 0.0;
	}
}
"""

var game: GameService
var content: ContentDB

var _title_layer: Control
var _shell_root: Control
var _shell_box: VBoxContainer
var _shell_safe: MarginContainer
var _header_panel: PanelContainer
var _overlay_layer: Control
var _toast_layer: Control
var _toast_box: VBoxContainer

var _header_cash: Label
var _header_age: Label
var _header_energy: ProgressBar
var _header_energy_label: Label
var _crest_vault_label: Label
var _crest_passive_label: Label
var _crest_collect: Button
var _modal_prev_focus: Control
var _scroll: ScrollContainer
var _content: VBoxContainer
var _nav_buttons: Dictionary = {}
var _active_tab := "life"
var _tab_titles := {
	"life": "Life", "career": "Career", "business": "Empire",
	"wealth": "Wealth", "relationships": "People",
}

var _selected_background := "ordinary"
var _creation_name_edit: LineEdit
var _background_buttons: Dictionary = {}
var _modal_kind := ""
var _modal_open := false
var _active_modal_panel: PanelContainer
var _active_modal_content: VBoxContainer
var _active_modal_scroll: ScrollContainer
var _pending_offline: Dictionary = {}
var _pending_event_view: Dictionary = {}
var _art_cache: Dictionary = {}
var _creation_layer: Control
var _creation_return_to_shell := false
var _creation_begin: Button
var _creation_selected_label: Label
var _creation_selected_cash: Label
var _creation_page: VBoxContainer
var _creation_safe: MarginContainer
var _origin_markers: Dictionary = {}
var _display_cash_value := 0.0
var _cash_tween: Tween
var _busy := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	theme = UITheme.build(SPACE_FONT, PLEX_FONT, SERIF_FONT)
	game = get_node_or_null("/root/Game")
	if game == null:
		_fatal("Game service unavailable.")
		return
	content = game.content
	if not game.content_ok:
		_fatal("Content failed validation:\n" + "\n".join(content.errors))
		return
	_build_background()
	_build_toast_layer()
	_build_overlay_layer()
	_connect_game()
	_show_title()
	Sfx.music_enabled(true)
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--demo"):
		call_deferred("_debug_demo")


func _debug_demo() -> void:
	## Development-only showcase state for visual QA and store capture. It is
	## never reachable in a normal launch and is not part of the player flow.
	content.balance["events"]["chance_bps"] = 0
	game.new_life("Alex", "middle_class")
	var s: GameState = game.state
	var attrs := {"intelligence": 74, "charisma": 61, "discipline": 63, "creativity": 55, "health": 88, "happiness": 76, "reputation": 48}
	for key in attrs:
		s.run()["attributes"][key] = attrs[key]
	var skills := {"programming": 58, "communication": 46, "management": 31, "marketing": 24, "finance": 22, "negotiation": 34, "creativity": 28, "leadership": 26}
	for key in skills:
		s.run()["skills"][key] = skills[key]
	s.run()["cash_paise"] = 220000000
	s.run()["career"]["career_xp"] = 150
	game.take_job("tech_senior")
	for biz_id in ["freelance_agency", "retail_store", "software_startup"]:
		game.buy_business(biz_id)
		game.upgrade_business(biz_id)
		game.upgrade_business(biz_id)
		var b: Dictionary = content.business_by_id.get(biz_id, {})
		for emp_id in b.get("employee_ids", []).slice(0, 2):
			game.hire_employee(biz_id, str(emp_id))
	game.relationship_action("meet")
	for i in 3:
		s.run()["energy_milli"] = 100000
		game.relationship_action("spend_time")
	game.mark_tutorial_seen()
	s.clock()["last_tick_unix"] = game.now_unix() - 3600
	game.tick(game.now_unix())
	s = game.state
	s.run()["cash_paise"] = maxi(int(s.run().get("cash_paise", 0)), 28000000)
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--tier="):
			var tier := clampi(int(str(arg).substr(7)), 1, 5)
			for biz_id in ["freelance_agency", "retail_store", "software_startup"]:
				var b: Dictionary = content.business_by_id.get(biz_id, {})
				var bst: Dictionary = s.run().get("businesses", {}).get(biz_id, {})
				bst["upgrade_level"] = tier
				bst["owned"] = true
				var staff: Array = []
				for emp_id in b.get("employee_ids", []).slice(0, min(3, tier)):
					staff.append(str(emp_id))
				bst["employees"] = staff
	_show_game_shell()
	if OS.get_cmdline_user_args().has("--clean"):
		_clear(_toast_box)
	var tab := "life"
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--tab="):
			tab = str(arg).substr(6)
	_active_tab = tab if _tab_titles.has(tab) else "life"
	_refresh_nav()
	_refresh_tab()
	if OS.get_cmdline_user_args().has("--debug-ui"):
		_debug_sizes()
	var modal := ""
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--modal="):
			modal = str(arg).substr(8)
	match modal:
		"event":
			game.state.world()["pending_event"] = {"id": "unexpected_opportunity", "triggered_sim_second": int(game.state.world().get("sim_seconds", 0))}
			_show_event(game.simulation.pending_event_view())
		"offline":
			game.state.clock()["last_tick_unix"] = game.now_unix() - 7200
			var summary := game.simulation.advance_to(game.now_unix(), 60)
			_show_offline({
				"summary": summary,
				"pending_paise": game.economy.pending(game.state),
				"cash_paise": game.economy.cash(game.state),
				"savings_paise": game.economy.savings(game.state),
				"net_worth_paise": game.economy.net_worth(game.state),
				"passive_per_day": game.economy.passive_per_day(game.state),
			})
		"settings":
			_open_settings()
		"creation":
			_show_creation(false)
		"tutorial":
			_show_tutorial()
		"goals":
			_show_goals_modal()
		"vitals":
			_show_vitals_modal()
		"awards":
			_show_achievements_modal()
		"activity":
			_show_activity_modal()
		"ledger":
			_show_ledger_modal()
		"hq":
			_show_business_hq("freelance_agency")


func _debug_sizes() -> void:
	if _creation_page != null and is_instance_valid(_creation_page):
		print("CREATION safe=", _creation_safe.size, " min=", _creation_safe.get_combined_minimum_size(), " page=", _creation_page.size, " pmin=", _creation_page.get_combined_minimum_size())
		for c in _creation_page.get_children():
			print("  ORIGINCHILD ", c.get_class(), " min=", c.get_combined_minimum_size(), " size=", c.size)
	print("CAP vp=", get_viewport_rect().size, " root=", size, " safe=", _shell_safe.size, " safe_pos=", _shell_safe.position, " safe_min=", _shell_safe.get_combined_minimum_size())
	print("CAP box=", _shell_box.size, " box_min=", _shell_box.get_combined_minimum_size(), " header_min=", _header_panel.get_combined_minimum_size())
	print("CAP scroll=", _scroll.size, " scroll_min=", _scroll.get_combined_minimum_size(), " content=", _content.size, " content_min=", _content.get_combined_minimum_size())
	for child in _content.get_children():
		print("  CHILD ", child.get_class(), " min=", child.get_combined_minimum_size(), " size=", child.size)
	if _active_modal_panel != null and is_instance_valid(_active_modal_panel):
		print("CAP modal panel=", _active_modal_panel.size, " min=", _active_modal_panel.get_combined_minimum_size(), " scroll=", _active_modal_scroll.size, " scrollmin=", _active_modal_scroll.get_combined_minimum_size(), " contentmin=", _active_modal_content.get_combined_minimum_size())
		for child in _active_modal_content.get_children():
			print("  MODALCHILD ", child.get_class(), " min=", child.get_combined_minimum_size(), " size=", child.size)


func _fatal(message: String) -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.theme_type_variation = "Card"
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	v.add_child(_label("LIFE.EXE", "H2"))
	v.add_child(_wrapped(message, 22, UITheme.MUTED))


# ---------------------------------------------------------------------------
# App lifecycle wiring
# ---------------------------------------------------------------------------

func _connect_game() -> void:
	game.state_changed.connect(_on_state_changed)
	game.tick_changed.connect(_on_tick_changed)
	game.offline_settled.connect(_on_offline_settled)
	game.event_opened.connect(_on_event_opened)
	game.achievement_unlocked.connect(_on_achievement_unlocked)
	game.goal_completed.connect(_on_goal_completed)
	game.toast.connect(_on_game_toast)
	game.save_status.connect(_on_save_status)


func _on_state_changed() -> void:
	if not game.has_active_session() or _shell_root == null or not _shell_root.visible:
		return
	_refresh_header()
	_refresh_nav()
	if not _modal_open:
		_refresh_tab()
	Sfx.music_enabled(bool(game.state.meta().get("music", true)))


func _on_tick_changed() -> void:
	# The 1 Hz simulation tick must not rebuild the current tab: a rebuild drops
	# scroll offset, focus and the node under an active drag. Only live labels
	# (cash, energy, vault/collect) update in place.
	_refresh_header()
	if _active_tab == "business" and _crest_vault_label != null and is_instance_valid(_crest_vault_label):
		var state: GameState = game.state
		var currency := str(state.meta().get("currency", "INR"))
		var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
		var pending := game.economy.pending(state)
		_crest_vault_label.text = Money.format(pending, currency, rates)
		_crest_passive_label.text = Money.format(game.economy.passive_per_day(state), currency, rates)
		if _crest_collect != null and is_instance_valid(_crest_collect):
			_crest_collect.disabled = pending <= 0


func _on_offline_settled(payload: Dictionary) -> void:
	if _shell_root == null or not _shell_root.visible:
		_pending_offline = payload
		return
	_show_offline(payload)


func _on_event_opened(view: Dictionary) -> void:
	_pending_event_view = view
	if _shell_root == null or not _shell_root.visible:
		return
	if _modal_open and _modal_kind == "offline":
		return
	_show_event(view)


func _on_achievement_unlocked(def: Dictionary) -> void:
	_show_achievement(def)


func _on_goal_completed(goal: Dictionary) -> void:
	_show_toast("%s goal: %s" % [str(goal.get("period", "Daily")), str(goal.get("title", "Complete"))], "goal")


func _on_game_toast(text: String, kind: String) -> void:
	if kind == "error":
		Sfx.play("error")
	_show_toast(text, kind)


func _on_save_status(ok: bool, text: String) -> void:
	if not ok:
		_show_toast(text, "error")


# ---------------------------------------------------------------------------
# Background / layers
# ---------------------------------------------------------------------------

func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = BACKGROUND
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var tint := ColorRect.new()
	tint.color = Color(0.025, 0.04, 0.08, 0.26)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)
	var paper := TextureRect.new()
	paper.texture = PAPER
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	paper.modulate = Color(1, 1, 1, 0.055)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)


func _build_overlay_layer() -> void:
	_overlay_layer = Control.new()
	_overlay_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_layer.visible = false
	add_child(_overlay_layer)


func _build_toast_layer() -> void:
	_toast_layer = Control.new()
	_toast_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_toast_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast_layer)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 36)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_layer.add_child(margin)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(center)
	_toast_box = VBoxContainer.new()
	_toast_box.add_theme_constant_override("separation", 10)
	_toast_box.custom_minimum_size = Vector2(600, 0)
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_toast_box)


# ---------------------------------------------------------------------------
# Title screen
# ---------------------------------------------------------------------------

func _show_title() -> void:
	if _shell_root != null:
		_shell_root.visible = false
	if _creation_layer != null:
		_creation_layer.queue_free()
		_creation_layer = null
	if _title_layer != null:
		_title_layer.queue_free()
	_title_layer = Control.new()
	_title_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_title_layer)
	move_child(_title_layer, 2)

	var hero := TextureRect.new()
	hero.texture = _art(HERO_ART)
	hero.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_layer.add_child(hero)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.06, 0.46)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_layer.add_child(shade)
	_overlay_gradient(_title_layer, 0.25, 0.97, [0.0, 0.38, 1.0])
	var paper := TextureRect.new()
	paper.texture = PAPER
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	paper.modulate = Color(1, 1, 1, 0.06)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_layer.add_child(paper)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 44)
	safe.add_theme_constant_override("margin_right", 44)
	safe.add_theme_constant_override("margin_top", 42)
	safe.add_theme_constant_override("margin_bottom", 30)
	_title_layer.add_child(safe)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	safe.add_child(outer)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	outer.add_child(top)
	var icon := _art_thumb("res://assets/icon.svg", 56, 56, 16)
	top.add_child(icon)
	var brand := VBoxContainer.new()
	brand.add_theme_constant_override("separation", -2)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(brand)
	brand.add_child(_label("LIFE.EXE", "MonoSmall"))
	brand.add_child(_label("PERSONAL LIFE OPERATING SYSTEM", "Overline"))
	var version := _label("BUILD 0.1.0", "Tiny")
	version.add_theme_color_override("font_color", UITheme.IVORY.darkened(0.2))
	top.add_child(version)

	var spacer_top := Control.new()
	spacer_top.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(spacer_top)

	var overline := _label("A SINGLE LIFE. AN ENTIRE ECONOMY.", "Overline")
	overline.add_theme_font_size_override("font_size", 20)
	outer.add_child(overline)
	var title := _label("LIFE.EXE", "H1")
	title.add_theme_font_size_override("font_size", 132)
	title.add_theme_color_override("font_color", UITheme.IVORY)
	outer.add_child(title)
	var tagline := _label("Build a life worth coming back to.", "Quote")
	tagline.add_theme_color_override("font_color", UITheme.GOLD)
	outer.add_child(tagline)
	var description := _wrapped("Start at eighteen with almost nothing. Build a career, a company, a home and the person you become along the way. The world keeps moving while you are away.", 24, UITheme.IVORY.darkened(0.1))
	description.custom_minimum_size = Vector2(590, 0)
	outer.add_child(description)

	var features := HBoxContainer.new()
	features.add_theme_constant_override("separation", 8)
	outer.add_child(features)
	for feature in ["OFFLINE-FIRST", "NO ACCOUNTS", "24H IDLE"]:
		var chip := PanelContainer.new()
		chip.theme_type_variation = "ChipMuted"
		chip.add_child(_label(feature, "Tiny"))
		features.add_child(chip)

	var spacer_mid := Control.new()
	spacer_mid.custom_minimum_size = Vector2(0, 12)
	outer.add_child(spacer_mid)

	var action_panel := PanelContainer.new()
	action_panel.theme_type_variation = "Glass"
	action_panel.custom_minimum_size = Vector2(620, 0)
	action_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	outer.add_child(action_panel)
	var action_v := VBoxContainer.new()
	action_v.add_theme_constant_override("separation", 10)
	action_panel.add_child(action_v)
	var has_save: bool = game.has_save()
	if has_save:
		var continue_btn := _button("CONTINUE LIFE", "PrimaryButton", 100)
		continue_btn.pressed.connect(_on_continue_pressed)
		action_v.add_child(continue_btn)
	var new_btn := _button("BEGIN A NEW LIFE", "SecondaryButton" if has_save else "PrimaryButton", 100)
	new_btn.pressed.connect(func(): _show_creation(true))
	action_v.add_child(new_btn)
	var about_btn := _button("ABOUT & CREDITS", "GhostButton", 78)
	about_btn.pressed.connect(_show_about)
	action_v.add_child(about_btn)
	var legal := _wrapped("LOCAL SAVE · NO NETWORK · NO ADS · NO LLM IN THE LOOP", 19, UITheme.DIM, true)
	action_v.add_child(legal)

	var spacer_bottom := Control.new()
	spacer_bottom.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(spacer_bottom)
	var footer := HBoxContainer.new()
	outer.add_child(footer)
	var f1 := _label("LIFE.EXE — MVP 1.0", "Tiny")
	f1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(f1)
	var f2 := _label("GODOT 4.7.2 · SCHEMA V1", "Tiny")
	f2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	footer.add_child(f2)

func _on_continue_pressed() -> void:
	var result: Dictionary = game.continue_session()
	if not result.get("ok", false):
		_show_toast(str(result.get("message", "Could not load save.")), "error")
		return
	_show_game_shell()
	var summary_payload: Dictionary = result.get("summary", {})
	if not summary_payload.is_empty() and bool(summary_payload.get("summary", {}).get("offline_relevant", false)):
		_pending_offline = summary_payload
	_flush_pending_modals()


# ---------------------------------------------------------------------------
# Game shell
# ---------------------------------------------------------------------------

func _show_game_shell() -> void:
	if _title_layer != null:
		_title_layer.visible = false
	if _shell_root == null:
		_build_shell()
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)
	_shell_root.visible = true
	_refresh_header()
	_refresh_nav()
	_refresh_tab()
	Sfx.music_enabled(bool(game.state.meta().get("music", true)))
	if not bool(game.state.world().get("tutorial_seen", false)):
		_show_tutorial()


func _apply_safe_area() -> void:
	if _shell_safe == null:
		return
	var left := 16
	var right := 16
	var top := 20
	var bottom := 28
	if OS.has_feature("mobile"):
		var safe := DisplayServer.get_display_safe_area()
		var win := Rect2i(DisplayServer.window_get_position(), DisplayServer.window_get_size())
		if win.size.x > 0 and win.size.y > 0 and safe.size.x > 0 and safe.size.y > 0:
			var vp := get_viewport_rect().size
			var sx := vp.x / float(win.size.x)
			var sy := vp.y / float(win.size.y)
			left = maxi(left, int((safe.position.x - win.position.x) * sx))
			top = maxi(top, int((safe.position.y - win.position.y) * sy))
			right = maxi(right, int((win.end.x - safe.end.x) * sx))
			bottom = maxi(bottom, int((win.end.y - safe.end.y) * sy))
	_shell_safe.add_theme_constant_override("margin_left", left)
	_shell_safe.add_theme_constant_override("margin_right", right)
	_shell_safe.add_theme_constant_override("margin_top", top)
	_shell_safe.add_theme_constant_override("margin_bottom", bottom)


func _build_shell() -> void:
	_shell_root = Control.new()
	_shell_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_shell_root)
	move_child(_shell_root, 2)
	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 16)
	safe.add_theme_constant_override("margin_right", 16)
	safe.add_theme_constant_override("margin_top", 22)
	safe.add_theme_constant_override("margin_bottom", 18)
	_shell_safe = safe
	_shell_root.add_child(safe)
	_shell_box = VBoxContainer.new()
	_shell_box.add_theme_constant_override("separation", 12)
	safe.add_child(_shell_box)
	_header_panel = _build_header()
	_shell_box.add_child(_header_panel)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.follow_focus = true
	_shell_box.add_child(_scroll)
	var content_margin := MarginContainer.new()
	content_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_margin.add_theme_constant_override("margin_right", 4)
	content_margin.add_theme_constant_override("margin_bottom", 16)
	_scroll.add_child(content_margin)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 16)
	content_margin.add_child(_content)

	_shell_box.add_child(_build_nav())


func _build_header() -> Control:
	# Compact persistent status strip. NET WORTH/name/PEND move out of the pinned
	# chrome so the Empire scene is not competing with a second dashboard.
	var panel := PanelContainer.new()
	var header_style := StyleBoxFlat.new()
	header_style.bg_color = Color("#0C1526")
	header_style.border_color = Color("#2A3859")
	header_style.set_border_width_all(1)
	header_style.set_corner_radius_all(22)
	panel.add_theme_stylebox_override("panel", header_style)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	margin.add_child(row)
	var ident := _vbox(2)
	ident.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(ident)
	var brand := HBoxContainer.new()
	brand.add_theme_constant_override("separation", 7)
	ident.add_child(brand)
	var tiny_logo := _label("LIFE.EXE", "MonoSmall")
	tiny_logo.add_theme_font_size_override("font_size", 16)
	tiny_logo.add_theme_color_override("font_color", UITheme.ACCENT)
	brand.add_child(tiny_logo)
	brand.add_child(_label("//", "Tiny"))
	_header_age = _label("", "MonoSmall")
	_header_age.add_theme_font_size_override("font_size", 16)
	brand.add_child(_header_age)
	var cash_line := HBoxContainer.new()
	cash_line.add_theme_constant_override("separation", 8)
	ident.add_child(cash_line)
	var cash_label := _label("CASH", "Tiny")
	cash_label.size_flags_vertical = Control.SIZE_SHRINK_END
	cash_line.add_child(cash_label)
	_header_cash = _label("₹0", "H2")
	_header_cash.add_theme_font_size_override("font_size", 38)
	_header_cash.add_theme_color_override("font_color", UITheme.ACCENT)
	cash_line.add_child(_header_cash)
	var energy_box := _vbox(2)
	energy_box.custom_minimum_size = Vector2(150, 0)
	row.add_child(energy_box)
	var energy_top := HBoxContainer.new()
	energy_top.add_theme_constant_override("separation", 7)
	energy_box.add_child(energy_top)
	energy_top.add_child(_icon("coffee", 22))
	energy_top.add_child(_label("ENERGY", "Tiny"))
	var energy_spacer := Control.new()
	energy_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	energy_top.add_child(energy_spacer)
	_header_energy_label = _label("100 / 100", "MonoSmall")
	energy_top.add_child(_header_energy_label)
	_header_energy = _bar(0, 100, "EnergyBar", 12)
	_header_energy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	energy_box.add_child(_header_energy)
	var settings_btn := _button("SET", "GhostButton", 62)
	settings_btn.custom_minimum_size = Vector2(88, 88)
	settings_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	settings_btn.add_theme_font_size_override("font_size", 18)
	settings_btn.pressed.connect(_open_settings)
	row.add_child(settings_btn)
	return panel


func _build_nav() -> Control:
	var panel := PanelContainer.new()
	panel.theme_type_variation = "NavBar"
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	panel.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	margin.add_child(row)
	var tabs := [
		["life", "Life", "heart"],
		["career", "Career", "briefcase"],
		["business", "Empire", "chart"],
		["wealth", "Wealth", "home"],
		["relationships", "People", "users"],
	]
	for tab in tabs:
		var tab_id: String = tab[0]
		var btn := Button.new()
		btn.theme_type_variation = "NavButton"
		btn.custom_minimum_size = Vector2(0, 102)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_ALL
		var v := VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(v)
		var icon := _icon(str(tab[2]), 30)
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(icon)
		var lbl := _label(str(tab[1]), "Tiny")
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 19)
		v.add_child(lbl)
		_set_mouse_ignore_recursive(v)
		btn.pressed.connect(_switch_tab.bind(tab_id))
		_wire_click(btn)
		row.add_child(btn)
		_nav_buttons[tab_id] = btn
	return panel


func _refresh_header() -> void:
	if _header_cash == null:
		return
	var state: GameState = game.state
	var run := state.run()
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var cash_paise := int(run.get("cash_paise", 0))
	var target := float(cash_paise)
	if is_equal_approx(_display_cash_value, 0.0):
		_display_cash_value = target
	_update_cash_display(target, currency, rates)
	_header_age.text = game.get_age_string() + " · D" + str(game.get_life_days() + 1)
	var max_energy: int = game.max_energy_milli()
	var energy := int(run.get("energy_milli", 0))
	_header_energy.max_value = max_energy
	_header_energy.value = energy
	_header_energy_label.text = "%s / %s" % [Money.compact_energy(energy), Money.compact_energy(max_energy)]


func _update_cash_display(target: float, currency: String, rates: Dictionary) -> void:
	if _cash_tween != null and _cash_tween.is_valid():
		_cash_tween.kill()
	var reduced := bool(game.state.meta().get("reduced_motion", false))
	if reduced or absf(target - _display_cash_value) > float(max(1, int(absf(target - _display_cash_value)))) and absf(target - _display_cash_value) > 5000000.0:
		_display_cash_value = target
		_header_cash.text = Money.format(int(target), currency, rates)
		return
	var start := _display_cash_value
	_cash_tween = create_tween()
	_cash_tween.tween_method(func(value: float):
		_display_cash_value = value
		_header_cash.text = Money.format(int(value), currency, rates)
	, start, target, 0.35)


func _refresh_nav() -> void:
	for tab_id in _nav_buttons:
		var btn: Button = _nav_buttons[tab_id]
		btn.theme_type_variation = "NavActive" if tab_id == _active_tab else "NavButton"


func _switch_tab(tab_id: String) -> void:
	if tab_id == _active_tab:
		return
	_active_tab = tab_id
	_refresh_nav()
	_refresh_tab()
	if not bool(game.state.meta().get("reduced_motion", false)):
		_content.modulate = Color(1, 1, 1, 0.0)
		_content.position = Vector2(18, 0)
		var t := create_tween().set_parallel(true)
		t.tween_property(_content, "modulate", Color.WHITE, 0.18)
		t.tween_property(_content, "position", Vector2.ZERO, 0.18)


func _refresh_tab() -> void:
	if _content == null or not game.has_active_session():
		return
	var scroll_pos := _scroll.scroll_vertical if _scroll != null else 0
	_clear(_content)
	match _active_tab:
		"life": _build_life_tab()
		"career": _build_career_tab()
		"business": _build_business_tab()
		"wealth": _build_wealth_tab()
		"relationships": _build_relationships_tab()
	if _scroll != null:
		_scroll.set_deferred("scroll_vertical", scroll_pos)


# ---------------------------------------------------------------------------
# Life tab
# ---------------------------------------------------------------------------

func _build_life_tab() -> void:
	var state: GameState = game.state
	var run := state.run()
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})

	var job: Dictionary = game.simulation.current_job()
	var bg: Dictionary = content.background_by_id.get(str(run.get("background_id", "")), {})
	var bg_id := str(run.get("background_id", "ordinary"))
	var job_title := str(job.get("title", "Unemployed"))
	var hero := _card("ArtCard")
	var hero_v := _vbox(0)
	hero.add_child(hero_v)
	var net_worth_text := Money.format(game.economy.net_worth(state), currency, rates)
	hero_v.add_child(_art_banner(_origin_art_for(bg_id), 264, "LIFE // " + str(bg.get("name", "Unknown")).to_upper(), str(run.get("name", "Alex")), "%s · AGE %s · DAY %d" % [job_title, game.get_age_string(), game.get_life_days() + 1], net_worth_text + " NET", 24.0))
	var hero_body := MarginContainer.new()
	hero_body.add_theme_constant_override("margin_left", 18)
	hero_body.add_theme_constant_override("margin_right", 18)
	hero_body.add_theme_constant_override("margin_top", 12)
	hero_body.add_theme_constant_override("margin_bottom", 16)
	hero_v.add_child(hero_body)
	var hero_body_v := _vbox(10)
	hero_body.add_child(hero_body_v)
	var hero_stats := GridContainer.new()
	hero_stats.columns = 3
	hero_stats.add_theme_constant_override("h_separation", 8)
	hero_stats.add_theme_constant_override("v_separation", 8)
	hero_body_v.add_child(hero_stats)
	hero_stats.add_child(_mini_stat("CASH", Money.format(int(run.get("cash_paise", 0)), currency, rates)))
	hero_stats.add_child(_mini_stat("PASSIVE / DAY", Money.format(game.economy.passive_per_day(state), currency, rates)))
	hero_stats.add_child(_mini_stat("BUSINESSES", str(game.economy.owned_business_count(state))))
	var vitals_row := HBoxContainer.new()
	vitals_row.add_theme_constant_override("separation", 6)
	hero_body_v.add_child(vitals_row)
	for chip_data in [["HP", int(run.get("attributes", {}).get("health", 0)), UITheme.CORAL], ["MOOD", int(run.get("attributes", {}).get("happiness", 0)), UITheme.PURPLE], ["REP", int(run.get("attributes", {}).get("reputation", 0)), UITheme.GOLD]]:
		var chip := PanelContainer.new()
		chip.theme_type_variation = "ChipMuted"
		var chip_label := _label("%s %d" % [chip_data[0], chip_data[1]], "Tiny")
		chip_label.add_theme_color_override("font_color", chip_data[2])
		chip.add_child(chip_label)
		vitals_row.add_child(chip)
	_content.add_child(hero)

	var goal_views: Dictionary = game.goal_views()
	var focus := _pick_focus_goal(goal_views)
	var focus_card := _card()
	var fv := _vbox(8)
	focus_card.add_child(fv)
	var focus_head := HBoxContainer.new()
	focus_head.add_theme_constant_override("separation", 8)
	fv.add_child(focus_head)
	var focus_title := _label("TODAY'S FOCUS", "Overline")
	focus_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_head.add_child(focus_title)
	var all_goals := _button("ALL DIRECTIVES", "GhostButton", 64)
	all_goals.custom_minimum_size = Vector2(190, 72)
	all_goals.add_theme_font_size_override("font_size", 18)
	all_goals.pressed.connect(_show_goals_modal)
	focus_head.add_child(all_goals)
	if not focus.is_empty():
		var focus_name := _label(str(focus.get("title", "Make a move")), "H2")
		focus_name.add_theme_font_size_override("font_size", 44)
		fv.add_child(focus_name)
		fv.add_child(_wrapped(str(focus.get("description", "")), 22, UITheme.MUTED))
		fv.add_child(_bar(int(focus.get("progress", 0)), int(focus.get("target", 1)), "", 12))
		var focus_meta := HBoxContainer.new()
		fv.add_child(focus_meta)
		var fp := _label("%d / %d" % [int(focus.get("progress", 0)), int(focus.get("target", 1))], "MonoSmall")
		fp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		focus_meta.add_child(fp)
		var reward := _label("REWARD " + _money(int(focus.get("reward_paise", 0))), "MonoSmall")
		reward.add_theme_color_override("font_color", UITheme.GOLD)
		focus_meta.add_child(reward)
	else:
		fv.add_child(_label("Directives cleared.", "H2"))
		fv.add_child(_wrapped("Every current daily and weekly directive is complete. Come back after the UTC reset for a fresh set.", 22, UITheme.MUTED))
	var goals_done := 0
	var goals_total := 0
	for section in ["daily", "weekly"]:
		for g in goal_views.get(section, []):
			goals_total += 1
			if bool(g.get("claimed", false)):
				goals_done += 1
	var goal_summary := _label("%d / %d directives complete · resets in UTC" % [goals_done, goals_total], "Tiny")
	fv.add_child(goal_summary)
	_content.add_child(focus_card)
	_content.add_child(_section_title("ACTIONS", "Energy regenerates every simulated day. Life actions spend it."))
	var work_card := _card("PanelAccent" if job_title != "Unemployed" else "Card")
	var work_v := _vbox(8)
	work_card.add_child(work_v)
	if job.is_empty():
		work_v.add_child(_label("No current role", "H3"))
		work_v.add_child(_wrapped("A job is the most reliable way to turn energy into cash. Browse the Career tab.", 23, UITheme.MUTED))
		var find := _button("FIND WORK", "PrimaryButton", 88)
		find.pressed.connect(func(): _switch_tab("career"))
		work_v.add_child(find)
	else:
		var work_top := HBoxContainer.new()
		work_top.add_theme_constant_override("separation", 12)
		work_v.add_child(work_top)
		work_top.add_child(_icon(str(job.get("icon", "briefcase")), 44))
		var work_info := _vbox(0)
		work_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		work_top.add_child(work_info)
		work_info.add_child(_label("WORK SHIFT · " + job_title, "H3"))
		work_info.add_child(_label("+%s · %s energy · career XP +%s" % [Money.format(int(job.get("salary_paise_per_day", 0)), currency, rates), Money.compact_energy(int(job.get("energy_cost_milli", 0))), str(job.get("xp_gain", 0))], "Muted"))
		var work_btn := _button("CLOCK IN", "PrimaryButton", 88)
		work_btn.custom_minimum_size = Vector2(190, 88)
		work_btn.disabled = int(run.get("energy_milli", 0)) < int(job.get("energy_cost_milli", 0))
		work_btn.pressed.connect(func(): _after_result(game.work_shift(), "cash"))
		work_v.add_child(work_btn)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	for action in content.actions:
		grid.add_child(_action_tile(action))
	_content.add_child(grid)

	_content.add_child(_build_relationship_card())
	_content.add_child(_build_dossier_card())


func _goal_row(goal: Dictionary) -> Control:
	var row := PanelContainer.new()
	row.theme_type_variation = "PanelSunken"
	var v := _vbox(4)
	row.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	var title := _label(str(goal.get("title", "Goal")), "H3")
	title.add_theme_font_size_override("font_size", 25)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var is_claimed := bool(goal.get("claimed", false))
	var status := _label("DONE" if is_claimed else "REWARD " + _money(int(goal.get("reward_paise", 0))), "Tiny")
	status.add_theme_color_override("font_color", UITheme.ACCENT if is_claimed else UITheme.GOLD)
	top.add_child(status)
	v.add_child(_wrapped(str(goal.get("description", "")), 20, UITheme.MUTED))
	var bar := _bar(int(goal.get("progress", 0)), int(goal.get("target", 1)), "", 10)
	v.add_child(bar)
	var progress := _label("%d / %d" % [int(goal.get("progress", 0)), int(goal.get("target", 1))], "Tiny")
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(progress)
	return row


func _action_tile(action: Dictionary) -> Button:
	var energy_cost := int(action.get("energy_milli", 0))
	var cash_cost := int(action.get("cost_paise", 0))
	var action_id := str(action.get("id", ""))
	var available: bool = int(game.state.run().get("energy_milli", 0)) >= energy_cost and game.economy.cash(game.state) >= cash_cost
	var btn := Button.new()
	btn.theme_type_variation = "ChoiceButton"
	btn.custom_minimum_size = Vector2(0, 200)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_stretch_ratio = 1.0
	btn.clip_contents = true
	btn.disabled = not available
	btn.pressed.connect(func(): _after_result(game.perform_action(action_id), "success"))
	_wire_click(btn)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(margin)
	var v := _vbox(4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(top)
	top.add_child(_icon(str(action.get("icon", "spark")), 30))
	var title := _label(str(action.get("title", "Action")), "H3")
	title.add_theme_font_size_override("font_size", 25)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var meta_parts: Array[String] = ["%s EN" % Money.compact_energy(energy_cost)]
	if cash_cost > 0:
		meta_parts.append("-" + _money(cash_cost))
	if int(action.get("earn_paise", 0)) > 0:
		meta_parts.append("+" + _money(int(action.get("earn_paise", 0))))
	var meta := _label(" · ".join(meta_parts), "Tiny")
	meta.add_theme_color_override("font_color", UITheme.ACCENT if available else UITheme.DIM)
	v.add_child(meta)
	var desc := _wrapped(str(action.get("description", "")), 18, UITheme.MUTED)
	v.add_child(desc)
	_set_mouse_ignore_recursive(margin)
	return btn


func _build_relationship_card() -> Control:
	var rel: Dictionary = game.state.run().get("relationship", {})
	var card := _card()
	var v := _vbox(8)
	card.add_child(v)
	if not bool(rel.get("active", false)):
		v.add_child(_section_title("SOMEONE", "A life is more than a balance sheet."))
		v.add_child(_wrapped("No one in your orbit yet. Meeting someone is free; the rest costs time and attention.", 23, UITheme.MUTED))
		var meet := _button("MEET SOMEONE", "SecondaryButton", 84)
		meet.pressed.connect(func(): _after_result(game.relationship_action("meet"), "success"))
		v.add_child(meet)
		return card
	var stage_names: Array = content.relationship.get("stage_names", ["Acquaintance", "Friend", "Dating", "Partner"])
	var stage := clampi(int(rel.get("stage", 0)), 0, stage_names.size() - 1)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	v.add_child(top)
	top.add_child(_art_thumb(_avatar_for(str(rel.get("name", ""))), 88, 88, 44))
	var info := _vbox(0)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(info)
	info.add_child(_label(str(rel.get("name", "Partner")), "H3"))
	info.add_child(_label("%s · compatibility %d" % [str(stage_names[stage]), int(rel.get("compatibility", 0))], "Muted"))
	var open := _button("OPEN", "GhostButton", 64)
	open.custom_minimum_size = Vector2(140, 88)
	open.pressed.connect(func(): _switch_tab("relationships"))
	top.add_child(open)
	v.add_child(_labeled_bar("AFFECTION", int(rel.get("affection", 0)), 100, UITheme.CORAL))
	v.add_child(_labeled_bar("TRUST", int(rel.get("trust", 0)), 100, UITheme.BLUE))
	return card


func _build_achievements_card() -> Control:
	var unlocked: Array = game.state.run().get("achievements", [])
	var card := _card()
	var v := _vbox(6)
	card.add_child(v)
	var top := HBoxContainer.new()
	v.add_child(top)
	var title := _label("ACHIEVEMENTS", "H3")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	top.add_child(_label("%d / %d" % [unlocked.size(), content.achievements.size()], "MonoSmall"))
	var names: Array[String] = []
	for def in content.achievements:
		if unlocked.has(str(def.get("id", ""))):
			names.append(str(def.get("title", "")))
	var summary := "None yet. The first one is close." if names.is_empty() else " · ".join(names.slice(maxi(0, names.size() - 3)))
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 6)
	v.add_child(strip)
	var shown := 0
	for def in content.achievements:
		var ach_id := str(def.get("id", ""))
		var earned := unlocked.has(ach_id)
		if not earned and shown >= 6:
			continue
		var badge := _ach_badge(ach_id, 58)
		badge.modulate = Color.WHITE if earned else Color(1, 1, 1, 0.24)
		strip.add_child(badge)
		shown += 1
	var body := _wrapped(summary, 20, UITheme.MUTED)
	v.add_child(body)
	var settings := _button("VIEW ALL IN SETTINGS", "GhostButton", 66)
	settings.add_theme_font_size_override("font_size", 18)
	settings.pressed.connect(_open_settings)
	v.add_child(settings)
	return card


func _build_feed_card() -> Control:
	var card := _card()
	var v := _vbox(8)
	card.add_child(v)
	v.add_child(_section_title("LIFE FEED", "Recent consequences, wins and warnings."))
	var feed: Array = game.state.run().get("feed", [])
	if feed.is_empty():
		v.add_child(_wrapped("Nothing has happened yet. That is about to change.", 23, UITheme.MUTED))
	else:
		var start := maxi(0, feed.size() - 5)
		for i in range(feed.size() - 1, start - 1, -1):
			var item: Dictionary = feed[i]
			var line := HBoxContainer.new()
			line.add_theme_constant_override("separation", 10)
			var dot := _label("●", "Tiny")
			dot.add_theme_color_override("font_color", _feed_color(str(item.get("kind", "action"))))
			line.add_child(dot)
			var text := _wrapped(str(item.get("text", "")), 20, UITheme.MUTED)
			line.add_child(text)
			v.add_child(line)
	return card


# ---------------------------------------------------------------------------
# Career tab
# ---------------------------------------------------------------------------

func _pick_focus_goal(views: Dictionary) -> Dictionary:
	for section in ["daily", "weekly"]:
		for goal in views.get(section, []):
			if not bool(goal.get("claimed", false)):
				return goal
	var daily: Array = views.get("daily", [])
	return daily[0] if not daily.is_empty() else {}


func _build_dossier_card() -> Control:
	var card := _card()
	var v := _vbox(10)
	card.add_child(v)
	v.add_child(_section_title("DOSSIER", "The details are here when you need them, not on top of every decision."))
	var row := GridContainer.new()
	row.columns = 3
	row.add_theme_constant_override("h_separation", 8)
	v.add_child(row)
	var unlocked: Array = game.state.run().get("achievements", [])
	var buttons := [
		["VITALS", "7 attributes", _show_vitals_modal],
		["AWARDS", "%d / %d" % [unlocked.size(), content.achievements.size()], _show_achievements_modal],
		["ACTIVITY", "Recent events", _show_activity_modal],
	]
	for item in buttons:
		var btn := _button("%s\n%s" % [item[0], item[1]], "SecondaryButton", 92)
		btn.add_theme_font_size_override("font_size", 21)
		btn.pressed.connect(item[2])
		row.add_child(btn)
	return card


func _show_vitals_modal() -> void:
	var run := game.state.run()
	var body := _modal_shell("Vitals", "Attributes gate careers, shape events and set the ceiling on what you can attempt.", 760)
	var stats_grid := GridContainer.new()
	stats_grid.columns = 2
	stats_grid.add_theme_constant_override("h_separation", 12)
	stats_grid.add_theme_constant_override("v_separation", 12)
	for attr in ["health", "happiness", "reputation", "intelligence", "charisma", "discipline", "creativity"]:
		stats_grid.add_child(_stat_tile(attr, int(run.get("attributes", {}).get(attr, 0))))
	body.add_child(stats_grid)
	var bg: Dictionary = content.background_by_id.get(str(run.get("background_id", "")), {})
	body.add_child(_panel_text("Origin", "%s — %s" % [str(bg.get("name", "Unknown")), str(bg.get("perk", ""))]))


func _show_achievements_modal() -> void:
	var unlocked: Array = game.state.run().get("achievements", [])
	var body := _modal_shell("Awards", "%d of %d earned. Each reward is granted exactly once." % [unlocked.size(), content.achievements.size()], 820)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	body.add_child(grid)
	for def in content.achievements:
		var ach_id := str(def.get("id", ""))
		var earned := unlocked.has(ach_id)
		var panel := PanelContainer.new()
		panel.theme_type_variation = "PanelAccent" if earned else "PanelSunken"
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		panel.add_child(h)
		var badge := _ach_badge(ach_id, 64)
		badge.modulate = Color.WHITE if earned else Color(1, 1, 1, 0.22)
		h.add_child(badge)
		var v := _vbox(1)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(v)
		var title := _label(str(def.get("title", "Award")), "H3")
		title.add_theme_font_size_override("font_size", 22)
		v.add_child(title)
		v.add_child(_wrapped(str(def.get("description", "")), 18, UITheme.MUTED))
		v.add_child(_label(("EARNED" if earned else "LOCKED") + "  ·  +" + _money(int(def.get("reward_paise", 0))), "Tiny"))
		grid.add_child(panel)


func _show_activity_modal() -> void:
	var body := _modal_shell("Activity", "The recent life feed, newest first.", 760)
	var feed: Array = game.state.run().get("feed", [])
	if feed.is_empty():
		body.add_child(_para("Nothing has happened yet. That is about to change."))
	else:
		for i in range(feed.size() - 1, maxi(-1, feed.size() - 21), -1):
			var item: Dictionary = feed[i]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			var dot := _label("●", "Tiny")
			dot.add_theme_color_override("font_color", _feed_color(str(item.get("kind", "action"))))
			row.add_child(dot)
			row.add_child(_wrapped(str(item.get("text", "")), 20, UITheme.MUTED))
			body.add_child(row)


func _show_goals_modal() -> void:
	var views := game.goal_views()
	var body := _modal_shell("Directives", "Daily goals reset at UTC midnight. Weekly goals reset on Monday.", 820)
	for section in [["DAILY", "daily"], ["WEEKLY", "weekly"]]:
		body.add_child(_label(str(section[0]), "Overline"))
		for goal in views.get(section[1], []):
			body.add_child(_goal_row(goal))


func _build_career_tab() -> void:
	var state: GameState = game.state
	var run := state.run()
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var job: Dictionary = game.simulation.current_job()
	var card := _card("ArtCard")
	var v := _vbox(0)
	card.add_child(v)
	if job.is_empty():
		v.add_child(_art_banner(HERO_ART, 230, "CAREER // UNEMPLOYED", "Find your first door.", "Every path starts with one application. Service roles have the lowest barrier to entry.", "SEEKING", 24.0))
		var body := MarginContainer.new()
		body.add_theme_constant_override("margin_left", 18)
		body.add_theme_constant_override("margin_right", 18)
		body.add_theme_constant_override("margin_top", 14)
		body.add_theme_constant_override("margin_bottom", 16)
		v.add_child(body)
		var bv := _vbox(8)
		body.add_child(bv)
		bv.add_child(_wrapped("Browse the six career paths below. Take a role when your attributes and skills meet its requirements; you can switch paths later.", 22, UITheme.MUTED))
		var hint := _label("The six paths are listed below. Start with Service if you want the fastest first job.", "Tiny")
		bv.add_child(hint)
	else:
		var path_id := str(job.get("path_id", "service"))
		var xp := int(run.get("career", {}).get("career_xp", 0))
		var shifts := int(run.get("career", {}).get("total_shifts", 0))
		var art_path := _career_art_for_path(path_id)
		v.add_child(_art_banner(art_path, 250, "CAREER // " + str(job.get("path", "")).to_upper(), str(job.get("title", "Job")), "%s/day · workload %d/5 · satisfaction %d" % [Money.format(int(job.get("salary_paise_per_day", 0)), currency, rates), int(job.get("workload", 0)), int(job.get("satisfaction", 0))], "XP %d" % xp, 24.0))
		var body := MarginContainer.new()
		body.add_theme_constant_override("margin_left", 18)
		body.add_theme_constant_override("margin_right", 18)
		body.add_theme_constant_override("margin_top", 14)
		body.add_theme_constant_override("margin_bottom", 16)
		v.add_child(body)
		var bv := _vbox(8)
		body.add_child(bv)
		var work_btn := _button("CLOCK IN  ·  +" + Money.format(int(job.get("salary_paise_per_day", 0)), currency, rates), "PrimaryButton", 92)
		work_btn.disabled = int(run.get("energy_milli", 0)) < int(job.get("energy_cost_milli", 0))
		work_btn.pressed.connect(func(): _after_result(game.work_shift(), "cash"))
		bv.add_child(work_btn)
		var chips := HBoxContainer.new()
		chips.add_theme_constant_override("separation", 6)
		bv.add_child(chips)
		for pair in [["XP", str(xp)], ["SHIFTS", str(shifts)], ["ENERGY", Money.compact_energy(int(job.get("energy_cost_milli", 0)))]]:
			var chip := PanelContainer.new()
			chip.theme_type_variation = "ChipMuted"
			chip.add_child(_label("%s %s" % [pair[0], pair[1]], "Tiny"))
			chips.add_child(chip)
		var next_role := _next_role_in_path(job)
		if not next_role.is_empty():
			var next_panel := PanelContainer.new()
			next_panel.theme_type_variation = "PanelSunken"
			var nv := _vbox(3)
			next_panel.add_child(nv)
			nv.add_child(_label("NEXT STEP · " + str(next_role.get("title", "")), "MonoSmall"))
			var next_status: Dictionary = game.simulation.requirements_for_job(str(next_role.get("id", "")))
			nv.add_child(_wrapped(("Requirements met. The role is open." if next_status.get("ok", false) else "Still needed: " + ", ".join(next_status.get("missing", []))), 19, UITheme.MUTED))
			bv.add_child(next_panel)
	_content.add_child(card)

	var skills_card := _card()
	var sv := _vbox(10)
	skills_card.add_child(sv)
	sv.add_child(_section_title("SKILLS", "Courses cost cash and energy. Work also builds relevant skills."))
	for skill in content.skills:
		sv.add_child(_skill_row(skill, run, currency, rates))
	_content.add_child(skills_card)

	_content.add_child(_section_title("CAREER PATHS", "18 roles across six paths. Requirements are strict; that is the point."))
	for path_name in content.career_path_order:
		var path_box := _card()
		var pv := _vbox(8)
		path_box.add_child(pv)
		var roles: Array = content.career_paths[path_name]
		var path_id := str(roles[0].get("path_id", ""))
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 12)
		head.add_child(_art_thumb(_career_art_for_path(path_id), 108, 72, 12))
		var head_info := _vbox(0)
		head_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(head_info)
		head_info.add_child(_label(str(path_name).to_upper(), "Overline"))
		head_info.add_child(_label("%d roles · one path" % roles.size(), "Tiny"))
		pv.add_child(head)
		for role in roles:
			pv.add_child(_career_row(role, run, currency, rates))
		_content.add_child(path_box)

func _next_role_in_path(current: Dictionary) -> Dictionary:
	var path_id := str(current.get("path_id", ""))
	var roles: Array = content.career_paths.get(str(current.get("path", "")), [])
	var found := false
	for role in roles:
		if found:
			return role
		if str(role.get("id", "")) == str(current.get("id", "")):
			found = true
	return {}


func _skill_row(skill: Dictionary, run: Dictionary, _currency: String, _rates: Dictionary) -> Control:
	var skill_id := str(skill.get("id", ""))
	var level := int(run.get("skills", {}).get(skill_id, 0))
	var row := PanelContainer.new()
	row.theme_type_variation = "PanelSunken"
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	row.add_child(h)
	var left := _vbox(2)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(left)
	var top := HBoxContainer.new()
	left.add_child(top)
	top.add_child(_icon(str(skill.get("icon", "book")), 26))
	var name := _label(str(skill.get("name", skill_id)), "H3")
	name.add_theme_font_size_override("font_size", 24)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name)
	top.add_child(_label("%d" % level, "Mono"))
	var bar := _bar(level, 100, "", 8)
	left.add_child(bar)
	left.add_child(_wrapped("COURSE %s · %s EN · +%d" % [_money(int(skill.get("course_cost_paise", 0))), Money.compact_energy(int(skill.get("course_energy_milli", 0))), int(skill.get("course_gain", 5))], 20, UITheme.DIM))
	var train := _button("TRAIN", "SecondaryButton", 76)
	train.custom_minimum_size = Vector2(138, 88)
	train.add_theme_font_size_override("font_size", 21)
	train.disabled = level >= 100 or game.economy.cash(game.state) < int(skill.get("course_cost_paise", 0)) or int(run.get("energy_milli", 0)) < int(skill.get("course_energy_milli", 0))
	train.pressed.connect(func(): _after_result(game.train_skill(skill_id), "success"))
	h.add_child(train)
	return row


func _career_row(role: Dictionary, run: Dictionary, currency: String, rates: Dictionary) -> Control:
	var job_id := str(role.get("id", ""))
	var status: Dictionary = game.simulation.requirements_for_job(job_id)
	var current := str(run.get("career", {}).get("job_id", "")) == job_id
	var row := PanelContainer.new()
	row.theme_type_variation = "PanelAccent" if current else "PanelSunken"
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	row.add_child(h)
	var left := _vbox(3)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(left)
	var title_line := HBoxContainer.new()
	left.add_child(title_line)
	var title := _label(str(role.get("title", job_id)), "H3")
	title.add_theme_font_size_override("font_size", 24)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_line.add_child(title)
	if current:
		var badge := _label("CURRENT", "Tiny")
		badge.add_theme_color_override("font_color", UITheme.ACCENT)
		title_line.add_child(badge)
	left.add_child(_label("%s / day · %s EN · satisfaction %d" % [Money.format(int(role.get("salary_paise_per_day", 0)), currency, rates), Money.compact_energy(int(role.get("energy_cost_milli", 0))), int(role.get("satisfaction", 0))], "Tiny"))
	var req_text := "Requirements: " + ("met" if status.get("ok", false) else ", ".join(status.get("missing", [])))
	left.add_child(_wrapped(req_text, 18, UITheme.MUTED))
	var btn: Button
	if current:
		btn = _button("ACTIVE", "GhostButton", 76)
		btn.disabled = true
	else:
		btn = _button("TAKE JOB", "SecondaryButton", 76)
		btn.disabled = not bool(status.get("ok", false))
		btn.pressed.connect(func(): _after_result(game.take_job(job_id), "success"))
	btn.custom_minimum_size = Vector2(146, 88)
	btn.add_theme_font_size_override("font_size", 20)
	h.add_child(btn)
	return row


# ---------------------------------------------------------------------------
# Business tab
# ---------------------------------------------------------------------------

func _build_business_tab() -> void:
	var state: GameState = game.state
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var owned_count := game.economy.owned_business_count(state)

	# Empire crest: identity + two resources + one action. No hero art here; the
	# business scene is the hero.
	var summary := _card("ArtCard")
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	summary.add_child(margin)
	var body := _vbox(8)
	margin.add_child(body)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 10)
	body.add_child(title_row)
	var title := _label("Your Empire", "H1")
	title.add_theme_font_size_override("font_size", 40)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title)
	var ops := _label("%d OF 3 OPERATING" % owned_count, "MonoSmall")
	ops.add_theme_color_override("font_color", UITheme.GOLD if owned_count > 0 else UITheme.MUTED)
	ops.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_row.add_child(ops)
	var money_row := HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 18)
	body.add_child(money_row)
	var pbox := _vbox(0)
	pbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	money_row.add_child(pbox)
	pbox.add_child(_label("PASSIVE / DAY", "Overline"))
	var pval := _label(Money.format(game.economy.passive_per_day(state), currency, rates), "H2")
	pval.add_theme_font_size_override("font_size", 34)
	pval.add_theme_color_override("font_color", UITheme.ACCENT)
	pbox.add_child(pval)
	_crest_passive_label = pval
	var cbox := _vbox(0)
	cbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	money_row.add_child(cbox)
	cbox.add_child(_label("VAULT", "Overline"))
	var pending := game.economy.pending(state)
	var pv := _label(Money.format(pending, currency, rates), "H2")
	pv.add_theme_font_size_override("font_size", 34)
	pv.add_theme_color_override("font_color", UITheme.GOLD)
	cbox.add_child(pv)
	_crest_vault_label = pv
	var collect := _button("COLLECT", "GoldButton", 88)
	collect.custom_minimum_size = Vector2(210, 88)
	collect.size_flags_horizontal = Control.SIZE_SHRINK_END
	collect.disabled = pending <= 0
	collect.pressed.connect(func(): _after_result(game.collect_pending(), "cash"))
	money_row.add_child(collect)
	_crest_collect = collect
	_content.add_child(summary)

	var section := _label("YOUR BLOCK", "H2")
	section.add_theme_font_size_override("font_size", 32)
	_content.add_child(section)
	for biz in content.businesses:
		_content.add_child(_plot_tile(biz, state, currency, rates))

	var note := _panel_text("How this works", "Every real minute is one simulated day. Net business profit is added to a pending vault. Collect it to move it into cash. Offline production is capped at 24 hours and cannot be paid twice.")
	_content.add_child(note)


func _plot_art_path(biz_id: String, level: int) -> String:
	var template := str(PLOT_ART.get(biz_id, ""))
	if template.is_empty():
		return HERO_ART
	var tier := "l%d" % clampi(level, 1, 5)
	return template % tier


func _plot_tile(biz: Dictionary, state: GameState, currency: String, rates: Dictionary) -> Control:
	var biz_id := str(biz.get("id", ""))
	var biz_state: Dictionary = state.run().get("businesses", {}).get(biz_id, {})
	var owned := bool(biz_state.get("owned", false))
	var level := int(biz_state.get("upgrade_level", 0))
	var net := 0
	if owned:
		net = game.economy.business_net_for(biz, biz_state)
	else:
		var projected := biz_state.duplicate(true)
		projected["owned"] = true
		projected["reputation"] = int(biz.get("base_reputation", 0))
		net = game.economy.business_net_for(biz, projected)
	var accent := UITheme.ACCENT
	if biz_id == "retail_store":
		accent = UITheme.GOLD
	elif biz_id == "software_startup":
		accent = UITheme.BLUE

	# Scene + plaque. The scene owns ~two thirds of the card and carries no text;
	# the plaque carries three information groups and one full-width action.
	var panel := PanelContainer.new()
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color("#0A111C")
	card_style.border_color = Color(UITheme.GOLD.r, UITheme.GOLD.g, UITheme.GOLD.b, 0.24)
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(24)
	panel.add_theme_stylebox_override("panel", card_style)
	var compact := get_viewport_rect().size.y <= 1400.0
	panel.custom_minimum_size = Vector2(0, 608 if compact else 672)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.clip_contents = true
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var layout := VBoxContainer.new()
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 0)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(layout)

	var art := Control.new()
	art.custom_minimum_size = Vector2(0, 376 if compact else 440)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(art)
	var image := _rounded_texture(_art(_plot_art_path(biz_id, maxi(level, 1))), 24.0)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.modulate = Color.WHITE if owned else Color(0.56, 0.66, 0.84, 0.82)
	art.add_child(image)
	var frame := NinePatchRect.new()
	frame.texture = FRAME_ORNATE
	frame.patch_margin_left = 22
	frame.patch_margin_right = 22
	frame.patch_margin_top = 22
	frame.patch_margin_bottom = 22
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.modulate = Color(1, 1, 1, 0.86 if owned else 0.42)
	art.add_child(frame)

	var footer := PanelContainer.new()
	var plaque := StyleBoxFlat.new()
	plaque.bg_color = Color("#0B1320")
	plaque.border_color = Color(201, 164, 92, 0.55)
	plaque.border_width_top = 1
	plaque.corner_radius_bottom_left = 24
	plaque.corner_radius_bottom_right = 24
	footer.add_theme_stylebox_override("panel", plaque)
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(footer)

	var fm := MarginContainer.new()
	fm.add_theme_constant_override("margin_left", 16)
	fm.add_theme_constant_override("margin_right", 16)
	fm.add_theme_constant_override("margin_top", 12)
	fm.add_theme_constant_override("margin_bottom", 14)
	fm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_child(fm)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 8)
	fv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fm.add_child(fv)

	# Row A: identity and level.
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.custom_minimum_size = Vector2(0, 44)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fv.add_child(head)
	var emblem := PanelContainer.new()
	var emblem_style := StyleBoxFlat.new()
	emblem_style.bg_color = Color("#111D2C")
	emblem_style.border_color = Color(accent.r, accent.g, accent.b, 0.7)
	emblem_style.set_border_width_all(1)
	emblem_style.set_corner_radius_all(19)
	emblem.add_theme_stylebox_override("panel", emblem_style)
	emblem.custom_minimum_size = Vector2(38, 38)
	emblem.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(emblem)
	emblem.add_child(_icon(str(biz.get("icon", "briefcase")), 22))
	var name_label := _label(str(biz.get("name", biz_id)), "H2")
	name_label.add_theme_font_size_override("font_size", 34)
	name_label.add_theme_color_override("font_color", UITheme.IVORY)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(name_label)
	var medal := PanelContainer.new()
	var medal_style := StyleBoxFlat.new()
	medal_style.bg_color = Color("#111D2C")
	medal_style.border_color = Color(201, 164, 92, 0.85)
	medal_style.set_border_width_all(1)
	medal_style.set_corner_radius_all(17)
	medal_style.content_margin_left = 8
	medal_style.content_margin_right = 8
	medal.add_theme_stylebox_override("panel", medal_style)
	medal.custom_minimum_size = Vector2(88, 34)
	medal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	medal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var medal_label := _label(("◆  LV %d" % level) if owned else "AVAILABLE", "Tiny")
	medal_label.add_theme_font_size_override("font_size", 20)
	medal_label.add_theme_color_override("font_color", UITheme.GOLD if owned else UITheme.MUTED)
	medal_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	medal_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	medal.add_child(medal_label)
	head.add_child(medal)

	# Row B: resource and team.
	var money := HBoxContainer.new()
	money.add_theme_constant_override("separation", 8)
	money.custom_minimum_size = Vector2(0, 44)
	money.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fv.add_child(money)
	var coin := PanelContainer.new()
	var coin_style := StyleBoxFlat.new()
	coin_style.bg_color = UITheme.GOLD
	coin_style.border_color = Color("#FFF0C8")
	coin_style.set_border_width_all(1)
	coin_style.set_corner_radius_all(15)
	coin.add_theme_stylebox_override("panel", coin_style)
	coin.custom_minimum_size = Vector2(30, 30)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	money.add_child(coin)
	var glyph := _label("₹", "Tiny")
	glyph.add_theme_color_override("font_color", Color("#071018"))
	glyph.add_theme_font_size_override("font_size", 17)
	coin.add_child(glyph)
	var net_value := _label(Money.format(net, currency, rates), "H2")
	net_value.add_theme_font_size_override("font_size", 38)
	net_value.add_theme_color_override("font_color", UITheme.IVORY)
	net_value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	money.add_child(net_value)
	var per_day := _label("/ day" if owned else "projected / day", "Tiny")
	per_day.add_theme_font_size_override("font_size", 22)
	per_day.add_theme_color_override("font_color", UITheme.MUTED)
	per_day.size_flags_vertical = Control.SIZE_SHRINK_END
	money.add_child(per_day)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	money.add_child(spacer)
	if owned:
		var staff: Array = biz_state.get("employees", [])
		for emp_id in staff.slice(0, 3):
			var emp_data: Dictionary = content.employee_by_id.get(str(emp_id), {})
			if not emp_data.is_empty():
				money.add_child(_crew_badge(emp_data, 32))
		var count := _label("×%d" % staff.size(), "Tiny")
		count.add_theme_font_size_override("font_size", 22)
		count.add_theme_color_override("font_color", UITheme.MUTED)
		count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		money.add_child(count)

	# Row C: one full-width action. It is the card's only input target.
	var cta := Button.new()
	cta.text = "MANAGE  →" if owned else "VIEW  →"
	var normal := StyleBoxFlat.new()
	normal.bg_color = UITheme.GOLD if owned else Color("#111D2C")
	normal.border_color = Color("#FFE5A8") if owned else Color(UITheme.GOLD.r, UITheme.GOLD.g, UITheme.GOLD.b, 0.9)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(12)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#FFD77E") if owned else Color("#182638")
	var press := normal.duplicate() as StyleBoxFlat
	press.bg_color = Color("#E8B44F") if owned else Color("#0F1A28")
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color(0, 0, 0, 0)
	focus.border_color = Color(UITheme.ACCENT.r, UITheme.ACCENT.g, UITheme.ACCENT.b, 0.9)
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(13)
	focus.expand_margin_left = 2
	focus.expand_margin_right = 2
	focus.expand_margin_top = 2
	focus.expand_margin_bottom = 2
	cta.add_theme_stylebox_override("normal", normal)
	cta.add_theme_stylebox_override("hover", hover)
	cta.add_theme_stylebox_override("pressed", press)
	cta.add_theme_stylebox_override("focus", focus)
	cta.add_theme_font_size_override("font_size", 26)
	cta.add_theme_color_override("font_color", Color("#08111C") if owned else UITheme.GOLD)
	cta.add_theme_color_override("font_hover_color", Color("#08111C") if owned else UITheme.GOLD)
	cta.add_theme_color_override("font_pressed_color", Color("#08111C") if owned else UITheme.GOLD)
	cta.custom_minimum_size = Vector2(0, 88)
	cta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cta.focus_mode = Control.FOCUS_ALL
	cta.mouse_filter = Control.MOUSE_FILTER_STOP
	cta.button_down.connect(func():
		cta.pivot_offset = cta.size * 0.5
		cta.scale = Vector2(0.98, 0.98)
	)
	cta.button_up.connect(func(): cta.scale = Vector2.ONE)
	_wire_click(cta)
	cta.pressed.connect(_show_business_hq.bind(biz_id))
	fv.add_child(cta)

	_set_mouse_ignore_recursive(layout)
	# Only the action captures input; ancestors PASS so drags still scroll.
	for node in [money, fv, fm, footer, layout, panel]:
		node.mouse_filter = Control.MOUSE_FILTER_PASS
	cta.mouse_filter = Control.MOUSE_FILTER_STOP
	return panel


func _crew_badge(emp: Dictionary, size: int = 32) -> Control:
	var color := UITheme.ACCENT
	var icon_name := str(emp.get("icon", "users"))
	if icon_name == "briefcase":
		color = UITheme.GOLD
	elif icon_name == "chart":
		color = UITheme.BLUE
	elif icon_name == "home":
		color = UITheme.PURPLE
	elif icon_name == "spark":
		color = UITheme.CORAL
	var badge := PanelContainer.new()
	var ring := StyleBoxFlat.new()
	ring.bg_color = Color("#102033")
	ring.border_color = Color(color.r, color.g, color.b, 0.9)
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(size / 2)
	badge.add_theme_stylebox_override("panel", ring)
	badge.custom_minimum_size = Vector2(size, size)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var initials := ""
	for part in str(emp.get("name", "?")).split(" "):
		if not part.is_empty():
			initials += part.substr(0, 1)
	initials = initials.substr(0, 2).to_upper()
	var label := _label(initials, "Tiny")
	label.add_theme_font_size_override("font_size", 17 if size <= 36 else 21)
	label.add_theme_color_override("font_color", color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(label)
	return badge


func _show_business_hq(biz_id: String) -> void:
	var biz: Dictionary = content.business_by_id.get(biz_id, {})
	if biz.is_empty():
		return
	var state: GameState = game.state
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var biz_state: Dictionary = state.run().get("businesses", {}).get(biz_id, {})
	var owned := bool(biz_state.get("owned", false))
	var level := int(biz_state.get("upgrade_level", 0))
	var body := _modal_shell(str(biz.get("name", biz_id)), str(biz.get("tagline", "")), 1150)
	body.add_child(_art_banner(_plot_art_path(biz_id, maxi(level, 1)), 290, "", "", "", "", 20.0))
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 10)
	var status := _label(("OPERATIONS  //  LV %d / 5" % level) if owned else "FOR SALE", "Overline")
	status.add_theme_color_override("font_color", UITheme.GOLD)
	status_row.add_child(status)
	var spacer_status := Control.new()
	spacer_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(spacer_status)
	status_row.add_child(_wrapped(str(biz.get("category", "business")).to_upper(), 17, UITheme.MUTED))
	body.add_child(status_row)
	body.add_child(_wrapped(str(biz.get("description", "")), 21, UITheme.MUTED))

	var revenue := game.economy.business_revenue_for(biz, biz_state)
	var ops := game.economy.business_operating_for(biz, biz_state)
	var wages := game.economy.employee_wages_for(biz, biz_state)
	var net := game.economy.business_net_for(biz, biz_state)
	if not owned:
		var projected := biz_state.duplicate(true)
		projected["owned"] = true
		projected["reputation"] = int(biz.get("base_reputation", 0))
		revenue = game.economy.business_revenue_for(biz, projected)
		ops = game.economy.business_operating_for(biz, projected)
		wages = 0
		net = revenue - ops
	var hero := PanelContainer.new()
	hero.theme_type_variation = "PanelSunken"
	var hero_row := HBoxContainer.new()
	hero_row.add_theme_constant_override("separation", 12)
	hero.add_child(hero_row)
	var hv := _vbox(5)
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_row.add_child(hv)
	hv.add_child(_label("NET PROFIT / DAY" if owned else "PROJECTED NET / DAY", "Overline"))
	var net_label := _label(Money.format(net, currency, rates), "H1")
	net_label.add_theme_font_size_override("font_size", 56)
	net_label.add_theme_color_override("font_color", UITheme.GOLD)
	hv.add_child(net_label)
	hv.add_child(_wrapped("Revenue %s/day · Operating %s/day · Wages %s/day" % [Money.format(revenue, currency, rates), Money.format(ops, currency, rates), Money.format(wages, currency, rates)], 19, UITheme.MUTED))
	if owned:
		var staff_box := _vbox(4)
		staff_box.size_flags_horizontal = Control.SIZE_SHRINK_END
		hero_row.add_child(staff_box)
		staff_box.add_child(_label("ON THE FLOOR", "Overline"))
		var staff_row := HBoxContainer.new()
		staff_row.add_theme_constant_override("separation", 4)
		staff_box.add_child(staff_row)
		var staff: Array = biz_state.get("employees", [])
		if staff.is_empty():
			staff_row.add_child(_label("No staff yet", "Tiny"))
		else:
			for emp_id in staff:
				var emp_data: Dictionary = content.employee_by_id.get(str(emp_id), {})
				if not emp_data.is_empty():
					staff_row.add_child(_crew_badge(emp_data, 42))
		staff_box.add_child(_label("%d / %d ROLES" % [staff.size(), int(biz.get("max_employees", 0))], "Tiny"))
	body.add_child(hero)

	if not owned:
		body.add_child(_wrapped("This is a projection at base reputation. Acquiring the business makes it operational and unlocks upgrades and staff.", 20, UITheme.DIM))
		var acquire := _button("ACQUIRE FOR " + Money.format(int(biz.get("cost_paise", 0)), currency, rates), "PrimaryButton", 94)
		acquire.disabled = game.economy.cash(state) < int(biz.get("cost_paise", 0))
		acquire.pressed.connect(func():
			var result := game.buy_business(biz_id)
			_after_result(result, "cash")
			if result.get("ok", false):
				_show_business_hq(biz_id)
		)
		body.add_child(acquire)
		return

	body.add_child(_labeled_bar("REPUTATION", int(biz_state.get("reputation", 0)), 100, UITheme.BLUE))
	var ups: Array = biz.get("upgrades", [])
	if level < ups.size():
		var upgrade: Dictionary = ups[level]
		var next_level := level + 1
		var tier_changes := _plot_art_path(biz_id, next_level) != _plot_art_path(biz_id, level)
		var up_box := PanelContainer.new()
		up_box.theme_type_variation = "PanelSunken"
		var uv := _vbox(6)
		up_box.add_child(uv)
		var up_head := HBoxContainer.new()
		up_head.add_theme_constant_override("separation", 10)
		uv.add_child(up_head)
		if tier_changes:
			up_head.add_child(_art_thumb(_plot_art_path(biz_id, next_level), 180, 120, 12))
		var up_info := _vbox(2)
		up_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		up_head.add_child(up_info)
		up_info.add_child(_label("NEXT EVOLUTION · " + str(upgrade.get("name", "Upgrade")), "MonoSmall"))
		up_info.add_child(_wrapped("Revenue +%s/day · Ops +%s/day · Reputation +%d" % [Money.format(int(upgrade.get("revenue_bonus_paise_per_day", 0)), currency, rates), Money.format(int(upgrade.get("operating_bonus_paise_per_day", 0)), currency, rates), int(upgrade.get("reputation_bonus", 0))], 19, UITheme.MUTED))
		if tier_changes:
			up_info.add_child(_label("Upgrading evolves the building art.", "Tiny"))
		var up_btn := _button("UPGRADE · " + Money.format(int(upgrade.get("cost_paise", 0)), currency, rates), "GoldButton", 82)
		up_btn.disabled = game.economy.cash(state) < int(upgrade.get("cost_paise", 0))
		up_btn.pressed.connect(func():
			var result := game.upgrade_business(biz_id)
			_after_result(result, "success")
			if result.get("ok", false):
				_show_business_hq(biz_id)
		)
		uv.add_child(up_btn)
		body.add_child(up_box)
	else:
		body.add_child(_label("FULLY UPGRADED · MASTER TIER", "Accent"))

	body.add_child(_section_title("TEAM", "Staff add revenue and wages. Three roles per business."))
	var hired: Array = biz_state.get("employees", [])
	for emp_id in hired:
		var emp: Dictionary = content.employee_by_id.get(str(emp_id), {})
		body.add_child(_employee_row(emp, true, biz_id, currency, rates))
	if hired.size() < int(biz.get("max_employees", 0)):
		for emp_id in biz.get("employee_ids", []):
			if hired.has(str(emp_id)):
				continue
			var emp: Dictionary = content.employee_by_id.get(str(emp_id), {})
			if emp.is_empty():
				continue
			body.add_child(_employee_row(emp, false, biz_id, currency, rates))



func _employee_row(emp: Dictionary, hired: bool, biz_id: String, currency: String, rates: Dictionary) -> Control:
	var row := PanelContainer.new()
	row.theme_type_variation = "PanelSunken"
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	row.add_child(h)
	var emp_id := str(emp.get("id", ""))
	var emp_data: Dictionary = content.employee_by_id.get(str(emp_id), {})
	if not emp_data.is_empty():
		h.add_child(_crew_badge(emp_data, 52))
	var info := _vbox(1)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(info)
	info.add_child(_label(str(emp.get("name", "Employee")), "H3"))
	info.get_child(0).add_theme_font_size_override("font_size", 21)
	var delta := int(emp.get("revenue_bonus_paise_per_day", 0)) - int(emp.get("wage_paise_per_day", 0))
	info.add_child(_wrapped("+%s revenue · -%s wage · net +%s/day" % [Money.format(int(emp.get("revenue_bonus_paise_per_day", 0)), currency, rates), Money.format(int(emp.get("wage_paise_per_day", 0)), currency, rates), Money.format(delta, currency, rates)], 20, UITheme.DIM))
	if hired:
		h.add_child(_label("ON TEAM", "Tiny"))
	else:
		var hire := _button("HIRE " + Money.format(int(emp.get("hiring_fee_paise", 0)), currency, rates), "GhostButton", 68)
		hire.custom_minimum_size = Vector2(210, 88)
		hire.add_theme_font_size_override("font_size", 17)
		hire.disabled = game.economy.cash(game.state) < int(emp.get("hiring_fee_paise", 0))
		hire.pressed.connect(func(): _after_result(game.hire_employee(biz_id, str(emp.get("id", ""))), "success"))
		h.add_child(hire)
	return row


# ---------------------------------------------------------------------------
# Wealth tab
# ---------------------------------------------------------------------------

func _build_wealth_tab() -> void:
	var state: GameState = game.state
	var run := state.run()
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var overview := _card("PanelAccent")
	var ov := _vbox(8)
	overview.add_child(ov)
	ov.add_child(_section_title("POSITION", "Net worth = cash + savings + pending + business book value + property - liabilities."))
	var nw := _label(Money.format(game.economy.net_worth(state), currency, rates), "H1")
	nw.add_theme_color_override("font_color", UITheme.ACCENT)
	ov.add_child(nw)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	ov.add_child(grid)
	grid.add_child(_finance_tile("CASH", Money.format(int(run.get("cash_paise", 0)), currency, rates), UITheme.TEXT))
	grid.add_child(_finance_tile("SAVINGS", Money.format(int(run.get("savings_paise", 0)), currency, rates), UITheme.BLUE))
	grid.add_child(_finance_tile("PENDING", Money.format(game.economy.pending(state), currency, rates), UITheme.GOLD))
	grid.add_child(_finance_tile("LIABILITIES", Money.format(int(run.get("liabilities_paise", 0)), currency, rates), UITheme.CORAL))
	_content.add_child(overview)

	var savings := _card()
	var sv := _vbox(8)
	savings.add_child(sv)
	var annual := int(content.balance.get("savings", {}).get("annual_interest_bps", 800))
	sv.add_child(_section_title("SAVINGS", "Interest is credited each simulated day at %.2f%% per year." % (float(annual) / 100.0)))
	sv.add_child(_wrapped("Cash in savings is safe, liquid, and contributes to net worth. It does not produce business-level returns.", 23, UITheme.MUTED))
	var save_now := _button("DEPOSIT ALL CASH", "SecondaryButton", 78)
	save_now.disabled = int(run.get("cash_paise", 0)) <= 0
	save_now.pressed.connect(func(): _after_result(game.deposit_savings(int(run.get("cash_paise", 0))), "cash"))
	sv.add_child(save_now)
	var withdraw_all := _button("WITHDRAW ALL SAVINGS", "GhostButton", 72)
	withdraw_all.disabled = int(run.get("savings_paise", 0)) <= 0
	withdraw_all.pressed.connect(func(): _after_result(game.withdraw_savings(int(run.get("savings_paise", 0))), "cash"))
	sv.add_child(withdraw_all)
	_content.add_child(savings)

	_content.add_child(_section_title("PROPERTY", "Five long-term assets. Rent is passive; maintenance is real."))
	for prop in content.properties:
		_content.add_child(_property_card(prop, state, currency, rates))

	var trail := _card()
	var tv := _vbox(6)
	trail.add_child(tv)
	tv.add_child(_section_title("MONEY TRAIL", "A bounded, authoritative record of money movements."))
	tv.add_child(_wrapped("Cash, deposits, purchases, wages and income are all written by the economy service. Open the trail when you want to audit a decision.", 21, UITheme.MUTED))
	var ledger_btn := _button("OPEN MONEY TRAIL", "GhostButton", 78)
	ledger_btn.pressed.connect(_show_ledger_modal)
	tv.add_child(ledger_btn)
	_content.add_child(trail)


func _property_card(prop: Dictionary, state: GameState, currency: String, rates: Dictionary) -> Control:
	var prop_id := str(prop.get("id", ""))
	var owned := bool(state.run().get("properties", {}).get(prop_id, {}).get("owned", false))
	var card := _card("ArtCard")
	var outer := _vbox(0)
	card.add_child(outer)
	var badge := "OWNED" if owned else Money.format(int(prop.get("price_paise", 0)), currency, rates)
	outer.add_child(_art_banner(str(PROPERTY_ART.get(prop_id, HERO_ART)), 190, "WEALTH // PROPERTY", str(prop.get("name", prop_id)), str(prop.get("description", "")), badge, 24.0))
	var body_margin := MarginContainer.new()
	body_margin.add_theme_constant_override("margin_left", 18)
	body_margin.add_theme_constant_override("margin_right", 18)
	body_margin.add_theme_constant_override("margin_top", 12)
	body_margin.add_theme_constant_override("margin_bottom", 16)
	outer.add_child(body_margin)
	var v := _vbox(8)
	body_margin.add_child(v)
	var net := int(prop.get("daily_rent_paise", 0)) - int(prop.get("daily_maintenance_paise", 0))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	v.add_child(grid)
	grid.add_child(_finance_tile("RENT / DAY", "+" + Money.format(int(prop.get("daily_rent_paise", 0)), currency, rates), UITheme.ACCENT))
	grid.add_child(_finance_tile("MAINTENANCE", "-" + Money.format(int(prop.get("daily_maintenance_paise", 0)), currency, rates), UITheme.CORAL))
	grid.add_child(_finance_tile("NET / DAY", Money.format(net, currency, rates), UITheme.GOLD))
	grid.add_child(_finance_tile("VALUE", Money.format(int(prop.get("price_paise", 0)), currency, rates), UITheme.BLUE))
	if not owned:
		var buy := _button("BUY · " + Money.format(int(prop.get("price_paise", 0)), currency, rates), "SecondaryButton", 78)
		buy.disabled = game.economy.cash(state) < int(prop.get("price_paise", 0))
		buy.pressed.connect(func(): _after_result(game.buy_property(prop_id), "cash"))
		v.add_child(buy)
	return card


func _show_ledger_modal() -> void:
	var body := _modal_shell("Money Trail", "The last 100 money movements, newest first.", 780)
	var ledger: Array = game.state.meta().get("ledger", [])
	if ledger.is_empty():
		body.add_child(_para("No transactions yet."))
		return
	var start := maxi(0, ledger.size() - 100)
	for i in range(ledger.size() - 1, start - 1, -1):
		var entry: Dictionary = ledger[i]
		var row := PanelContainer.new()
		row.theme_type_variation = "PanelSunken"
		var h := HBoxContainer.new()
		row.add_child(h)
		var reason := _wrapped(str(entry.get("reason", "Transaction")), 19, UITheme.MUTED)
		reason.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(reason)
		var amount := int(entry.get("amount_paise", 0))
		var amt := _label(("+" if amount > 0 else "") + _money(amount), "Tiny")
		amt.add_theme_color_override("font_color", UITheme.ACCENT if amount > 0 else UITheme.GOLD)
		h.add_child(amt)
		body.add_child(row)


func _build_ledger_card() -> Control:
	var card := _card()
	var v := _vbox(6)
	card.add_child(v)
	v.add_child(_section_title("RECENT TRANSACTIONS", "The last few entries from the authoritative ledger."))
	var ledger: Array = game.state.meta().get("ledger", [])
	if ledger.is_empty():
		v.add_child(_label("No transactions yet.", "Muted"))
	else:
		var start := maxi(0, ledger.size() - 7)
		for i in range(ledger.size() - 1, start - 1, -1):
			var entry: Dictionary = ledger[i]
			var row := HBoxContainer.new()
			row.add_child(_wrapped(str(entry.get("reason", "Transaction")), 19, UITheme.MUTED))
			var amount := int(entry.get("amount_paise", 0))
			var amt_label := _label(("+" if amount > 0 else "") + Money.format(amount, str(game.state.meta().get("currency", "INR")), content.balance.get("currency", {}).get("rates_to_inr", {})), "Tiny")
			amt_label.add_theme_color_override("font_color", UITheme.ACCENT if amount > 0 else UITheme.MUTED)
			row.add_child(amt_label)
			v.add_child(row)
	return card


# ---------------------------------------------------------------------------
# Relationships tab
# ---------------------------------------------------------------------------

func _build_relationships_tab() -> void:
	var rel: Dictionary = game.state.run().get("relationship", {})
	var active := bool(rel.get("active", false))
	var stage_names: Array = content.relationship.get("stage_names", ["Acquaintance", "Friend", "Dating", "Partner"])
	var card := _card("ArtCard")
	var outer := _vbox(0)
	card.add_child(outer)
	if not active:
		outer.add_child(_art_banner(str(EVENT_ART["unexpected_opportunity"]), 260, "PEOPLE // NO CONNECTIONS", "The people you haven't met yet.", "A life is more than a balance sheet. Meeting someone starts a relationship arc; compatibility shapes how quickly it grows.", "OPEN", 24.0))
		var body := MarginContainer.new()
		body.add_theme_constant_override("margin_left", 18)
		body.add_theme_constant_override("margin_right", 18)
		body.add_theme_constant_override("margin_top", 14)
		body.add_theme_constant_override("margin_bottom", 16)
		outer.add_child(body)
		var bv := _vbox(10)
		body.add_child(bv)
		bv.add_child(_wrapped("Meeting someone is free. There are three milestones: Friend, Dating and Partner. Affection and trust are earned in actions, not bought.", 23, UITheme.MUTED))
		var meet := _button("MEET SOMEONE", "PrimaryButton", 92)
		meet.pressed.connect(func(): _after_result(game.relationship_action("meet"), "success"))
		bv.add_child(meet)
		_content.add_child(card)
		_content.add_child(_relationship_milestones(0))
		return
	var stage := clampi(int(rel.get("stage", 0)), 0, stage_names.size() - 1)
	outer.add_child(_portrait_banner(str(rel.get("name", "Partner")), str(stage_names[stage]), "Compatibility %d/100 · Affection %d · Trust %d" % [int(rel.get("compatibility", 0)), int(rel.get("affection", 0)), int(rel.get("trust", 0))]))
	var body := MarginContainer.new()
	body.add_theme_constant_override("margin_left", 18)
	body.add_theme_constant_override("margin_right", 18)
	body.add_theme_constant_override("margin_top", 14)
	body.add_theme_constant_override("margin_bottom", 16)
	outer.add_child(body)
	var v := _vbox(10)
	body.add_child(v)
	v.add_child(_labeled_bar("AFFECTION", int(rel.get("affection", 0)), 100, UITheme.CORAL))
	v.add_child(_labeled_bar("TRUST", int(rel.get("trust", 0)), 100, UITheme.BLUE))
	var thresholds: Array = content.relationship.get("commit_thresholds", [20, 50, 80])
	if stage < 3:
		var threshold := int(thresholds[mini(stage, thresholds.size() - 1)])
		v.add_child(_wrapped("Next milestone: %s at %d Affection and %d Trust." % [str(stage_names[stage + 1]), threshold, threshold], 20, UITheme.DIM))
	else:
		v.add_child(_label("Life Partner. This one is not a metric.", "Accent"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	v.add_child(grid)
	for action in content.relationship.get("actions", []):
		if str(action.get("id", "")) == "meet":
			continue
		var action_id := str(action.get("id", ""))
		var btn := _button(str(action.get("title", action_id)), "SecondaryButton", 86)
		var cost_parts: Array[String] = []
		if int(action.get("cost_paise", 0)) > 0:
			cost_parts.append(_money(int(action.get("cost_paise", 0))))
		if int(action.get("energy_milli", 0)) > 0:
			cost_parts.append(Money.compact_energy(int(action.get("energy_milli", 0))) + " EN")
		if not cost_parts.is_empty():
			btn.text = "%s\n%s" % [str(action.get("title", action_id)), " · ".join(cost_parts)]
		btn.add_theme_font_size_override("font_size", 21)
		var can_afford := game.economy.cash(game.state) >= int(action.get("cost_paise", 0)) and int(game.state.run().get("energy_milli", 0)) >= int(action.get("energy_milli", 0))
		if action_id == "commit" and stage >= 3:
			can_afford = false
		btn.disabled = not can_afford
		btn.pressed.connect(func(): _after_result(game.relationship_action(action_id), "success"))
		grid.add_child(btn)
	_content.add_child(card)
	_content.add_child(_relationship_milestones(stage))

func _relationship_milestones(stage: int) -> Control:
	var card := _card()
	var v := _vbox(8)
	card.add_child(v)
	v.add_child(_section_title("MILESTONES", "Three stages. No shortcuts."))
	var names: Array = content.relationship.get("stage_names", ["Acquaintance", "Friend", "Dating", "Partner"])
	var thresholds: Array = content.relationship.get("commit_thresholds", [20, 50, 80])
	for i in range(1, 4):
		var met := stage >= i
		var row := PanelContainer.new()
		row.theme_type_variation = "PanelAccent" if met else "PanelSunken"
		var h := HBoxContainer.new()
		row.add_child(h)
		var text := _wrapped("%s · %s" % [str(names[i]), "complete" if met else "%d affection / trust" % int(thresholds[i - 1])], 23, UITheme.ACCENT if met else UITheme.MUTED)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if met:
			text.add_theme_color_override("font_color", UITheme.ACCENT)
		h.add_child(text)
		h.add_child(_label("✓" if met else "—", "Mono"))
		v.add_child(row)
	return card


# ---------------------------------------------------------------------------
# Shared widgets
# ---------------------------------------------------------------------------

func _art(path: String) -> Texture2D:
	if not _art_cache.has(path):
		if ResourceLoader.exists(path):
			_art_cache[path] = load(path)
		else:
			_art_cache[path] = null
	return _art_cache[path]


func _rounded_texture(texture: Texture2D, radius: float = 22.0) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = texture
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = ROUNDED_ART_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("radius", radius)
	mat.set_shader_parameter("rect_size", Vector2(600, 240))
	tr.material = mat
	tr.resized.connect(func():
		mat.set_shader_parameter("rect_size", tr.size)
	)
	return tr


func _gradient_texture(colors: Array, offsets: Array) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray(colors)
	grad.offsets = PackedFloat32Array(offsets)
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 64
	tex.height = 256
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	return tex


func _overlay_gradient(target: Control, top_alpha: float = 0.0, bottom_alpha: float = 0.94, offsets: Array = [0.0, 0.55, 1.0]) -> void:
	var colors := [Color(0.02, 0.03, 0.05, top_alpha), Color(0.02, 0.03, 0.05, bottom_alpha * 0.66), Color(0.02, 0.03, 0.05, bottom_alpha)]
	var tr := TextureRect.new()
	tr.texture = _gradient_texture(colors, offsets)
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	target.add_child(tr)


func _art_banner(path: String, height: int, overline: String = "", title: String = "", detail: String = "", badge: String = "", radius: float = 22.0) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, height)
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.clip_contents = true
	var tex := _art(path)
	if tex != null:
		var image := _rounded_texture(tex, radius)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.add_child(image)
	var tint := ColorRect.new()
	tint.color = Color(0.02, 0.03, 0.06, 0.14)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(tint)
	_overlay_gradient(holder, 0.02, 0.93)
	if not badge.is_empty():
		var badge_margin := MarginContainer.new()
		badge_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		badge_margin.add_theme_constant_override("margin_left", 18)
		badge_margin.add_theme_constant_override("margin_right", 18)
		badge_margin.add_theme_constant_override("margin_top", 16)
		badge_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(badge_margin)
		var badge_row := HBoxContainer.new()
		badge_row.alignment = BoxContainer.ALIGNMENT_END
		badge_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_margin.add_child(badge_row)
		var chip := PanelContainer.new()
		chip.theme_type_variation = "Chip"
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(_label(badge, "MonoSmall"))
		badge_row.add_child(chip)
	if not title.is_empty() or not overline.is_empty() or not detail.is_empty():
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 22)
		margin.add_theme_constant_override("margin_right", 22)
		margin.add_theme_constant_override("margin_bottom", 18)
		margin.add_theme_constant_override("margin_top", 18)
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(margin)
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_END
		v.add_theme_constant_override("separation", 2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.add_child(v)
		if not overline.is_empty():
			var over := _label(overline, "Overline")
			over.add_theme_color_override("font_color", UITheme.GOLD)
			v.add_child(over)
		if not title.is_empty():
			var heading := _label(title, "H2")
			heading.add_theme_font_size_override("font_size", 46)
			heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(heading)
		if not detail.is_empty():
			var d := _wrapped(detail, 21, UITheme.IVORY)
			v.add_child(d)
		_set_mouse_ignore_recursive(v)
	return holder


func _portrait_banner(name: String, stage_name: String, detail: String, height: int = 300) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, height)
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.clip_contents = true
	var bg := _art(str(EVENT_ART.get("unexpected_opportunity", HERO_ART)))
	if bg != null:
		var image := _rounded_texture(bg, 24.0)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.add_child(image)
	var tint := ColorRect.new()
	tint.color = Color(0.02, 0.03, 0.06, 0.35)
	tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(tint)
	_overlay_gradient(holder, 0.15, 0.92)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(margin)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 16)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(h)
	h.add_child(_art_thumb(_avatar_for(name), 152, 152, 76))
	var info := _vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(info)
	info.add_child(_label("PEOPLE // RELATIONSHIP", "Overline"))
	var name_label := _label(name, "H2")
	name_label.add_theme_font_size_override("font_size", 54)
	info.add_child(name_label)
	info.add_child(_wrapped(detail, 21, UITheme.IVORY))
	var chip_margin := MarginContainer.new()
	chip_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chip_margin.add_theme_constant_override("margin_right", 18)
	chip_margin.add_theme_constant_override("margin_top", 16)
	chip_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(chip_margin)
	var chip_row := HBoxContainer.new()
	chip_row.alignment = BoxContainer.ALIGNMENT_END
	chip_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip_margin.add_child(chip_row)
	var chip := PanelContainer.new()
	chip.theme_type_variation = "Chip"
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.add_child(_label(stage_name, "Tiny"))
	chip_row.add_child(chip)
	_set_mouse_ignore_recursive(holder)
	return holder


func _art_thumb(path: String, width: int, height: int, radius: float = 14.0) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(width, height)
	holder.clip_contents = true
	var tex := _art(path)
	if tex != null:
		var image := _rounded_texture(tex, radius)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.add_child(image)
	return holder


func _ach_badge(ach_id: String, size: int) -> Control:
	var path := str(ACHIEVEMENT_ART.get(ach_id, ""))
	if path.is_empty():
		return _icon("spark", size)
	return _art_thumb(path, size, size, float(size) * 0.5)


func _avatar_for(name: String) -> String:
	var names: Array = content.relationship.get("names", [])
	var idx := names.find(name)
	if idx < 0:
		idx = abs(name.hash()) % AVATAR_ART.size()
	return str(AVATAR_ART[idx % AVATAR_ART.size()])


func _career_art_for_path(path_id: String) -> String:
	return str(CAREER_ART.get(path_id, HERO_ART))


func _origin_art_for(bg_id: String) -> String:
	return str(ORIGIN_ART.get(bg_id, HERO_ART))


func _label(text: String, variation: String = "") -> Label:
	var label := Label.new()
	label.text = text
	if not variation.is_empty():
		label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	return label


func _rich_button(title: String, description: String, variation: String = "ChoiceButton", min_height: int = 100) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.theme_type_variation = variation
	btn.custom_minimum_size = Vector2(0, maxi(min_height, 96))
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_ALL
	_wire_click(btn)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	btn.add_child(margin)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(v)
	var title_label := _label(title, "H3")
	title_label.add_theme_font_size_override("font_size", 26)
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(title_label)
	if not description.is_empty():
		v.add_child(_wrapped(description, 20, UITheme.MUTED))
	_set_mouse_ignore_recursive(margin)
	return btn


func _wrapped(text: String, font_size: int = 22, color: Color = UITheme.MUTED, centered: bool = false) -> RichTextLabel:
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = centered
	rt.fit_content = true
	rt.scroll_active = false
	rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rt.add_theme_font_size_override("normal_font_size", font_size)
	rt.add_theme_color_override("default_color", color)
	if centered:
		rt.text = "[center]%s[/center]" % text.replace("[", "[lb]")
	else:
		rt.text = text
	return rt


func _button(text: String, variation: String = "", min_height: int = 88) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.theme_type_variation = variation if not variation.is_empty() else "SecondaryButton"
	btn.custom_minimum_size = Vector2(0, maxi(min_height, 88))
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_ALL
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.button_down.connect(func():
		btn.pivot_offset = btn.size * 0.5
		btn.scale = Vector2(0.985, 0.985)
	)
	btn.button_up.connect(func(): btn.scale = Vector2.ONE)
	btn.mouse_exited.connect(func(): btn.scale = Vector2.ONE)
	_wire_click(btn)
	return btn


func _card(variation: String = "Card") -> PanelContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = variation
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return panel


func _vbox(separation: int = 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v


func _section_title(title: String, subtitle: String = "") -> VBoxContainer:
	var v := _vbox(2)
	var h := HBoxContainer.new()
	v.add_child(h)
	var t := _label(title, "H3")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	if not subtitle.is_empty():
		v.add_child(_wrapped(subtitle, 20, UITheme.MUTED))
	return v


func _mini_stat(label_text: String, value: String) -> Control:
	var panel := PanelContainer.new()
	panel.theme_type_variation = "PanelSunken"
	var v := _vbox(0)
	panel.add_child(v)
	v.add_child(_label(label_text, "Tiny"))
	v.add_child(_label(value, "Mono"))
	return panel


func _stat_tile(attr: String, value: int) -> Control:
	var panel := PanelContainer.new()
	panel.theme_type_variation = "PanelSunken"
	var v := _vbox(5)
	panel.add_child(v)
	var h := HBoxContainer.new()
	v.add_child(h)
	var label := _label(_pretty(attr), "Muted")
	label.add_theme_font_size_override("font_size", 20)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(label)
	h.add_child(_label(str(value), "Mono"))
	var bar := _bar(value, 100, _bar_variation(attr), 9)
	v.add_child(bar)
	return panel


func _labeled_bar(label_text: String, value: int, max_value: int, color: Color) -> Control:
	var v := _vbox(4)
	var h := HBoxContainer.new()
	h.add_child(_label(label_text, "Tiny"))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(spacer)
	var val := _label("%d / %d" % [value, max_value], "Tiny")
	val.add_theme_color_override("font_color", color)
	h.add_child(val)
	v.add_child(h)
	var bar := _bar(value, max_value, "", 10)
	var fill := bar.get_theme_stylebox("fill")
	if fill is StyleBoxFlat:
		fill.bg_color = color
	v.add_child(bar)
	return v


func _bar(value: int, max_value: int, variation: String = "", height: int = 12) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = max_value
	bar.value = clampi(value, 0, max_value)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	if not variation.is_empty():
		bar.theme_type_variation = variation
	return bar


func _growth_pips(current: int, total: int) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	for i in total:
		var pip := _label("●", "Tiny")
		pip.add_theme_font_size_override("font_size", 18)
		pip.add_theme_color_override("font_color", UITheme.GOLD if i < current else UITheme.DIM.darkened(0.25))
		row.add_child(pip)
	return row


func _finance_tile(label_text: String, value: String, color: Color) -> Control:
	var panel := PanelContainer.new()
	panel.theme_type_variation = "PanelSunken"
	var v := _vbox(0)
	panel.add_child(v)
	v.add_child(_label(label_text, "Tiny"))
	var val := _label(value, "Mono")
	val.add_theme_color_override("font_color", color)
	v.add_child(val)
	return panel


func _icon(name: String, size: int) -> TextureRect:
	var path := str(ICON_PATHS.get(name, ICON_PATHS["spark"]))
	var rect := TextureRect.new()
	if ResourceLoader.exists(path):
		rect.texture = load(path)
	rect.custom_minimum_size = Vector2(size, size)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _icon_texture(texture: Texture2D, size: int) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.custom_minimum_size = Vector2(size, size)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _panel_text(title: String, body: String) -> Control:
	var panel := _card()
	var v := _vbox(4)
	panel.add_child(v)
	v.add_child(_label(title.to_upper(), "MonoSmall"))
	var label := _label(body, "Muted")
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(label)
	return panel


func _wire_click(btn: Button) -> void:
	btn.pressed.connect(func():
		Sfx.play("click")
		Sfx.haptic(8)
	)


func _set_mouse_ignore_recursive(node: Node) -> void:
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_set_mouse_ignore_recursive(child)


func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


func _money(paise: int) -> String:
	var currency := str(game.state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	return Money.format(paise, currency, rates)


func _pretty(text: String) -> String:
	var parts := text.replace("_", " ").split(" ")
	var out: Array[String] = []
	for p in parts:
		if p.is_empty():
			continue
		out.append(p.substr(0, 1).to_upper() + p.substr(1))
	return " ".join(out)


func _bar_variation(attr: String) -> String:
	match attr:
		"health":
			return "MoodBar"
		"happiness":
			return "MoodBar"
		"reputation":
			return "EnergyBar"
		_:
			return ""


func _feed_color(kind: String) -> Color:
	match kind:
		"achievement", "goal":
			return UITheme.GOLD
		"event", "warning", "error":
			return UITheme.CORAL
		"wealth", "business", "career":
			return UITheme.ACCENT
		_:
			return UITheme.BLUE


# ---------------------------------------------------------------------------
# Modals
# ---------------------------------------------------------------------------

func _modal_shell(title_text: String, subtitle: String = "", content_height: int = 760, allow_close: bool = true) -> VBoxContainer:
	_clear(_overlay_layer)
	_modal_prev_focus = get_viewport().gui_get_focus_owner()
	if _shell_root != null:
		_shell_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
		_shell_root.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	_overlay_layer.visible = true
	_overlay_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.05, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var safe_l := 16
	var safe_r := 16
	var safe_t := 24
	var safe_b := 24
	if _shell_safe != null:
		safe_l = _shell_safe.get_theme_constant("margin_left")
		safe_r = _shell_safe.get_theme_constant("margin_right")
		safe_t = _shell_safe.get_theme_constant("margin_top")
		safe_b = _shell_safe.get_theme_constant("margin_bottom")
	center.offset_left = safe_l
	center.offset_top = safe_t
	center.offset_right = -safe_r
	center.offset_bottom = -safe_b
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_layer.add_child(center)
	var panel := PanelContainer.new()
	panel.theme_type_variation = "Modal"
	panel.custom_minimum_size = Vector2(650, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(panel)
	_active_modal_panel = panel
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	panel.add_child(outer)
	var header := _vbox(2)
	outer.add_child(header)
	header.add_child(_label(title_text.to_upper(), "H2"))
	if not subtitle.is_empty():
		header.add_child(_wrapped(subtitle, 20, UITheme.MUTED))
	var scroll := ScrollContainer.new()
	var max_scroll := maxi(360, int(get_viewport_rect().size.y) - safe_t - safe_b - 310)
	content_height = mini(content_height, max_scroll)
	scroll.custom_minimum_size = Vector2(600, content_height)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	outer.add_child(scroll)
	_active_modal_scroll = scroll
	var content_box := VBoxContainer.new()
	content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_box.add_theme_constant_override("separation", 12)
	scroll.add_child(content_box)
	_active_modal_content = content_box
	if allow_close:
		var close := _button("CLOSE", "GhostButton", 74)
		close.pressed.connect(_close_modal)
		outer.add_child(close)
		close.call_deferred("grab_focus")
	_modal_open = true
	return content_box


func _close_modal() -> void:
	_overlay_layer.visible = false
	_overlay_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clear(_overlay_layer)
	if _shell_root != null:
		_shell_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
		_shell_root.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
	_modal_open = false
	_modal_kind = ""
	if _modal_prev_focus != null and is_instance_valid(_modal_prev_focus):
		_modal_prev_focus.grab_focus()
	_modal_prev_focus = null


func _show_creation(overwrite_warning: bool) -> void:
	if game.has_save() and overwrite_warning:
		_confirm("REPLACE EXISTING LIFE?", "Starting a new life will overwrite your current local save. Your previous save is kept as a backup, but there is no cloud recovery.", "START NEW LIFE", func(): _show_creation(false), false, true)
		return
	_creation_return_to_shell = game.has_active_session()
	if _creation_layer != null:
		_creation_layer.queue_free()
		_creation_layer = null
	if _title_layer != null:
		_title_layer.visible = false
	if _shell_root != null:
		_shell_root.visible = false
	_selected_background = "ordinary"
	_creation_layer = Control.new()
	_creation_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_creation_layer)
	move_child(_creation_layer, get_child_count() - 1)
	if _overlay_layer != null:
		move_child(_overlay_layer, get_child_count() - 1)
	if _toast_layer != null:
		move_child(_toast_layer, get_child_count() - 1)

	var bg := ColorRect.new()
	bg.color = UITheme.BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_creation_layer.add_child(bg)
	var paper := TextureRect.new()
	paper.texture = PAPER
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	paper.modulate = Color(1, 1, 1, 0.05)
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_creation_layer.add_child(paper)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 28)
	safe.add_theme_constant_override("margin_right", 28)
	safe.add_theme_constant_override("margin_top", 20)
	safe.add_theme_constant_override("margin_bottom", 18)
	_creation_layer.add_child(safe)
	_creation_safe = safe
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	safe.add_child(root)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	root.add_child(top)
	var back := _button("← BACK", "GhostButton", 76)
	back.custom_minimum_size = Vector2(130, 88)
	back.add_theme_font_size_override("font_size", 22)
	back.pressed.connect(_close_creation)
	top.add_child(back)
	var step := VBoxContainer.new()
	step.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(step)
	step.add_child(_label("ORIGIN PROTOCOL", "Overline"))
	step.add_child(_label("STEP 01 / 01 · NEW LIFE", "Tiny"))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	root.add_child(scroll)
	var content_margin := MarginContainer.new()
	content_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_margin.add_theme_constant_override("margin_right", 4)
	scroll.add_child(content_margin)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 18)
	content_margin.add_child(page)
	_creation_page = page

	page.add_child(_art_banner(HERO_ART, 300, "A NEW LIFE // SETUP", "Every life begins somewhere.", "You did not choose the starting conditions. You do choose what happens next.", "", 24.0))

	var name_card := _card("ArtCard")
	var name_margin := MarginContainer.new()
	name_margin.add_theme_constant_override("margin_left", 20)
	name_margin.add_theme_constant_override("margin_right", 20)
	name_margin.add_theme_constant_override("margin_top", 18)
	name_margin.add_theme_constant_override("margin_bottom", 18)
	name_card.add_child(name_margin)
	var name_v := _vbox(8)
	name_margin.add_child(name_v)
	name_v.add_child(_section_title("YOUR NAME", "The name on the file. It can be anything you like."))
	_creation_name_edit = LineEdit.new()
	_creation_name_edit.text = "Alex"
	_creation_name_edit.max_length = 24
	_creation_name_edit.custom_minimum_size = Vector2(0, 100)
	_creation_name_edit.placeholder_text = "Your name"
	name_v.add_child(_creation_name_edit)
	page.add_child(name_card)

	page.add_child(_section_title("WHERE IT BEGINS", "Each origin changes your starting capital, attributes and instincts. None is a difficulty setting; each is a different first act."))
	_background_buttons = {}
	_origin_markers = {}
	for i in self.content.backgrounds.size():
		var background: Dictionary = self.content.backgrounds[i]
		var bg_id := str(background.get("id", ""))
		var card := _origin_card(background, i)
		page.add_child(card)
	var note := _panel_text("A note on origins", "These are fictional starting circumstances, not statements about real families. The game uses cash, attributes and opportunity to create different strategies, never to suggest one kind of life is worth more than another.")
	page.add_child(note)

	var footer := PanelContainer.new()
	footer.theme_type_variation = "Glass"
	root.add_child(footer)
	var footer_margin := MarginContainer.new()
	footer_margin.add_theme_constant_override("margin_left", 18)
	footer_margin.add_theme_constant_override("margin_right", 18)
	footer_margin.add_theme_constant_override("margin_top", 12)
	footer_margin.add_theme_constant_override("margin_bottom", 12)
	footer.add_child(footer_margin)
	var footer_row := HBoxContainer.new()
	footer_row.add_theme_constant_override("separation", 14)
	footer_margin.add_child(footer_row)
	var selection_box := VBoxContainer.new()
	selection_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_row.add_child(selection_box)
	selection_box.add_child(_label("YOUR ORIGIN", "Overline"))
	_creation_selected_label = _label("", "SerifSmall")
	_creation_selected_label.add_theme_font_size_override("font_size", 27)
	selection_box.add_child(_creation_selected_label)
	_creation_selected_cash = _label("", "MonoSmall")
	_creation_selected_cash.add_theme_color_override("font_color", UITheme.GOLD)
	selection_box.add_child(_creation_selected_cash)
	_creation_begin = _button("BEGIN LIFE", "PrimaryButton", 96)
	_creation_begin.custom_minimum_size = Vector2(240, 96)
	_creation_begin.pressed.connect(_start_new_life)
	footer_row.add_child(_creation_begin)
	_select_background("ordinary")


func _origin_card(background: Dictionary, index: int) -> Button:
	var bg_id := str(background.get("id", ""))
	var btn := Button.new()
	btn.theme_type_variation = "OriginCard"
	btn.custom_minimum_size = Vector2(0, 330)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(_select_background.bind(bg_id))
	_wire_click(btn)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(margin)
	var card_v := VBoxContainer.new()
	card_v.add_theme_constant_override("separation", 0)
	card_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(card_v)
	var art_path := _origin_art_for(bg_id)
	var header := _art_banner(art_path, 206, "ORIGIN 0%d" % (index + 1), str(background.get("name", bg_id)), "", _money(int(background.get("cash_paise", 0))) + " START", 22.0)
	var marker_margin := MarginContainer.new()
	marker_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	marker_margin.add_theme_constant_override("margin_left", 14)
	marker_margin.add_theme_constant_override("margin_top", 12)
	marker_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var marker_row := HBoxContainer.new()
	marker_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marker_margin.add_child(marker_row)
	var marker := PanelContainer.new()
	marker.theme_type_variation = "Chip"
	marker.visible = false
	marker.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	marker.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	marker.add_child(_label("◆  SELECTED", "Tiny"))
	marker_row.add_child(marker)
	header.add_child(marker_margin)
	_origin_markers[bg_id] = marker
	card_v.add_child(header)
	var body_margin := MarginContainer.new()
	body_margin.add_theme_constant_override("margin_left", 18)
	body_margin.add_theme_constant_override("margin_right", 18)
	body_margin.add_theme_constant_override("margin_top", 12)
	body_margin.add_theme_constant_override("margin_bottom", 14)
	body_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_v.add_child(body_margin)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 4)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body_margin.add_child(body)
	var perk := _label(str(background.get("perk", "")), "Tiny")
	perk.add_theme_color_override("font_color", UITheme.GOLD)
	body.add_child(perk)
	body.add_child(_wrapped(str(background.get("description", "")), 20, UITheme.MUTED))
	_set_mouse_ignore_recursive(margin)
	_background_buttons[bg_id] = btn
	return btn


func _select_background(bg_id: String) -> void:
	_selected_background = bg_id
	for id in _background_buttons:
		_background_buttons[id].theme_type_variation = "OriginCardSelected" if id == bg_id else "OriginCard"
	for id in _origin_markers:
		_origin_markers[id].visible = id == bg_id
	if _creation_selected_label != null:
		var background: Dictionary = content.background_by_id.get(bg_id, {})
		_creation_selected_label.text = str(background.get("name", bg_id))
		if _creation_selected_cash != null:
			_creation_selected_cash.text = _money(int(background.get("cash_paise", 0))) + " starting cash"
	Sfx.play("click")


func _start_new_life() -> void:
	var player_name := "Alex"
	if _creation_name_edit != null:
		player_name = _creation_name_edit.text
	var result: Dictionary = game.new_life(player_name, _selected_background)
	if not result.get("ok", false):
		_show_toast(str(result.get("message", "Could not start life.")), "error")
		return
	_close_creation()
	_show_game_shell()
	_flush_pending_modals()


func _close_creation() -> void:
	if _creation_layer != null:
		_creation_layer.queue_free()
		_creation_layer = null
	if _creation_return_to_shell and game.has_active_session():
		_show_game_shell()
	else:
		_show_title()

func _show_tutorial() -> void:
	if _modal_open:
		return
	_modal_kind = "tutorial"
	var body := _modal_shell("Welcome to LIFE.EXE", "The first ten minutes are a loop, not a tutorial.", 1100)
	body.add_child(_tutorial_row("01", "Take a job", "Open Career and accept a role you qualify for. Barista has no requirements. Work shifts convert energy into cash and career XP."))
	body.add_child(_tutorial_row("02", "Build a skill", "Courses cost cash and energy. Skills are required for better roles. Intelligence alone will not get you a senior job."))
	body.add_child(_tutorial_row("03", "Buy a business", "The Freelance Agency is the cheapest entry into passive income. Net profit accrues every simulated day, even while away."))
	body.add_child(_tutorial_row("04", "Come back", "Offline progress is capped at 24 hours and shown as a summary. Collect pending cash manually; it cannot be paid twice."))
	var begin := _button("START LIVING", "PrimaryButton", 92)
	begin.pressed.connect(func():
		game.mark_tutorial_seen()
		_close_modal()
	)
	body.add_child(begin)


func _tutorial_row(number: String, title: String, description: String) -> Control:
	var row := _card("PanelSunken")
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	row.add_child(h)
	var num := _label(number, "Mono")
	num.add_theme_color_override("font_color", UITheme.ACCENT)
	num.custom_minimum_size = Vector2(54, 0)
	h.add_child(num)
	var v := _vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(_label(title, "H3"))
	v.add_child(_wrapped(description, 19, UITheme.MUTED))
	return row


func _show_event(view: Dictionary) -> void:
	if _modal_open and _modal_kind == "event":
		return
	_modal_kind = "event"
	var body := _modal_shell(str(view.get("title", "Life Event")), "A decision with consequences. There is no perfect option.", 900, false)
	var event_id := str(view.get("id", ""))
	var event_art := str(EVENT_ART.get(event_id, HERO_ART))
	body.add_child(_art_banner(event_art, 210, "LIFE EVENT // DECISION", "", "", "", 18.0))
	var icon_and_label := HBoxContainer.new()
	icon_and_label.add_theme_constant_override("separation", 12)
	body.add_child(icon_and_label)
	icon_and_label.add_child(_icon(str(view.get("icon", "spark")), 48))
	var body_text := _wrapped(str(view.get("body", "")), 24, UITheme.MUTED)
	icon_and_label.add_child(body_text)
	var choices: Array = view.get("choices", [])
	for choice in choices:
		var idx := int(choice.get("index", 0))
		var desc := str(choice.get("description", ""))
		var reasons: Array = choice.get("reasons", [])
		if not reasons.is_empty():
			desc += " Unavailable: " + ", ".join(reasons)
		var btn := _rich_button(str(choice.get("text", "Choose")), desc, "ChoiceButton" if bool(choice.get("available", false)) else "GhostButton", 110)
		btn.disabled = not bool(choice.get("available", false))
		btn.pressed.connect(_choose_event.bind(idx))
		body.add_child(btn)


func _choose_event(index: int) -> void:
	var result: Dictionary = game.resolve_event(index)
	if not result.get("ok", false):
		_show_toast(str(result.get("message", "Choice failed.")), "error")
		return
	_close_modal()
	_show_toast(str(result.get("message", "Choice made.")), "event")
	Sfx.play("event")


func _show_offline(payload: Dictionary) -> void:
	var summary: Dictionary = payload.get("summary", {})
	if summary.is_empty():
		return
	_modal_kind = "offline"
	var currency := str(game.state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var elapsed := float(summary.get("elapsed_game_days", 0.0))
	var body := _modal_shell("Welcome Back", "Time kept moving. Your empire did too.", 960)
	body.add_child(_art_banner("res://assets/illustrations/events/event_celebration.webp", 160, "RETURN // OFFLINE", "", "", "", 18.0))
	var large := _label("+" + Money.format(int(payload.get("pending_paise", 0)), currency, rates), "H1")
	large.add_theme_color_override("font_color", UITheme.ACCENT)
	body.add_child(large)
	body.add_child(_label("%s simulated · pending passive cash" % Money.days_label(elapsed), "Muted"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	grid.add_child(_finance_tile("BUSINESS REVENUE", "+" + Money.format(int(summary.get("business_revenue_paise", 0)), currency, rates), UITheme.ACCENT))
	grid.add_child(_finance_tile("OPERATING COSTS", "-" + Money.format(int(summary.get("business_operating_paise", 0)), currency, rates), UITheme.CORAL))
	grid.add_child(_finance_tile("WAGES", "-" + Money.format(int(summary.get("wages_paise", 0)), currency, rates), UITheme.CORAL))
	grid.add_child(_finance_tile("PROPERTY NET", Money.format(int(summary.get("property_rent_paise", 0)) - int(summary.get("property_maintenance_paise", 0)), currency, rates), UITheme.GOLD))
	grid.add_child(_finance_tile("SAVINGS INTEREST", "+" + Money.format(int(summary.get("savings_interest_paise", 0)), currency, rates), UITheme.BLUE))
	grid.add_child(_finance_tile("ENERGY RESTORED", "+" + Money.compact_energy(int(summary.get("energy_gained_milli", 0))) + " EN", UITheme.ACCENT))
	if bool(summary.get("capped", false)):
		body.add_child(_wrapped("Offline progress was capped at 24 hours. The cap is a game rule, not a penalty.", 20, UITheme.DIM))
	if bool(summary.get("clock_anomaly", false)):
		body.add_child(_wrapped("The device clock moved backwards. This interval granted no progress.", 20, UITheme.DIM))
	var delayed: Array = summary.get("delayed_notes", [])
	for note in delayed:
		body.add_child(_wrapped("• " + str(note), 20, UITheme.DIM))
	var collect := _button("COLLECT " + Money.format(int(payload.get("pending_paise", 0)), currency, rates), "PrimaryButton", 94)
	collect.disabled = int(payload.get("pending_paise", 0)) <= 0
	collect.pressed.connect(func():
		var res := game.collect_pending()
		_after_result(res, "cash")
		_close_modal()
		_show_pending_event_if_any()
	)
	body.add_child(collect)
	var later := _button("LEAVE IT PENDING", "GhostButton", 72)
	later.pressed.connect(func():
		_close_modal()
		_show_pending_event_if_any()
	)
	body.add_child(later)
	_pending_offline = {}


func _show_achievement(def: Dictionary) -> void:
	if def.is_empty():
		return
	var currency := str(game.state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var panel := PanelContainer.new()
	panel.theme_type_variation = "PanelGold"
	panel.custom_minimum_size = Vector2(600, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	panel.add_child(h)
	h.add_child(_ach_badge(str(def.get("id", "")), 58))
	var v := _vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	var title := _label("ACHIEVEMENT UNLOCKED", "Tiny")
	title.add_theme_color_override("font_color", UITheme.GOLD)
	v.add_child(title)
	v.add_child(_label(str(def.get("title", "Achievement")), "H3"))
	var reward := int(def.get("reward_paise", 0))
	if reward > 0:
		v.add_child(_label("+" + Money.format(reward, currency, rates), "MonoSmall"))
	_toast_box.add_child(panel)
	Sfx.play("success")
	_animate_toast(panel, 3.2)


func _show_toast(text: String, kind: String) -> void:
	if _toast_box == null or text.strip_edges().is_empty():
		return
	var panel := PanelContainer.new()
	panel.theme_type_variation = "Toast"
	panel.custom_minimum_size = Vector2(580, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	panel.add_child(h)
	var dot := _label("●", "Tiny")
	dot.add_theme_color_override("font_color", _toast_color(kind))
	h.add_child(dot)
	h.add_child(_wrapped(text, 20, UITheme.MUTED))
	while _toast_box.get_child_count() >= 3:
		var oldest := _toast_box.get_child(0)
		_toast_box.remove_child(oldest)
		oldest.queue_free()
	_toast_box.add_child(panel)
	_animate_toast(panel, 2.6)


func _animate_toast(panel: Control, seconds: float) -> void:
	if bool(game.state.meta().get("reduced_motion", false)) if game.state != null else false:
		get_tree().create_timer(seconds).timeout.connect(panel.queue_free)
		return
	panel.modulate = Color(1, 1, 1, 0)
	panel.position.y -= 8
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(panel, "modulate", Color.WHITE, 0.2)
	t.tween_property(panel, "position:y", panel.position.y + 8, 0.2)
	t.chain().tween_interval(seconds)
	t.chain().tween_property(panel, "modulate", Color(1, 1, 1, 0), 0.2)
	t.chain().tween_callback(panel.queue_free)


func _toast_color(kind: String) -> Color:
	match kind:
		"error":
			return UITheme.CORAL
		"warning":
			return UITheme.GOLD
		"achievement", "goal":
			return UITheme.GOLD
		"event":
			return UITheme.PURPLE
		_:
			return UITheme.ACCENT


func _open_settings() -> void:
	if not game.has_active_session():
		return
	_modal_kind = "settings"
	var body := _modal_shell("System Settings", "Local-first by design. Nothing here talks to a server.", 800)
	body.add_child(_label("DISPLAY CURRENCY", "MonoSmall"))
	var currency_row := HBoxContainer.new()
	currency_row.add_theme_constant_override("separation", 8)
	body.add_child(currency_row)
	var current_currency := str(game.state.meta().get("currency", "INR"))
	for currency in ["INR", "USD", "EUR"]:
		var btn := _button(currency, "PrimaryButton" if current_currency == currency else "GhostButton", 70)
		btn.add_theme_font_size_override("font_size", 20)
		btn.pressed.connect(func():
			game.set_setting("currency", currency)
			_open_settings()
		)
		currency_row.add_child(btn)
	body.add_child(_wrapped("Display-only conversion. The underlying economy is always INR paise.", 20, UITheme.DIM))
	body.add_child(_toggle_row("Sound effects", "sound", bool(game.state.meta().get("sound", true))))
	body.add_child(_toggle_row("Ambient music", "music", bool(game.state.meta().get("music", true))))
	body.add_child(_toggle_row("Haptics", "haptics", bool(game.state.meta().get("haptics", true))))
	body.add_child(_toggle_row("Reduced motion", "reduced_motion", bool(game.state.meta().get("reduced_motion", false))))
	var save_btn := _button("SAVE NOW", "SecondaryButton", 76)
	save_btn.pressed.connect(func():
		if game.save_now():
			_show_toast("Progress saved locally.", "success")
	)
	body.add_child(save_btn)

	body.add_child(_section_title("ACHIEVEMENTS", "One-time rewards, granted through the economy service."))
	var unlocked: Array = game.state.run().get("achievements", [])
	for def in content.achievements:
		var is_unlocked := unlocked.has(str(def.get("id", "")))
		var row := PanelContainer.new()
		row.theme_type_variation = "PanelAccent" if is_unlocked else "PanelSunken"
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		row.add_child(h)
		var badge := _ach_badge(str(def.get("id", "")), 50)
		badge.modulate = Color.WHITE if is_unlocked else Color(1, 1, 1, 0.25)
		h.add_child(badge)
		var v := _vbox(1)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(v)
		var title := _label(str(def.get("title", "Achievement")), "H3")
		title.add_theme_font_size_override("font_size", 22)
		v.add_child(title)
		v.add_child(_wrapped(str(def.get("description", "")), 18, UITheme.DIM))
		h.add_child(_label("+" + _money(int(def.get("reward_paise", 0))), "Tiny"))
		body.add_child(row)

	body.add_child(_section_title("DANGER ZONE", "Local save operations. There is no cloud recovery."))
	var new_btn := _button("START A NEW LIFE", "SecondaryButton", 76)
	new_btn.pressed.connect(func():
		_close_modal()
		_show_creation(true)
	)
	body.add_child(new_btn)
	var reset_btn := _button("RESET ALL LOCAL PROGRESS", "DangerButton", 76)
	reset_btn.pressed.connect(_confirm_reset)
	body.add_child(reset_btn)
	var about := _button("ABOUT, CREDITS & DATA", "GhostButton", 68)
	about.pressed.connect(_show_about)
	body.add_child(about)


func _toggle_row(label_text: String, key: String, value: bool) -> Control:
	var panel := PanelContainer.new()
	panel.theme_type_variation = "PanelSunken"
	var h := HBoxContainer.new()
	panel.add_child(h)
	var label := _label(label_text, "Muted")
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(label)
	var btn := _button("ON" if value else "OFF", "PrimaryButton" if value else "GhostButton", 64)
	btn.custom_minimum_size = Vector2(130, 88)
	btn.add_theme_font_size_override("font_size", 18)
	btn.pressed.connect(func():
		game.set_setting(key, not value)
		_open_settings()
	)
	h.add_child(btn)
	return panel


func _confirm_reset() -> void:
	_confirm("RESET EVERYTHING?", "This deletes the local save and every backup. It cannot be undone. No cloud copy exists.", "DELETE MY SAVE", func():
		if game.reset_all_progress():
			_show_toast("Local progress deleted.", "warning")
			_close_modal()
			_show_title()
		else:
			_show_toast("Could not delete all save files.", "error")
	, true, false)


func _confirm(title: String, body_text: String, confirm_text: String, on_confirm: Callable, danger: bool = false, allow_close: bool = true) -> void:
	var body := _modal_shell(title, "This is a real decision. Read it twice.", 360, allow_close)
	var label := _label(body_text, "Muted")
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(label)
	var confirm := _button(confirm_text, "DangerButton" if danger else "PrimaryButton", 88)
	confirm.pressed.connect(func():
		_close_modal()
		on_confirm.call()
	)
	body.add_child(confirm)


func _show_about() -> void:
	_modal_kind = "about"
	var body := _modal_shell("About LIFE.EXE", "Your life. Your empire. Your legacy.", 760)
	body.add_child(_para("LIFE.EXE is a single-player life and economic simulation built with Godot 4.7.2 and GDScript. It is designed for Android portrait screens and works entirely offline."))
	body.add_child(_para("The authoritative simulation uses deterministic seeded randomness and integer paise. There is no LLM in the game loop, no backend, no analytics, no ads, no purchases and no account. Saves stay under the app's local user data."))
	body.add_child(_section_title("ASSETS & LICENSES", "Open assets, recorded and attributed."))
	body.add_child(_para("Space Grotesk, Instrument Serif and IBM Plex Mono are used under the SIL Open Font License 1.1. Business dioramas use Kenney Isometric Tiles (CC0 1.0); signage and career key icons are by Delapouite via game-icons.net (CC BY 3.0). UI icons, app icon, background and audio are original CC0 work. Full provenance is in assets/ASSETS.md and docs/ASSET_REGISTER.csv."))
	body.add_child(_para("Attribution: Delapouite — laptop, briefcase, chart, palette, coffee cup, shop and rocket icons, game-icons.net, CC BY 3.0. Kenney — Isometric Tiles Buildings, City, Landscape and Vehicles, kenney.nl, CC0 1.0."))
	body.add_child(_section_title("DATA", "What is collected?"))
	body.add_child(_para("Nothing leaves the device. The save contains only your character name, simulated life state, and settings. No personal data, device identifiers or analytics are collected. You can delete the save at any time in Settings."))
	body.add_child(_section_title("BUILD", "Development build"))
	body.add_child(_para("Version 0.1.0 · Godot 4.7.2 · Schema v1 · One life, no cloud. If a save fails validation, the game falls back to one of two backups."))
	var close := _button("BACK", "SecondaryButton", 78)
	close.pressed.connect(_open_settings)
	body.add_child(close)


func _para(text: String) -> RichTextLabel:
	return _wrapped(text, 21, UITheme.MUTED)


func _show_pending_event_if_any() -> void:
	if game == null or not game.has_active_session():
		return
	var view: Dictionary = game.pending_event_view()
	if not view.is_empty():
		_show_event(view)


func _flush_pending_modals() -> void:
	if not _pending_offline.is_empty():
		var payload := _pending_offline
		_pending_offline = {}
		_show_offline(payload)
		return
	if not _pending_event_view.is_empty():
		var view := _pending_event_view
		_pending_event_view = {}
		_show_event(view)


func _after_result(result: Dictionary, sound: String = "success") -> void:
	if result.get("ok", false):
		Sfx.play(sound)
		Sfx.haptic(16)
	else:
		Sfx.play("error")
		_show_toast(str(result.get("message", "Action unavailable.")), "error")
	if _shell_root != null and _shell_root.visible:
		_refresh_header()
		_refresh_nav()
		if not _modal_open:
			_refresh_tab()
			# A new event may have opened synchronously; let its modal win.
	_refresh_header()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		pass


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _modal_open and _modal_kind != "event":
		_close_modal()
		get_viewport().set_input_as_handled()
