extends Control

## LIFE.EXE — Redesigned Game UI & Visual Experience Shell
## Reads GameState through Game; all mutations go through Game intents.
## Zero gameplay rules or economy calculations live here.

const SPACE_FONT := preload("res://assets/fonts/SpaceGrotesk-Variable.ttf")
const PLEX_FONT := preload("res://assets/fonts/IBM-Plex-Mono-Regular.ttf")
const SERIF_FONT := preload("res://assets/fonts/InstrumentSerif-Regular.ttf")
const GAME_ICON := preload("res://assets/icon.svg")
const BACKGROUND := preload("res://assets/ui/background.svg")
const PAPER := preload("res://assets/textures/paper_grain.webp")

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
	"settings": "res://assets/icons/settings.svg",
	"help": "res://assets/icons/help.svg",
}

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
	"freelance_gig": "res://assets/business_plots/business_agency_l1.webp",
	"extra_hours": "res://assets/illustrations/careers/career_technology.webp",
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
	"chai_stall_tip": "res://assets/illustrations/events/event_opportunity.webp",
	"wifi_outage": "res://assets/illustrations/events/event_setback.webp",
	"wedding_invite": "res://assets/illustrations/events/event_celebration.webp",
	"gym_bro_bet": "res://assets/illustrations/events/event_health.webp",
	"office_fridge_thief": "res://assets/illustrations/events/event_employee.webp",
	"side_hustle_viral_reel": "res://assets/business_plots/business_agency_l1.webp",
	"angel_elevator_pitch": "res://assets/illustrations/events/event_opportunity.webp",
	"tax_season_panic": "res://assets/illustrations/events/event_setback.webp",
	"intern_breaks_prod": "res://assets/illustrations/careers/career_technology.webp",
	"neighbor_startup_rival": "res://assets/illustrations/events/event_competition.webp",
	"midnight_street_food": "res://assets/illustrations/events/event_family.webp",
	"mentor_award_nomination": "res://assets/illustrations/events/event_celebration.webp",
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
const BUSINESS_ENTER_VERBS := {
	"freelance_agency": "Enter Studio  →",
	"retail_store": "Enter Store  →",
	"software_startup": "Enter HQ  →",
}

const ROUNDED_ART_SHADER := """
shader_type canvas_item;
uniform float radius_top = 26.0;
uniform float radius_bottom = 26.0;
uniform vec2 rect_size = vec2(600.0, 240.0);
void fragment() {
	vec2 p = UV * rect_size;
	float r = (p.y < rect_size.y * 0.5) ? radius_top : radius_bottom;
	if (r > 0.5) {
		vec2 half_size = rect_size * 0.5;
		vec2 q = abs(p - half_size) - (half_size - vec2(r));
		float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
		float aa = smoothstep(0.0, 1.2, d);
		COLOR.a *= (1.0 - aa);
	}
}
"""

var game: GameService
var content: ContentDB
var _rounded_shader: Shader

var _title_layer: Control
var _shell_root: Control
var _shell_box: VBoxContainer
var _shell_safe: MarginContainer
var _header_panel: PanelContainer
var _overlay_layer: Control
var _toast_layer: Control
var _toast_box: VBoxContainer
var _fx_layer: Control

var _header_cash: Label
var _header_age: Label
var _header_energy: ProgressBar
var _header_energy_label: Label
var _header_energy_box: VBoxContainer
var _next_day_btn: Button
var _dock_quick_btn: Button
var _dock_day_btn: Button
var _crest_vault_label: Label
var _crest_passive_label: Label
var _crest_collect: Button
var _modal_prev_focus: Control
var _scroll: ScrollContainer
var _content: VBoxContainer
var _nav_buttons: Dictionary = {}
var _nav_labels: Dictionary = {}
var _nav_icons: Dictionary = {}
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
var _career_subtab := "jobs"
var _empire_subtab := "businesses"
var _dock_day_sub: Label
var _snap_cash_paise := -1
var _snap_energy_milli := -1
var _snap_day := -1
var _snap_xp := -1
var _snap_attrs: Dictionary = {}
var _snap_skills: Dictionary = {}
var _event_opened_msec := 0
var _last_unlock_stage := -1
var _unseen_unlock_banner: Dictionary = {}
var _unseen_tabs: Array[String] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_rounded_shader = Shader.new()
	_rounded_shader.code = ROUNDED_ART_SHADER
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
	_build_fx_layer()
	_build_overlay_layer()
	_connect_game()
	_show_title()
	Sfx.music_enabled(true)
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--demo"):
		call_deferred("_debug_demo")


func _debug_demo() -> void:
	## Development-only showcase state for visual QA and screenshot captures.
	content.balance["events"]["chance_bps"] = 0
	game.new_life("Alex", "middle_class")
	var s: GameState = game.state
	var attrs := {"intelligence": 74, "charisma": 61, "discipline": 63, "creativity": 55, "health": 88, "happiness": 79, "reputation": 52}
	for key in attrs:
		s.run()["attributes"][key] = attrs[key]
	var skills := {"programming": 58, "communication": 46, "management": 31, "marketing": 24, "finance": 25, "negotiation": 34, "creativity": 28, "leadership": 26}
	for key in skills:
		s.run()["skills"][key] = skills[key]
	s.run()["cash_paise"] = 220000000
	s.run()["career"]["career_xp"] = 150
	game.take_job("tech_senior")
	for biz_id in ["freelance_agency", "retail_store", "software_startup"]:
		game.buy_business(biz_id)
		game.upgrade_business(biz_id)
		var b: Dictionary = content.business_by_id.get(biz_id, {})
		for emp_id in b.get("employee_ids", []).slice(0, 2):
			game.hire_employee(biz_id, str(emp_id))
	game.buy_property("city_apartment")
	game.relationship_action("meet")
	for i in 4:
		s.run()["energy_milli"] = 100000
		game.relationship_action("spend_time")
	s.run()["relationship"]["name"] = "Maya"
	s.run()["relationship"]["affection"] = 64
	s.run()["relationship"]["trust"] = 58
	s.run()["relationship"]["compatibility"] = 74
	s.run()["relationship"]["stage"] = 2
	game.mark_tutorial_seen()
	game.complete_onboarding()
	s.clock()["last_tick_unix"] = game.now_unix() - 3600
	game.tick(game.now_unix())
	s = game.state
	s.run()["cash_paise"] = maxi(int(s.run().get("cash_paise", 0)), 19000000)

	var tier_override := -1
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--tier="):
			tier_override = clampi(int(str(arg).substr(7)), 1, 5)
	if tier_override > 0:
		for biz_id in ["freelance_agency", "retail_store", "software_startup"]:
			var b: Dictionary = content.business_by_id.get(biz_id, {})
			var bst: Dictionary = s.run().get("businesses", {}).get(biz_id, {})
			bst["upgrade_level"] = tier_override
			bst["owned"] = true
			var staff: Array = []
			for emp_id in b.get("employee_ids", []).slice(0, mini(3, tier_override)):
				staff.append(str(emp_id))
			bst["employees"] = staff

	if OS.get_cmdline_user_args().has("--title"):
		_show_title()
		if OS.get_cmdline_user_args().has("--clean"):
			_clear(_toast_box)
		return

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
	var hq_biz := "freelance_agency"
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--modal="):
			modal = str(arg).substr(8)
		if str(arg).begins_with("--biz="):
			hq_biz = str(arg).substr(6)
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
			_show_business_hq(hq_biz)
		"help":
			_show_help_modal()
		"gameover":
			game.retire_now()


func _debug_sizes() -> void:
	if _creation_page != null and is_instance_valid(_creation_page):
		print("CREATION safe=", _creation_safe.size, " page=", _creation_page.size)
	if _shell_safe != null:
		print("CAP vp=", get_viewport_rect().size, " safe=", _shell_safe.size, " content=", _content.size)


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
	game.life_ended.connect(_show_life_over_modal)


func _on_state_changed() -> void:
	if not game.has_active_session() or _shell_root == null or not _shell_root.visible:
		return
	_refresh_header()
	_refresh_nav()
	if not _modal_open:
		_refresh_tab()
	Sfx.music_enabled(bool(game.state.meta().get("music", true)))


func _on_tick_changed() -> void:
	_refresh_header()
	if _active_tab == "business" and _crest_vault_label != null and is_instance_valid(_crest_vault_label):
		var state: GameState = game.state
		var currency := str(state.meta().get("currency", "INR"))
		var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
		var pending := game.economy.pending(state)
		_crest_vault_label.text = Money.format(pending, currency, rates)
		_crest_passive_label.text = Money.format(game.economy.passive_per_day(state), currency, rates) + "/day"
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
	_show_toast("%s chapter complete: %s" % [str(goal.get("period", "Daily")), str(goal.get("title", "Complete"))], "goal")


func _on_game_toast(text: String, kind: String) -> void:
	if kind == "error":
		Sfx.play("error")
		if text.to_lower().find("energy") != -1:
			return # Handled with Energy-bar shake & clear "+ DAY" toast in _after_result
	_show_toast(text, kind)


func _on_save_status(ok: bool, text: String) -> void:
	if not ok:
		_show_toast(text, "error")


# ---------------------------------------------------------------------------
# Atmospheric World Background & Global Layers
# ---------------------------------------------------------------------------

func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = BACKGROUND
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var paper := TextureRect.new()
	paper.texture = PAPER
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	paper.modulate = Color(1.0, 0.96, 0.90, 0.045)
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
	margin.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 126)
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


func _build_fx_layer() -> void:
	_fx_layer = Control.new()
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx_layer)


# ---------------------------------------------------------------------------
# Title Screen — Atmospheric Cover, Zero Developer Clutter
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

	# Full-bleed painted twilight city panorama
	var hero := TextureRect.new()
	hero.texture = _art(HERO_ART)
	hero.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_layer.add_child(hero)

	# Cinematic atmospheric veil: keeps artwork rich while white title text pops cleanly
	var veil := TextureRect.new()
	veil.texture = _gradient_texture(
		[Color(0.10, 0.08, 0.16, 0.62), Color(0.10, 0.08, 0.16, 0.16), Color(0.10, 0.08, 0.16, 0.55), Color(0.10, 0.08, 0.16, 0.88)],
		[0.0, 0.34, 0.66, 1.0]
	)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	veil.stretch_mode = TextureRect.STRETCH_SCALE
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_layer.add_child(veil)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 40)
	safe.add_theme_constant_override("margin_right", 40)
	safe.add_theme_constant_override("margin_top", 76)
	safe.add_theme_constant_override("margin_bottom", 46)
	_title_layer.add_child(safe)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	safe.add_child(outer)

	# Bold game masthead floating in the sky
	var eyebrow := _label("A LIFE SIMULATOR", "Overline")
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 19)
	eyebrow.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	outer.add_child(eyebrow)

	var title := _label("LIFE.EXE", "H1")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 112)
	title.add_theme_color_override("font_color", UITheme.ON_COLOR)
	outer.add_child(title)

	var tagline := _label("Build a life worth coming back to.", "Quote")
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 32)
	tagline.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
	outer.add_child(tagline)

	var leg_info := game.get_legacy_info()
	if int(leg_info.get("legacy_points", 0)) > 0:
		var lp_center := CenterContainer.new()
		outer.add_child(lp_center)
		var lp_pill := PanelContainer.new()
		lp_pill.add_theme_stylebox_override("panel", UITheme.toy_pill(UITheme.GOLD, UITheme.GOLD_LIP, 18, 16, 6, 4))
		var lp_lbl := _label("★ %d LP  ·  +%d%% All Earnings" % [int(leg_info["legacy_points"]), int(leg_info["legacy_bonus_pct"])], "Overline")
		lp_lbl.add_theme_font_size_override("font_size", 16)
		lp_lbl.add_theme_color_override("font_color", UITheme.ACCENT_DARK)
		lp_pill.add_child(lp_lbl)
		lp_center.add_child(lp_pill)

	var spacer_sky := Control.new()
	spacer_sky.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(spacer_sky)

	# Evocative invitation directly above floating tactile toy buttons
	var blurb := _wrapped("Start at eighteen with almost nothing. Shape a career, build a block of your own, and come home to a world that keeps turning.", 23, UITheme.ON_COLOR, true)
	outer.add_child(blurb)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 14)
	outer.add_child(gap)

	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	outer.add_child(actions)

	var has_save: bool = game.has_save()
	if has_save:
		var preview: Dictionary = game.get_save_preview()
		var continue_btn := _button("Continue Your Life", "WorkButton", 96)
		continue_btn.pressed.connect(_on_continue_pressed)
		actions.add_child(continue_btn)
		if not preview.is_empty():
			var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
			var p_cash := Money.format(int(preview.get("cash_paise", 0)), str(preview.get("currency", "INR")), rates)
			var p_lbl := _label("Auto-saved  ·  %s  ·  Age %s  ·  Day %d  ·  %s" % [
				str(preview.get("name", "Alex")),
				str(preview.get("age", "18y 0m")),
				int(preview.get("day", 1)),
				p_cash,
			], "Tiny")
			p_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			p_lbl.add_theme_font_size_override("font_size", 18)
			p_lbl.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
			actions.add_child(p_lbl)
	var new_btn := _button("Begin a New Life", "PrimaryButton", 92)
	new_btn.pressed.connect(func(): _show_creation(true))
	actions.add_child(new_btn)

	var about_btn := _button("About & Credits", "SecondaryButton", 74)
	about_btn.pressed.connect(_show_about)
	actions.add_child(about_btn)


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
# Game Shell — Sleek Floating HUD + Floating Dock Navigation
# ---------------------------------------------------------------------------

func _show_game_shell() -> void:
	_snap_cash_paise = -1
	if _cash_tween != null and _cash_tween.is_valid():
		_cash_tween.kill()
	if _toast_box != null:
		_clear(_toast_box)
	_display_cash_value = float(game.economy.cash(game.state)) if (game != null and game.has_active_session()) else 0.0
	_last_unlock_stage = game.get_unlock_stage() if (game != null and game.has_active_session()) else 4
	_unseen_unlock_banner = {}
	_unseen_tabs.clear()
	if _title_layer != null:
		_title_layer.visible = false
	if _creation_layer != null:
		_creation_layer.queue_free()
		_creation_layer = null
	if _shell_root == null:
		_build_shell()
	_apply_safe_area()
	if not get_viewport().size_changed.is_connected(_apply_safe_area):
		get_viewport().size_changed.connect(_apply_safe_area)
	_shell_root.visible = true
	if game != null and game.has_active_session() and _header_cash != null:
		var init_cash := game.economy.cash(game.state)
		var init_cur := str(game.state.meta().get("currency", "INR"))
		var init_rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
		_display_cash_value = float(init_cash)
		_header_cash.text = Money.format(init_cash, init_cur, init_rates)
	_refresh_header()
	_refresh_nav()
	_refresh_tab()
	Sfx.music_enabled(bool(game.state.meta().get("music", true)))
	if not bool(game.state.world().get("tutorial_seen", false)):
		_show_tutorial()


func _apply_safe_area() -> void:
	if _shell_safe == null:
		return
	var left := 18
	var right := 18
	var top := 20
	var bottom := 22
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
	safe.add_theme_constant_override("margin_left", 18)
	safe.add_theme_constant_override("margin_right", 18)
	safe.add_theme_constant_override("margin_top", 20)
	safe.add_theme_constant_override("margin_bottom", 22)
	_shell_safe = safe
	_shell_root.add_child(safe)

	_shell_box = VBoxContainer.new()
	_shell_box.add_theme_constant_override("separation", 14)
	safe.add_child(_shell_box)

	_header_panel = _build_header()
	_shell_box.add_child(_header_panel)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.scroll_deadzone = 12
	_scroll.follow_focus = true
	_shell_box.add_child(_scroll)

	var content_margin := MarginContainer.new()
	content_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_margin.add_theme_constant_override("margin_right", 2)
	content_margin.add_theme_constant_override("margin_bottom", 18)
	_scroll.add_child(content_margin)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_theme_constant_override("separation", 18)
	_content.child_entered_tree.connect(_make_scrollable)
	content_margin.add_child(_content)

	_shell_box.add_child(_build_nav())


func _refresh_action_dock() -> void:
	if _dock_day_btn == null or not game.has_active_session():
		return
	var run := game.state.run()
	var cur_en := int(run.get("energy_milli", 0))
	var max_en := game.max_energy_milli()
	var low_en := max_en > 0 and float(cur_en) / float(max_en) <= 0.25
	var day_num := game.get_life_days() + 1
	var stage := game.get_unlock_stage()
	if stage == 0:
		_dock_day_btn.disabled = true
		_dock_day_btn.modulate = Color(1, 1, 1, 0.55)
		if _dock_day_sub != null and is_instance_valid(_dock_day_sub):
			_dock_day_sub.text = "Tap Work!"
		_dock_day_btn.theme_type_variation = "GoldButton"
		return
	_dock_day_btn.disabled = false
	_dock_day_btn.modulate = Color.WHITE
	if _dock_day_sub != null and is_instance_valid(_dock_day_sub):
		if stage == 1:
			_dock_day_sub.text = "Tap Me!"
		elif low_en:
			_dock_day_sub.text = "SLEEP +EN"
		else:
			_dock_day_sub.text = "Day %d" % (day_num + 1)
	_dock_day_btn.theme_type_variation = "PrimaryButton" if (low_en or stage == 1) else "GoldButton"


func _build_header() -> PanelContainer:
	## Floating Top Toy HUD: transparent container holding chunky 3D Cash Coin Pill,
	## Energy Pill, and round tactile ? & gear buttons.
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)

	# 1. Floating Cash Coin Pill (#FFFDF8, 2px #22C55E border, 5px #16A34A bottom lip)
	var cash_pill := PanelContainer.new()
	var cash_sb := UITheme.toy_pill(UITheme.PANEL, UITheme.ACCENT_PRESS, 24, 12, 8, 5)
	cash_pill.add_theme_stylebox_override("panel", cash_sb)
	cash_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cash_pill.size_flags_stretch_ratio = 1.15
	cash_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(cash_pill)

	var cash_row := HBoxContainer.new()
	cash_row.add_theme_constant_override("separation", 10)
	cash_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	cash_pill.add_child(cash_row)

	var coin_circle := PanelContainer.new()
	coin_circle.custom_minimum_size = Vector2(38, 38)
	coin_circle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var coin_sb := UITheme._surface(UITheme.ACCENT, UITheme.ACCENT_LIP, 19, 0, 0, 2)
	coin_circle.add_theme_stylebox_override("panel", coin_sb)
	var coin_lbl := _label("₹", "H3")
	coin_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	coin_lbl.add_theme_font_size_override("font_size", 22)
	coin_lbl.add_theme_color_override("font_color", UITheme.ON_COLOR)
	coin_circle.add_child(coin_lbl)
	cash_row.add_child(coin_circle)

	_header_cash = _label("₹0", "Cash")
	_header_cash.add_theme_font_size_override("font_size", 30)
	_header_cash.add_theme_color_override("font_color", UITheme.ACCENT_LIP)
	_header_cash.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_cash.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cash_row.add_child(_header_cash)

	# 2. Floating Energy Pill (#FFFDF8, 2px #F59E0B border, 5px #D97706 bottom lip)
	var energy_pill := PanelContainer.new()
	var en_sb := UITheme.toy_pill(UITheme.PANEL, UITheme.GOLD_PRESS, 24, 12, 9, 5)
	energy_pill.add_theme_stylebox_override("panel", en_sb)
	energy_pill.custom_minimum_size = Vector2(204, 0)
	energy_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(energy_pill)

	var en_row := HBoxContainer.new()
	en_row.add_theme_constant_override("separation", 8)
	energy_pill.add_child(en_row)

	var en_circle := PanelContainer.new()
	en_circle.custom_minimum_size = Vector2(34, 34)
	en_circle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	en_circle.add_theme_stylebox_override("panel", UITheme._surface(UITheme.GOLD, UITheme.GOLD_LIP, 17, 0, 0, 2))
	var en_c := CenterContainer.new()
	en_circle.add_child(en_c)
	var coffee_ic := _icon("coffee", 18)
	coffee_ic.modulate = UITheme.ON_COLOR
	en_c.add_child(coffee_ic)
	en_row.add_child(en_circle)

	var energy_pad := MarginContainer.new()
	energy_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	energy_pad.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	energy_pad.add_theme_constant_override("margin_top", 2)
	energy_pad.add_theme_constant_override("margin_bottom", 3)
	en_row.add_child(energy_pad)

	var energy_box := _vbox(5)
	energy_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	energy_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_header_energy_box = energy_box
	energy_pad.add_child(energy_box)
	_header_energy_label = _label("100/100", "MonoSmall")
	_header_energy_label.add_theme_font_size_override("font_size", 17)
	_header_energy_label.add_theme_color_override("font_color", UITheme.GOLD_LIP)
	energy_box.add_child(_header_energy_label)
	_header_energy = _bar(0, 100, "EnergyBar", 12)
	_header_energy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	energy_box.add_child(_header_energy)

	# 3. Round ? & gear Toy Buttons (54x54, #FFFDF8, 5px #D6C7B0 lip)
	var btn_group := HBoxContainer.new()
	btn_group.add_theme_constant_override("separation", 8)
	btn_group.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(btn_group)

	var help_btn := _hud_icon_button("help", 54, 24, UITheme.GOLD_LIP)
	help_btn.pressed.connect(_show_help_modal)
	btn_group.add_child(help_btn)

	var settings_btn := _hud_icon_button("settings", 54, 24, UITheme.TEXT)
	settings_btn.pressed.connect(_open_settings)
	btn_group.add_child(settings_btn)
	return panel


func _hud_icon_button(icon_name: String, box_size: int, icon_size: int, tint: Color) -> Button:
	var btn := Button.new()
	btn.theme_type_variation = "SecondaryButton"
	btn.custom_minimum_size = Vector2(box_size, box_size)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_ALL
	var r := box_size / 2
	var normal_sb := UITheme.toy_pill(UITheme.PANEL, UITheme.BORDER_LIP, r, 0, 0, 5)
	var hover_sb := UITheme.toy_pill(UITheme.PANEL_WARM, UITheme.GOLD, r, 0, 0, 5)
	var press_sb := UITheme.toy_pill(UITheme.PANEL_2, UITheme.BORDER_LIP, r, 0, 0, 2)
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", press_sb)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(center)
	var ic := _icon(icon_name, icon_size)
	ic.modulate = tint
	center.add_child(ic)
	_wire_click(btn)
	return btn


func _build_nav() -> Control:
	var panel := PanelContainer.new()
	panel.theme_type_variation = "NavBar"
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	panel.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	margin.add_child(row)

	var left_tabs := [
		["life", "Life", "heart"],
		["career", "Career", "briefcase"],
	]
	var right_tabs := [
		["business", "Empire", "chart"],
		["relationships", "People", "users"],
	]
	_nav_buttons.clear()
	_nav_labels.clear()
	_nav_icons.clear()

	for tab in left_tabs:
		row.add_child(_build_nav_tab_btn(str(tab[0]), str(tab[1]), str(tab[2])))

	# ICONIC BITLIFE-STYLE CENTRAL + DAY FOCAL BUTTON (Always 1 thumb-tap away!)
	var day_btn := Button.new()
	day_btn.theme_type_variation = "GoldButton"
	day_btn.custom_minimum_size = Vector2(132, 96)
	day_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	day_btn.focus_mode = Control.FOCUS_ALL
	var dv := VBoxContainer.new()
	dv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dv.alignment = BoxContainer.ALIGNMENT_CENTER
	dv.add_theme_constant_override("separation", 1)
	dv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	day_btn.add_child(dv)
	var dmain := _label("+ DAY", "H3")
	dmain.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dmain.add_theme_font_size_override("font_size", 24)
	dmain.add_theme_color_override("font_color", UITheme.ACCENT_DARK)
	dv.add_child(dmain)
	_dock_day_sub = _label("Day 2", "MonoSmall")
	_dock_day_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dock_day_sub.add_theme_font_size_override("font_size", 15)
	_dock_day_sub.add_theme_color_override("font_color", Color("#3B2B10"))
	dv.add_child(_dock_day_sub)
	_set_mouse_ignore_recursive(dv)
	day_btn.pressed.connect(func(): _after_result(game.next_day(), "success"))
	_wire_click(day_btn)
	_dock_day_btn = day_btn
	_next_day_btn = day_btn
	row.add_child(day_btn)

	for tab in right_tabs:
		row.add_child(_build_nav_tab_btn(str(tab[0]), str(tab[1]), str(tab[2])))
	return panel


func _build_nav_tab_btn(tab_id: String, title: String, icon_name: String) -> Button:
	var btn := Button.new()
	btn.theme_type_variation = "NavButton"
	btn.custom_minimum_size = Vector2(0, 88)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_ALL
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(v)
	var icon := _icon(icon_name, 26)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(icon)
	var lbl := _label(title, "Tiny")
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 17)
	v.add_child(lbl)
	_set_mouse_ignore_recursive(v)
	btn.pressed.connect(_switch_tab.bind(tab_id))
	_wire_click(btn)
	_nav_buttons[tab_id] = btn
	_nav_labels[tab_id] = lbl
	_nav_icons[tab_id] = icon
	return btn


func _refresh_header() -> void:
	if _header_cash == null:
		return
	var state: GameState = game.state
	var run := state.run()
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var cash_paise := int(run.get("cash_paise", 0))
	var target := float(cash_paise)
	if _snap_cash_paise < 0 or is_equal_approx(_display_cash_value, 0.0):
		if _cash_tween != null and _cash_tween.is_valid():
			_cash_tween.kill()
		_display_cash_value = target
		_header_cash.text = Money.format(cash_paise, currency, rates)
	else:
		_update_cash_display(target, currency, rates)
	if _header_age != null and is_instance_valid(_header_age):
		_header_age.text = "Age %s  ·  Day %d" % [game.get_age_string(), game.get_life_days() + 1]
	var max_energy: int = game.max_energy_milli()
	var energy := int(run.get("energy_milli", 0))
	_header_energy.max_value = max_energy
	_header_energy.value = energy
	_header_energy_label.text = "%s/%s" % [Money.compact_energy(energy), Money.compact_energy(max_energy)]
	var low_energy := max_energy > 0 and float(energy) / float(max_energy) <= 0.22
	_header_energy_label.add_theme_color_override("font_color", UITheme.CORAL if low_energy else UITheme.GOLD_LIP)
	_refresh_action_dock()
	if _snap_cash_paise < 0:
		_capture_hud_snapshot()


func _update_cash_display(target: float, currency: String, rates: Dictionary) -> void:
	if _cash_tween != null and _cash_tween.is_valid():
		_cash_tween.kill()
	var reduced := bool(game.state.meta().get("reduced_motion", false))
	if reduced or absf(target - _display_cash_value) < 1.0:
		_display_cash_value = target
		_header_cash.text = Money.format(int(target), currency, rates)
		return
	var start := _display_cash_value
	_cash_tween = create_tween()
	_cash_tween.tween_method(func(value: float):
		_display_cash_value = value
		_header_cash.text = Money.format(int(value), currency, rates)
	, start, target, 0.32)


func _refresh_nav() -> void:
	var has_biz_ready := false
	var has_promo_ready := false
	var ob_step := 3
	if game != null and game.has_active_session():
		ob_step = int(game.state.world().get("onboarding_step", 3))
		var cash := game.economy.cash(game.state)
		for biz in content.businesses:
			var bid := str(biz.get("id", ""))
			var bst: Dictionary = game.state.run().get("businesses", {}).get(bid, {})
			if not bool(bst.get("owned", false)) and cash >= int(biz.get("cost_paise", 0)):
				has_biz_ready = true
				break
		if not has_biz_ready and game.economy.pending(game.state) >= 50000:
			has_biz_ready = true
		var cur_job: Dictionary = game.simulation.current_job()
		var cur_sal := int(cur_job.get("salary_paise_per_day", 0))
		for role in content.careers:
			if int(role.get("salary_paise_per_day", 0)) > cur_sal and bool(game.simulation.requirements_for_job(str(role.get("id", ""))).get("ok", false)):
				has_promo_ready = true
				break

	var base_names := {"life": "Life", "career": "Career", "business": "Empire", "relationships": "People"}
	var tab_colors := {
		"life": [UITheme.CORAL_TINT, UITheme.CORAL, UITheme.CORAL_LIP],
		"career": [UITheme.BLUE_TINT, UITheme.BLUE, UITheme.BLUE_LIP],
		"business": [UITheme.ACCENT_TINT, UITheme.ACCENT, UITheme.ACCENT_LIP],
		"relationships": [UITheme.PURPLE_TINT, UITheme.PURPLE, UITheme.PURPLE_LIP],
	}
	var idle_sb := UITheme._surface(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 20, 0, 0, 0)
	var stage := game.get_unlock_stage() if (game != null and game.has_active_session()) else 4
	var min_stages := {"life": 0, "career": 2, "business": 3, "relationships": 4}
	for tab_id in _nav_buttons:
		var active: bool = tab_id == _active_tab
		var btn: Button = _nav_buttons[tab_id]
		var req_stage := int(min_stages.get(str(tab_id), 0))
		btn.visible = stage >= req_stage or active
		var highlight: bool = (str(tab_id) == "business" and ob_step == 2)
		var is_unseen: bool = _unseen_tabs.has(str(tab_id)) and not active
		var palette: Array = tab_colors.get(str(tab_id), [UITheme.GOLD_TINT, UITheme.GOLD, UITheme.GOLD_LIP])
		if is_unseen:
			var unseen_sb := UITheme.toy_pill(UITheme.GOLD_TINT, UITheme.GOLD, 20, 0, 0, 4)
			for st in ["normal", "hover", "pressed"]:
				btn.add_theme_stylebox_override(st, unseen_sb)
			_pulse_control(btn, 1.06)
		elif active or highlight:
			var act_sb := UITheme.toy_pill(palette[0], palette[1], 20, 0, 0, 4)
			for st in ["normal", "hover", "pressed"]:
				btn.add_theme_stylebox_override(st, act_sb)
		else:
			btn.add_theme_stylebox_override("normal", idle_sb)
			btn.add_theme_stylebox_override("pressed", idle_sb)
			btn.add_theme_stylebox_override("hover", UITheme._surface(UITheme.PANEL_2, Color(0, 0, 0, 0), 20, 0, 0, 0))
		if _nav_labels.has(tab_id):
			var lbl: Label = _nav_labels[tab_id]
			var show_dot: bool = (str(tab_id) == "business" and has_biz_ready) or (str(tab_id) == "career" and has_promo_ready)
			if is_unseen:
				lbl.text = str(base_names.get(tab_id, tab_id)) + " · NEW"
				lbl.add_theme_font_size_override("font_size", 14)
				lbl.add_theme_color_override("font_color", UITheme.GOLD_LIP)
			else:
				lbl.text = str(base_names.get(tab_id, tab_id)) + (" •" if show_dot and not active else "")
				lbl.add_theme_font_size_override("font_size", 17)
				lbl.add_theme_color_override("font_color", palette[2] if (active or highlight) else (UITheme.GOLD_LIP if show_dot else UITheme.MUTED))
		if _nav_icons.has(tab_id):
			var ic: TextureRect = _nav_icons[tab_id]
			ic.modulate = UITheme.GOLD if is_unseen else (palette[1] if (active or highlight) else UITheme.DIM)


func _switch_tab(tab_id: String) -> void:
	if tab_id == "wealth":
		_empire_subtab = "wealth"
		tab_id = "business"
	if _unseen_tabs.has(tab_id):
		_unseen_tabs.erase(tab_id)
	if not _unseen_unlock_banner.is_empty() and str(_unseen_unlock_banner.get("tab", "")) == tab_id:
		_unseen_unlock_banner = {}
	if tab_id == "business" and game != null and game.has_active_session():
		if int(game.state.world().get("onboarding_step", 3)) == 2:
			game.complete_onboarding()
	if tab_id == _active_tab and tab_id != "business":
		return
	_active_tab = tab_id
	_refresh_nav()
	_refresh_tab()
	if not bool(game.state.meta().get("reduced_motion", false)):
		_content.modulate = Color(1, 1, 1, 0.0)
		var t := create_tween()
		t.tween_property(_content, "modulate", Color.WHITE, 0.18)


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
	_make_scrollable(_content)
	if _scroll != null:
		_scroll.set_deferred("scroll_vertical", scroll_pos)


# ---------------------------------------------------------------------------
# LIFE TAB — Your Living World, Today's Chapter & Daily Rhythm
# ---------------------------------------------------------------------------

func _home_scene_art(run: Dictionary) -> String:
	## Warm sunlit home backdrop — never uses gloomy dark night stock photos!
	var props: Dictionary = run.get("properties", {})
	var best_prop := ""
	for prop in content.properties:
		var pid := str(prop.get("id", ""))
		if bool(props.get(pid, {}).get("owned", false)):
			best_prop = pid
	if not best_prop.is_empty() and best_prop != "city_apartment" and PROPERTY_ART.has(best_prop):
		return str(PROPERTY_ART[best_prop])
	return "res://assets/business_plots/business_agency_l1.webp"


func _build_life_tab() -> void:
	var state: GameState = game.state
	var run := state.run()
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var job: Dictionary = game.simulation.current_job()
	var job_title := str(job.get("title", "Between Jobs"))
	var attrs: Dictionary = run.get("attributes", {})
	var rank: Dictionary = game.get_life_rank()
	var stage := game.get_unlock_stage()

	# 1. PLAYABLE CHARACTER STAGE (hide redundant Net Worth pill at Stage 0-1)
	_content.add_child(_build_character_stage(run, state, job_title, rank, currency, rates, stage >= 2))

	# 1b. DANGER WARNING BANNER (Real stakes — Health Collapse / Debt / Burnout!)
	var danger: Dictionary = game.get_danger_warning()
	if not danger.is_empty():
		var warn_card := _accent_card(UITheme.CORAL, Color("#FFF1F2"))
		var wrow := HBoxContainer.new()
		wrow.add_theme_constant_override("separation", 10)
		warn_card.add_child(wrow)
		var w_lbl := _wrapped("⚠  " + str(danger.get("text", "")), 19, UITheme.CORAL_LIP)
		w_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wrow.add_child(w_lbl)
		_content.add_child(warn_card)

	# 2. ALWAYS-VISIBLE CHAPTER / NEXT GOAL MILESTONE STRIP (Stage 0+)
	var milestone: Dictionary = game.get_next_milestone()
	if not milestone.is_empty():
		var is_legend_done := str(milestone.get("id", "")) == "legend_50l" and int(milestone.get("pct", 0)) >= 100
		var is_ready := bool(milestone.get("ready", false)) or is_legend_done
		var m_card := _accent_card(UITheme.GOLD if is_ready else UITheme.ACCENT, UITheme.PANEL_WARM if is_ready else Color("#F0FDF4"))
		var mv := _vbox(8)
		m_card.add_child(mv)
		var mrow := HBoxContainer.new()
		mrow.add_theme_constant_override("separation", 10)
		mv.add_child(mrow)
		var mleft := _vbox(2)
		mleft.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mrow.add_child(mleft)
		var custom_over := str(milestone.get("overline", ""))
		var over_text := "★ LIVING LEGEND ACHIEVED!" if is_legend_done else (custom_over if not custom_over.is_empty() else ("NEXT GOAL" + ("  ·  READY!" if is_ready else "")))
		var m_over := _label(over_text, "Overline")
		m_over.add_theme_color_override("font_color", UITheme.GOLD_LIP if is_ready else UITheme.ACCENT_LIP)
		mleft.add_child(m_over)
		mleft.add_child(_wrapped(str(milestone.get("label", "")), 20, UITheme.TEXT))
		if is_legend_done:
			var ret_btn := _button("Retire & Score →", "WorkButton", 54)
			ret_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
			ret_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			ret_btn.custom_minimum_size = Vector2(210, 54)
			ret_btn.add_theme_font_size_override("font_size", 19)
			ret_btn.pressed.connect(func(): game.retire_now())
			mrow.add_child(ret_btn)
		else:
			var cta_tab := str(milestone.get("cta_tab", "life"))
			var cta_lbl := str(milestone.get("cta_label", ""))
			if cta_tab != "life" and not cta_lbl.is_empty():
				var go_btn := _link_button(cta_lbl)
				go_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				go_btn.pressed.connect(func(): _switch_tab(cta_tab))
				mrow.add_child(go_btn)
		mv.add_child(_colored_bar(int(milestone.get("pct", 0)), 100, UITheme.GOLD if is_ready else UITheme.ACCENT, 12))
		_content.add_child(m_card)

	# 3. WARM STORYBOOK "TODAY'S STORY" CARD
	_content.add_child(_build_live_chronicle_card(run, state, stage >= 2))

	# 3b. CELEBRATORY NON-BLOCKING UNLOCK BANNER (right above the Action Grid)
	if not _unseen_unlock_banner.is_empty():
		var u_card := _accent_card(UITheme.GOLD, UITheme.PANEL_WARM)
		var uv := _vbox(8)
		u_card.add_child(uv)
		var uhead := HBoxContainer.new()
		uhead.add_theme_constant_override("separation", 8)
		uv.add_child(uhead)
		var u_title := _label(str(_unseen_unlock_banner.get("title", "★ NEW UNLOCK!")), "Overline")
		u_title.add_theme_color_override("font_color", UITheme.GOLD_LIP)
		u_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		uhead.add_child(u_title)
		var u_dismiss := _link_button("×")
		u_dismiss.pressed.connect(func():
			_unseen_unlock_banner = {}
			_refresh_tab()
		)
		uhead.add_child(u_dismiss)
		var urow := HBoxContainer.new()
		urow.add_theme_constant_override("separation", 10)
		uv.add_child(urow)
		var u_body := _wrapped(str(_unseen_unlock_banner.get("body", "")), 19, UITheme.TEXT)
		u_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		urow.add_child(u_body)
		var u_tab := str(_unseen_unlock_banner.get("tab", ""))
		var u_cta := str(_unseen_unlock_banner.get("cta", ""))
		if not u_tab.is_empty() and not u_cta.is_empty():
			var u_btn := _link_button(u_cta)
			u_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			u_btn.pressed.connect(func():
				_unseen_unlock_banner = {}
				_switch_tab(u_tab)
			)
			urow.add_child(u_btn)
		_content.add_child(u_card)

	# 4. PROGRESSIVE ACTION LAYOUT
	var actions_by_id: Dictionary = {}
	for act in content.actions:
		actions_by_id[str(act.get("id", ""))] = act

	if stage <= 1:
		# STAGE 0 & 1: ONE giant impossible-to-miss full-width emerald Earn button!
		var primary_btn: Button
		if not job.is_empty():
			primary_btn = _quick_work_tile(job, run, currency, rates, true)
		elif actions_by_id.has("side_hustle"):
			var sh0: Dictionary = actions_by_id["side_hustle"]
			var sh0_earn := int(sh0.get("earn_paise", 50000)) * (100 + game.simulation.legacy_bonus_pct()) / 100
			var sh0_en := Money.compact_energy(int(sh0.get("energy_milli", 15000)))
			primary_btn = _toy_action_tile(sh0, "Side Hustle", "+%s · -%s EN" % [Money.format(sh0_earn, currency, rates), sh0_en], "WorkButton", true)
		else:
			primary_btn = _quick_work_tile(job, run, currency, rates, true)
		primary_btn.custom_minimum_size = Vector2(0, 120)
		_content.add_child(primary_btn)
		return

	# STAGE 2+: Chunky Toy Action Grid
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)

	grid.add_child(_quick_work_tile(job, run, currency, rates, false))
	if actions_by_id.has("self_study"):
		var ss: Dictionary = actions_by_id["self_study"]
		grid.add_child(_toy_action_tile(ss, "Self-Study", "+5 Intel · -%s EN" % Money.compact_energy(int(ss.get("energy_milli", 14000))), "StudyButton", false))
	if actions_by_id.has("exercise"):
		var ex: Dictionary = actions_by_id["exercise"]
		grid.add_child(_toy_action_tile(ex, "Workout", "+6 Health · -%s EN" % Money.compact_energy(int(ex.get("energy_milli", 16000))), "HealthButton", int(attrs.get("health", 100)) <= 30))
	if stage >= 4 and actions_by_id.has("network"):
		var nw: Dictionary = actions_by_id["network"]
		grid.add_child(_toy_action_tile(nw, "Socialize", "+5 Charisma · -%s EN" % Money.compact_energy(int(nw.get("energy_milli", 14000))), "SocialButton", false))
	elif stage == 3 and actions_by_id.has("side_hustle"):
		var sh3: Dictionary = actions_by_id["side_hustle"]
		var sh3_earn := int(sh3.get("earn_paise", 50000)) * (100 + game.simulation.legacy_bonus_pct()) / 100
		var sh3_en := Money.compact_energy(int(sh3.get("energy_milli", 15000)))
		grid.add_child(_toy_action_tile(sh3, "Side Hustle", "+%s · -%s EN" % [Money.format(sh3_earn, currency, rates), sh3_en], "GoldButton", false))
	_content.add_child(grid)

	# 4b. COMPACT 2-PILL BONUS STRIP (Stage 4: Side Hustle + Volunteer with explicit -EN!)
	if stage >= 4:
		var bonus_row := HBoxContainer.new()
		bonus_row.add_theme_constant_override("separation", 10)
		if actions_by_id.has("side_hustle"):
			var sh: Dictionary = actions_by_id["side_hustle"]
			var sh_earn := int(sh.get("earn_paise", 50000)) * (100 + game.simulation.legacy_bonus_pct()) / 100
			var sh_en := Money.compact_energy(int(sh.get("energy_milli", 15000)))
			var sh_tag := "+%s · -%s EN" % [Money.format(sh_earn, currency, rates), sh_en]
			bonus_row.add_child(_bonus_strip_pill(sh, "Side Hustle", sh_tag, UITheme.ACCENT_TINT, UITheme.ACCENT, UITheme.ACCENT_LIP, false))
		if actions_by_id.has("volunteer"):
			var vol: Dictionary = actions_by_id["volunteer"]
			var vol_en := Money.compact_energy(int(vol.get("energy_milli", 14000)))
			bonus_row.add_child(_bonus_strip_pill(vol, "Volunteer", "+6 Rep · -%s EN" % vol_en, UITheme.PURPLE_TINT, UITheme.PURPLE, UITheme.PURPLE_LIP, false))
		if bonus_row.get_child_count() > 0:
			_content.add_child(bonus_row)

	# 4c. LEGACY & REBIRTH CARD (Surfaced on Life Tab at Rank >= 4 so prestige is unmistakable!)
	if int(rank.get("tier", 1)) >= 4 and not game.is_life_over():
		var lp_prev: Dictionary = game.preview_legacy_points()
		var lp_gain := int(lp_prev.get("lp_earned", 1))
		var bonus_after := int(lp_prev.get("bonus_pct_after", 5))
		var lp_grade := str(lp_prev.get("grade", "B"))
		var leg_card := _accent_card(UITheme.GOLD, UITheme.PANEL_WARM)
		var lv := _vbox(10)
		leg_card.add_child(lv)
		var l_over := _label("★ LEGACY READY  ·  GRADE %s" % lp_grade, "Overline")
		l_over.add_theme_color_override("font_color", UITheme.GOLD_LIP)
		lv.add_child(l_over)
		lv.add_child(_wrapped("Retiring now awards +%d Legacy Points (+%d%% permanent earnings next life)." % [lp_gain, bonus_after], 19, UITheme.TEXT))
		var ret_lp_btn := _button("★ Retire & Claim +%d LP" % lp_gain, "GoldButton", 74)
		ret_lp_btn.pressed.connect(func():
			_confirm(
				"Retire & Start Next Life?",
				"End this run now to claim +%d Legacy Points (+%d%% permanent earnings in your next life) and see your Legacy Scorecard." % [lp_gain, bonus_after],
				"Claim +%d LP & Retire" % lp_gain,
				func(): game.retire_now(),
				false,
				true
			)
		)
		lv.add_child(ret_lp_btn)
		_content.add_child(leg_card)

	# 5. CHUNKY CANDY VITALS (Stage 2-3: Health & Mood only; Stage 4: +Rep & 4 Pastel Trait Chips)
	var vitals_card := _card()
	var vv := _vbox(14)
	vitals_card.add_child(vv)
	var vitals_grid := GridContainer.new()
	vitals_grid.columns = 3 if stage >= 4 else 2
	vitals_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vitals_grid.add_theme_constant_override("h_separation", 14)
	vv.add_child(vitals_grid)
	var hp_val := int(attrs.get("health", 0))
	var mood_val := int(attrs.get("happiness", 0))
	var rep_val := int(attrs.get("reputation", 0))
	vitals_grid.add_child(_mini_meter("Health" + (" !" if hp_val < 30 else ""), hp_val, UITheme.CORAL))
	vitals_grid.add_child(_mini_meter("Mood" + (" !" if mood_val < 30 else ""), mood_val, UITheme.CORAL if mood_val < 30 else UITheme.PURPLE))
	if stage >= 4:
		vitals_grid.add_child(_mini_meter("Rep", rep_val, UITheme.GOLD))
		vv.add_child(_hdivider())
		var chip_row := HBoxContainer.new()
		chip_row.add_theme_constant_override("separation", 8)
		vv.add_child(chip_row)
		var trait_chips := [
			["INT", int(attrs.get("intelligence", 0)), UITheme.BLUE_TINT, UITheme.BLUE, UITheme.BLUE_LIP],
			["CHA", int(attrs.get("charisma", 0)), UITheme.GOLD_TINT, UITheme.GOLD, UITheme.GOLD_LIP],
			["DSC", int(attrs.get("discipline", 0)), UITheme.ACCENT_TINT, UITheme.ACCENT, UITheme.ACCENT_LIP],
			["CRT", int(attrs.get("creativity", 0)), UITheme.PURPLE_TINT, UITheme.PURPLE, UITheme.PURPLE_LIP],
		]
		for tc in trait_chips:
			var chip := _trait_pastel_pill("%s %d" % [str(tc[0]), int(tc[1])], tc[2], tc[3], tc[4])
			chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			chip_row.add_child(chip)
	_content.add_child(vitals_card)

	# 6. COMPACT FOOTER SHORTCUTS (Stage >= 4: Trophies + Full Vitals)
	if stage >= 4:
		var unlocked: Array = run.get("achievements", [])
		var foot_row := HBoxContainer.new()
		foot_row.add_theme_constant_override("separation", 10)
		var trophy_btn := _button("Trophies  ·  %d / %d" % [unlocked.size(), content.achievements.size()], "SecondaryButton", 64)
		trophy_btn.add_theme_font_size_override("font_size", 19)
		trophy_btn.pressed.connect(_show_achievements_modal)
		foot_row.add_child(trophy_btn)
		var vitals_btn := _button("All Traits & Goals", "SecondaryButton", 64)
		vitals_btn.add_theme_font_size_override("font_size", 19)
		vitals_btn.pressed.connect(_show_vitals_modal)
		foot_row.add_child(vitals_btn)
		_content.add_child(foot_row)


func _build_character_stage(run: Dictionary, state: GameState, job_title: String, rank: Dictionary, currency: String, rates: Dictionary, show_net_worth: bool = true) -> Control:
	var hero := _card("ArtCard")
	var stage := Control.new()
	stage.custom_minimum_size = Vector2(0, 224)
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.clip_contents = true
	hero.add_child(stage)

	# Illustrated world backdrop
	var bg_tex := _art(_home_scene_art(run))
	if bg_tex != null:
		var bg_img := _rounded_texture(bg_tex, 24.0, 24.0)
		bg_img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stage.add_child(bg_img)

	# Soft dark readability scrim ONLY over the artwork behind white character text
	var scrim := TextureRect.new()
	scrim.texture = _gradient_texture(
		[Color(0.08, 0.06, 0.14, 0.22), Color(0.08, 0.06, 0.14, 0.18), Color(0.08, 0.06, 0.14, 0.78)],
		[0.0, 0.42, 1.0]
	)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scrim.stretch_mode = TextureRect.STRETCH_SCALE
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(scrim)

	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 16)
	pad.add_theme_constant_override("margin_right", 16)
	pad.add_theme_constant_override("margin_top", 14)
	pad.add_theme_constant_override("margin_bottom", 14)
	stage.add_child(pad)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	pad.add_child(outer)

	# Top floating cheerful pills: ★ RANK 6 · LIVING LEGEND (Gold) + Age 18y · Day 61 (White)
	var top_pills := HBoxContainer.new()
	top_pills.add_theme_constant_override("separation", 8)
	outer.add_child(top_pills)

	var rank_pill := PanelContainer.new()
	rank_pill.add_theme_stylebox_override("panel", UITheme.toy_pill(UITheme.GOLD, UITheme.GOLD_LIP, 16, 12, 5, 3))
	var rank_lbl := _label("★ RANK %d · %s" % [int(rank.get("tier", 1)), str(rank.get("title", "Broke Teen")).to_upper()], "Overline")
	rank_lbl.add_theme_font_size_override("font_size", 14)
	rank_lbl.add_theme_color_override("font_color", UITheme.ACCENT_DARK)
	rank_pill.add_child(rank_lbl)
	top_pills.add_child(rank_pill)

	var total_lp := int(state.meta().get("legacy", {}).get("legacy_points", 0))
	if total_lp > 0:
		var lp_badge := PanelContainer.new()
		lp_badge.add_theme_stylebox_override("panel", UITheme.toy_pill(UITheme.PURPLE_TINT, UITheme.PURPLE, 16, 10, 5, 3))
		var lp_lbl := _label("★ %d LP (+%d%%)" % [total_lp, game.simulation.legacy_bonus_pct()], "Overline")
		lp_lbl.add_theme_font_size_override("font_size", 13)
		lp_lbl.add_theme_color_override("font_color", UITheme.PURPLE_LIP)
		lp_badge.add_child(lp_lbl)
		top_pills.add_child(lp_badge)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_pills.add_child(spacer)

	var age_pill := PanelContainer.new()
	age_pill.add_theme_stylebox_override("panel", UITheme.toy_pill(UITheme.PANEL, UITheme.BORDER_LIP, 16, 12, 5, 3))
	_header_age = _label("Age %s · Day %d" % [game.get_age_string(), game.get_life_days() + 1], "Tiny")
	_header_age.add_theme_font_size_override("font_size", 15)
	_header_age.add_theme_color_override("font_color", UITheme.TEXT)
	age_pill.add_child(_header_age)
	top_pills.add_child(age_pill)

	var v_spacer := Control.new()
	v_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(v_spacer)

	# Bottom row: 78x78 Circular Sticker Portrait + Bold White Name/Job/Streak + Net Worth White Pill
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 14)
	outer.add_child(bot)

	var player_name := str(run.get("name", "Alex"))
	var seed_val := int(run.get("seed", abs(player_name.hash())))
	var avatar_path := str(AVATAR_ART[abs(seed_val) % AVATAR_ART.size()])
	bot.add_child(_portrait_circle(avatar_path, 78, true))

	var info := _vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bot.add_child(info)

	var name_lbl := _label(player_name, "H2")
	name_lbl.add_theme_font_size_override("font_size", 34)
	name_lbl.add_theme_color_override("font_color", UITheme.ON_COLOR)
	info.add_child(name_lbl)

	var streak_days := int(run.get("streak_days", 0))
	var streak_pct := game.simulation.streak_bonus_pct()
	var sub_text := job_title
	if streak_days >= 2:
		sub_text += "  ·  🔥 %dd (+%d%%)" % [streak_days, streak_pct]
	var sub_lbl := _label(sub_text, "Tiny")
	sub_lbl.add_theme_font_size_override("font_size", 17)
	sub_lbl.add_theme_color_override("font_color", Color("#FFFBEB"))
	info.add_child(sub_lbl)

	if show_net_worth:
		var nw_pill := PanelContainer.new()
		nw_pill.size_flags_vertical = Control.SIZE_SHRINK_END
		nw_pill.add_theme_stylebox_override("panel", UITheme.toy_pill(UITheme.PANEL, UITheme.BORDER_LIP, 16, 12, 6, 3))
		var nw_lbl := _label("Net Worth " + Money.format(game.economy.net_worth(state), currency, rates), "Tiny")
		nw_lbl.add_theme_font_size_override("font_size", 15)
		nw_lbl.add_theme_color_override("font_color", UITheme.TEXT)
		nw_pill.add_child(nw_lbl)
		bot.add_child(nw_pill)

	_set_mouse_ignore_recursive(stage)
	return hero


func _build_live_chronicle_card(run: Dictionary, state: GameState, show_full_log: bool = true) -> Control:
	## Warm Storybook "TODAY'S STORY" Card (#FFFBEB with 5px #EAB308 bottom lip)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UITheme.toy_card(UITheme.PANEL_WARM, Color("#EAB308"), Color("#EAB308"), 24, 18, 8))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := _vbox(10)
	card.add_child(v)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	v.add_child(head)
	var tag := _label("TODAY'S STORY  ·  DAY %d" % (game.get_life_days() + 1), "Overline")
	tag.add_theme_color_override("font_color", UITheme.GOLD_LIP)
	tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tag)
	if game.economy.pending(state) > 0:
		var v_btn := _link_button("Collect Vault  →")
		v_btn.pressed.connect(func():
			_empire_subtab = "businesses"
			_switch_tab("business")
		)
		head.add_child(v_btn)
	if show_full_log:
		var full_btn := _link_button("Full Log  →")
		full_btn.pressed.connect(_show_activity_modal)
		head.add_child(full_btn)

	var feed: Array = run.get("feed", [])
	if feed.is_empty():
		v.add_child(_wrapped("Day 1 begins. Make your first move below or press + DAY.", 20, UITheme.TEXT))
	else:
		var start := maxi(0, feed.size() - 5)
		for i in range(feed.size() - 1, start - 1, -1):
			var item: Dictionary = feed[i]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			var dot := _label("●", "Tiny")
			dot.add_theme_font_size_override("font_size", 12)
			dot.add_theme_color_override("font_color", _feed_color(str(item.get("kind", "action"))))
			dot.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			row.add_child(dot)
			var entry_box := _vbox(5)
			entry_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var is_latest := i == feed.size() - 1
			entry_box.add_child(_wrapped(str(item.get("text", "")), 20 if is_latest else 17, UITheme.TEXT if is_latest else UITheme.MUTED))
			var badges: Variant = item.get("badges", [])
			if i >= feed.size() - 2 and badges is Array and not (badges as Array).is_empty():
				var flow := HFlowContainer.new()
				flow.add_theme_constant_override("h_separation", 6)
				flow.add_theme_constant_override("v_separation", 4)
				flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
				for b in (badges as Array):
					var btext := str(b.get("text", "")) if b is Dictionary else str(b)
					var bkind := str(b.get("kind", "action")) if b is Dictionary else "action"
					if not btext.is_empty():
						flow.add_child(_feed_badge_pill(btext, bkind))
				entry_box.add_child(flow)
			row.add_child(entry_box)
			v.add_child(row)
	return card


func _feed_badge_pill(text: String, kind: String) -> PanelContainer:
	var bg := UITheme.ACCENT_TINT
	var border := UITheme.ACCENT
	var ink := UITheme.ACCENT_LIP
	match kind:
		"wealth":
			bg = UITheme.ACCENT_TINT
			border = UITheme.ACCENT
			ink = UITheme.ACCENT_LIP
		"career":
			bg = UITheme.BLUE_TINT
			border = UITheme.BLUE
			ink = UITheme.BLUE_LIP
		"achievement", "goal":
			bg = UITheme.GOLD_TINT
			border = UITheme.GOLD
			ink = UITheme.GOLD_LIP
		"warning":
			bg = UITheme.CORAL_TINT
			border = UITheme.CORAL
			ink = UITheme.CORAL_LIP
		"event":
			bg = UITheme.PURPLE_TINT
			border = UITheme.PURPLE
			ink = UITheme.PURPLE_LIP
		_:
			bg = UITheme.PANEL_2
			border = UITheme.BORDER_LIP
			ink = UITheme.MUTED
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_theme_stylebox_override("panel", UITheme._pill(bg, border, 12, 10, 3))
	var lbl := _label(text, "MonoSmall")
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", ink)
	pill.add_child(lbl)
	return pill


func _quick_work_tile(job: Dictionary, run: Dictionary, currency: String, rates: Dictionary, _spotlight: bool = false) -> Button:
	var btn := Button.new()
	btn.theme_type_variation = "WorkButton"
	btn.custom_minimum_size = Vector2(0, 108)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.clip_contents = true
	var has_job := not job.is_empty()
	var can_work := true
	var tag_text := "Find Role →"
	var title_text := "Get a Job"
	if has_job:
		var shifts_today := int(run.get("shifts_today", 0))
		var cost := int(job.get("energy_cost_milli", 0))
		var s_pct := game.simulation.streak_bonus_pct()
		var pay_info := game.effective_shift_pay_paise()
		var eff_sal := int(pay_info.get("total", int(job.get("salary_paise_per_day", 0))))
		var has_exec := int(pay_info.get("exec_bonus", 0)) > 0
		if shifts_today >= 3:
			title_text = "Done 3/3 · Tap + DAY"
			tag_text = "All shifts complete today"
			btn.modulate = Color(1, 1, 1, 0.58)
			btn.pressed.connect(func():
				if _dock_day_btn != null and is_instance_valid(_dock_day_btn):
					_pulse_control(_dock_day_btn, 1.08)
				_show_toast("3/3 shifts done today — tap + DAY to rest & reset!", "info")
			)
		else:
			can_work = int(run.get("energy_milli", 0)) >= cost
			title_text = "Work Shift (%d/3)" % shifts_today
			var flair := " ⚡" if has_exec else (" 🔥" if s_pct > 0 else "")
			tag_text = "+%s%s · -%s EN" % [Money.format(eff_sal, currency, rates), flair, Money.compact_energy(cost)]
			if not can_work:
				btn.modulate = Color(1, 1, 1, 0.58)
			btn.pressed.connect(func(): _after_result(game.work_shift(), "cash"))
	else:
		btn.pressed.connect(func():
			_career_subtab = "jobs"
			_switch_tab("career")
		)
	_wire_click(btn)
	_populate_toy_action_btn(btn, "briefcase", title_text, tag_text)
	return btn


func _toy_action_tile(action: Dictionary, display_title: String, tag_text: String, btn_variation: String, _spotlight: bool = false) -> Button:
	var energy_cost := int(action.get("energy_milli", 0))
	var cash_cost := int(action.get("cost_paise", 0))
	var action_id := str(action.get("id", ""))
	var has_energy := int(game.state.run().get("energy_milli", 0)) >= energy_cost
	var has_cash := game.economy.cash(game.state) >= cash_cost
	var available: bool = has_energy and has_cash

	var btn := Button.new()
	btn.theme_type_variation = btn_variation
	btn.custom_minimum_size = Vector2(0, 108)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.clip_contents = true
	if not available:
		btn.modulate = Color(1, 1, 1, 0.58)
	btn.pressed.connect(func(): _after_result(game.perform_action(action_id), "cash" if int(action.get("earn_paise", 0)) > 0 else "success"))
	_wire_click(btn)
	_populate_toy_action_btn(btn, str(action.get("icon", "spark")), display_title, tag_text)
	return btn


func _populate_toy_action_btn(btn: Button, icon_name: String, title_text: String, tag_text: String) -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 14)
	btn.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(row)

	# White icon in translucent circle
	var circle := PanelContainer.new()
	circle.custom_minimum_size = Vector2(48, 48)
	circle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	circle.add_theme_stylebox_override("panel", UITheme._surface(Color(1, 1, 1, 0.24), Color(0, 0, 0, 0), 24, 0, 0, 0))
	var cc := CenterContainer.new()
	circle.add_child(cc)
	var ic := _icon(icon_name, 26)
	ic.modulate = UITheme.ON_COLOR
	cc.add_child(ic)
	row.add_child(circle)

	var tbox := _vbox(5)
	tbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(tbox)

	var t := _label(title_text, "H2")
	t.add_theme_font_size_override("font_size", 23)
	t.add_theme_color_override("font_color", UITheme.ON_COLOR)
	t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.30))
	t.add_theme_constant_override("shadow_offset_y", 2)
	t.add_theme_constant_override("shadow_outline_size", 1)
	tbox.add_child(t)

	var tag_wrap := HBoxContainer.new()
	tbox.add_child(tag_wrap)
	var tag_pill := PanelContainer.new()
	tag_pill.add_theme_stylebox_override("panel", UITheme._pill(Color(0, 0, 0, 0.24), Color(0, 0, 0, 0), 12, 10, 4))
	var tag_lbl := _label(tag_text, "H3")
	tag_lbl.add_theme_font_size_override("font_size", 15)
	tag_lbl.add_theme_color_override("font_color", UITheme.ON_COLOR)
	tag_pill.add_child(tag_lbl)
	tag_wrap.add_child(tag_pill)

	_set_mouse_ignore_recursive(margin)


func _bonus_strip_pill(action: Dictionary, title_text: String, tag_text: String, bg: Color, border: Color, ink: Color, spotlight: bool = false) -> Button:
	var energy_cost := int(action.get("energy_milli", 0))
	var cash_cost := int(action.get("cost_paise", 0))
	var action_id := str(action.get("id", ""))
	var available := int(game.state.run().get("energy_milli", 0)) >= energy_cost and game.economy.cash(game.state) >= cash_cost

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 62)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_ALL
	var lip := UITheme.GOLD if spotlight else ink
	btn.add_theme_stylebox_override("normal", UITheme.toy_pill(bg, lip, 20, 14, 8, 5))
	btn.add_theme_stylebox_override("hover", UITheme.toy_pill(bg.lightened(0.04), lip, 20, 14, 8, 5))
	btn.add_theme_stylebox_override("pressed", UITheme.toy_pill(bg.darkened(0.05), lip, 20, 14, 10, 2))
	if not available:
		btn.modulate = Color(1, 1, 1, 0.56)
	btn.pressed.connect(func(): _after_result(game.perform_action(action_id), "cash" if int(action.get("earn_paise", 0)) > 0 else "success"))
	_wire_click(btn)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 10)
	btn.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(row)

	var ic := _icon(str(action.get("icon", "spark")), 20)
	ic.modulate = border
	row.add_child(ic)

	var lbl := _label("%s · %s" % [title_text, tag_text], "Tiny")
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", ink)
	row.add_child(lbl)

	_set_mouse_ignore_recursive(margin)
	return btn


func _trait_pastel_pill(text: String, bg: Color, border: Color, ink: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme._pill(bg, border, 16, 10, 8))
	var lbl := _label(text, "MonoSmall")
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", ink)
	p.add_child(lbl)
	return p


func _build_relationship_card() -> Control:
	var rel: Dictionary = game.state.run().get("relationship", {})
	var card := _card()
	var v := _vbox(12)
	card.add_child(v)
	if not bool(rel.get("active", false)):
		v.add_child(_label("CLOSE TO YOU", "Overline"))
		var h := _label("The people you haven't met yet.", "H2")
		h.add_theme_font_size_override("font_size", 36)
		v.add_child(h)
		v.add_child(_wrapped("A life is more than a balance sheet. Meeting someone is free; building something real takes time.", 21, UITheme.MUTED))
		var meet := _button("Meet Someone", "SecondaryButton", 82)
		meet.pressed.connect(func(): _after_result(game.relationship_action("meet"), "success"))
		v.add_child(meet)
		return card

	var stage_names: Array = content.relationship.get("stage_names", ["Acquaintance", "Friend", "Dating", "Partner"])
	var stage := clampi(int(rel.get("stage", 0)), 0, stage_names.size() - 1)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	v.add_child(top)
	top.add_child(_portrait_circle(_avatar_for(str(rel.get("name", ""))), 84))
	var info := _vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(info)
	info.add_child(_label(str(stage_names[stage]).to_upper(), "Overline"))
	var rname := _label(str(rel.get("name", "Partner")), "H2")
	rname.add_theme_font_size_override("font_size", 38)
	info.add_child(rname)
	info.add_child(_label("Compatibility %d / 100" % int(rel.get("compatibility", 0)), "Tiny"))
	var open := _link_button("Visit  →")
	open.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	open.pressed.connect(func(): _switch_tab("relationships"))
	top.add_child(open)

	var meters := GridContainer.new()
	meters.columns = 2
	meters.add_theme_constant_override("h_separation", 16)
	v.add_child(meters)
	meters.add_child(_mini_meter("Affection", int(rel.get("affection", 0)), UITheme.CORAL))
	meters.add_child(_mini_meter("Trust", int(rel.get("trust", 0)), UITheme.BLUE))
	return card


func _build_journal_strip() -> Control:
	var unlocked: Array = game.state.run().get("achievements", [])
	var v := _vbox(10)
	v.add_child(_section_header("Life Journal", "Attributes, milestones, and recent moments."))
	var row := GridContainer.new()
	row.columns = 3
	row.add_theme_constant_override("h_separation", 10)
	v.add_child(row)
	var items := [
		["Vitals", "7 traits", UITheme.CORAL, _show_vitals_modal],
		["Trophies", "%d / %d" % [unlocked.size(), content.achievements.size()], UITheme.GOLD, _show_achievements_modal],
		["Journal", "Recent log", UITheme.BLUE, _show_activity_modal],
	]
	for item in items:
		var btn := _button("%s\n%s" % [item[0], item[1]], "SecondaryButton", 92)
		btn.add_theme_font_size_override("font_size", 20)
		btn.pressed.connect(item[3])
		row.add_child(btn)
	return v


func _pick_focus_goal(views: Dictionary) -> Dictionary:
	for section in ["daily", "weekly"]:
		for goal in views.get(section, []):
			if not bool(goal.get("claimed", false)):
				return goal
	var daily: Array = views.get("daily", [])
	return daily[0] if not daily.is_empty() else {}


# ---------------------------------------------------------------------------
# CAREER TAB — Painted Career Environments, Visual Ladder & Craft Mastery
# ---------------------------------------------------------------------------

func _build_career_tab() -> void:
	var state: GameState = game.state
	var run := state.run()
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var job: Dictionary = game.simulation.current_job()

	# 1. CURRENT ROLE SCENE CARD
	var card := _card("ArtCard")
	var v := _vbox(0)
	card.add_child(v)
	if job.is_empty():
		v.add_child(_scene_banner(HERO_ART, 260, "Your Calling", "Find your first door.", "Every path starts with one role. Service jobs welcome newcomers right away.", "Seeking", 28.0, 0.0))
		var body := _plinth_margin()
		v.add_child(body)
		body.add_child(_wrapped("Explore the six career tracks below. Build skills and attributes to unlock higher titles — you can change paths anytime.", 21, UITheme.MUTED))
	else:
		var path_id := str(job.get("path_id", "service"))
		var xp := int(run.get("career", {}).get("career_xp", 0))
		var shifts := int(run.get("career", {}).get("total_shifts", 0))
		v.add_child(_scene_banner(
			_career_art_for_path(path_id),
			290,
			str(job.get("path", "")) + " Track",
			str(job.get("title", "Job")),
			"%s / day  ·  %d shifts completed  ·  %d XP" % [Money.format(int(job.get("salary_paise_per_day", 0)), currency, rates), shifts, xp],
			"Satisfaction %d%%" % int(job.get("satisfaction", 0)),
			28.0,
			0.0
		))
		var body := _plinth_margin()
		v.add_child(body)
		var bv := _vbox(14)
		body.add_child(bv)

		var work_btn := _button("Clock In  ·  +" + Money.format(int(job.get("salary_paise_per_day", 0)), currency, rates), "WorkButton", 88)
		work_btn.disabled = int(run.get("energy_milli", 0)) < int(job.get("energy_cost_milli", 0))
		work_btn.pressed.connect(func(): _after_result(game.work_shift(), "cash"))
		bv.add_child(work_btn)

		# Visual 3-Step Career Ladder for current track!
		var track_roles: Array = content.career_paths.get(str(job.get("path", "")), [])
		if not track_roles.is_empty():
			bv.add_child(_career_ladder_strip(track_roles, str(job.get("id", ""))))

		var next_role := _next_role_in_path(job)
		if not next_role.is_empty():
			var next_status: Dictionary = game.simulation.requirements_for_job(str(next_role.get("id", "")))
			var next_text := "Ready for promotion to %s!" % str(next_role.get("title", "")) if next_status.get("ok", false) else "Next promotion (%s): %s" % [str(next_role.get("title", "")), ", ".join(next_status.get("missing", []))]
			var nl := _wrapped(next_text, 19, UITheme.ACCENT_LIP if next_status.get("ok", false) else UITheme.MUTED)
			bv.add_child(nl)
			if bool(next_status.get("ok", false)):
				var promo_btn := _button("Promote to %s  ·  %s/day" % [str(next_role.get("title", "")), Money.format(int(next_role.get("salary_paise_per_day", 0)), currency, rates)], "GoldButton", 74)
				promo_btn.pressed.connect(func(): _after_result(game.take_job(str(next_role.get("id", ""))), "success"))
				bv.add_child(promo_btn)
			else:
				# 1-tap Quick Study button for the exact skill needed for your next promotion!
				var req_skills: Dictionary = next_role.get("requirements", {}).get("skills", {})
				for sk_id in req_skills:
					var cur_sk := int(run.get("skills", {}).get(sk_id, 0))
					var need_sk := int(req_skills[sk_id])
					if cur_sk < need_sk:
						var sk_def: Dictionary = content.skill_by_id.get(sk_id, {})
						var q_btn := _button("Study %s (+%d)  ·  %s · -%s EN" % [
							str(sk_def.get("name", sk_id)),
							int(sk_def.get("course_gain", 5)),
							_money(int(sk_def.get("course_cost_paise", 0))),
							Money.compact_energy(int(sk_def.get("course_energy_milli", 0))),
						], "StudyButton", 68)
						q_btn.add_theme_font_size_override("font_size", 19)
						q_btn.pressed.connect(func(): _after_result(game.train_skill(str(sk_id)), "success"))
						bv.add_child(q_btn)
						break
	_content.add_child(card)

	# 2. CLEAN SWITCHER: CAREER TRACKS | ALL SKILLS (8)
	var switcher := HBoxContainer.new()
	switcher.add_theme_constant_override("separation", 10)
	_content.add_child(switcher)
	var jobs_tab_btn := _button("Career Tracks", "PrimaryButton" if _career_subtab == "jobs" else "SecondaryButton", 64)
	jobs_tab_btn.add_theme_font_size_override("font_size", 20)
	jobs_tab_btn.pressed.connect(func():
		_career_subtab = "jobs"
		_refresh_tab()
	)
	switcher.add_child(jobs_tab_btn)
	var skills_tab_btn := _button("All Skills (%d)" % content.skills.size(), "PrimaryButton" if _career_subtab == "skills" else "SecondaryButton", 64)
	skills_tab_btn.add_theme_font_size_override("font_size", 20)
	skills_tab_btn.pressed.connect(func():
		_career_subtab = "skills"
		_refresh_tab()
	)
	switcher.add_child(skills_tab_btn)

	if _career_subtab == "skills":
		_content.add_child(_section_header("Craft & Skills", "Study to unlock senior roles and higher paydays."))
		var skills_card := _card()
		var sv := _vbox(14)
		skills_card.add_child(sv)
		for i in content.skills.size():
			if i > 0:
				sv.add_child(_hdivider())
			sv.add_child(_skill_row(content.skills[i], run, currency, rates))
		_content.add_child(skills_card)
		return

	# ZERO JOB PILE-UP: Only show higher-paying promotions (if employed) or starter jobs (if unemployed)
	var current_job_id := str(run.get("career", {}).get("job_id", ""))
	var current_salary := int(job.get("salary_paise_per_day", 0)) if not job.is_empty() else 0
	var upgrade_roles: Array = []
	for path_name in content.career_path_order:
		for role in content.career_paths[path_name]:
			var rid := str(role.get("id", ""))
			if rid == current_job_id:
				continue
			if not bool(game.simulation.requirements_for_job(rid).get("ok", false)):
				continue
			if current_salary > 0 and int(role.get("salary_paise_per_day", 0)) <= current_salary:
				continue
			upgrade_roles.append(role)
	upgrade_roles.sort_custom(func(a, b): return int(a.get("salary_paise_per_day", 0)) > int(b.get("salary_paise_per_day", 0)))

	if not upgrade_roles.is_empty():
		var ready_card := _accent_card(UITheme.ACCENT, Color("#F0FDF4"))
		var ready_v := _vbox(12)
		ready_card.add_child(ready_v)
		var r_over := _label("HIGHER-PAYING ROLES UNLOCKED" if current_salary > 0 else "START YOUR FIRST JOB", "Overline")
		r_over.add_theme_color_override("font_color", UITheme.ACCENT_LIP)
		ready_v.add_child(r_over)
		for i in mini(2, upgrade_roles.size()):
			if i > 0:
				ready_v.add_child(_hdivider())
			ready_v.add_child(_career_row(upgrade_roles[i], run, currency, rates))
		_content.add_child(ready_card)

	# CAREER TRACKS — Clean pastel header band if matching current job hero (NO duplicated art!)
	_content.add_child(_section_header("Career Tracks", "Eighteen roles across six industries."))
	var cur_path_id := str(job.get("path_id", ""))
	var track_pastels := {
		"technology": [UITheme.BLUE_TINT, UITheme.BLUE, UITheme.BLUE_LIP, "laptop"],
		"business": [UITheme.GOLD_TINT, UITheme.GOLD, UITheme.GOLD_LIP, "briefcase"],
		"finance": [UITheme.ACCENT_TINT, UITheme.ACCENT, UITheme.ACCENT_LIP, "chart"],
		"creative": [UITheme.PURPLE_TINT, UITheme.PURPLE, UITheme.PURPLE_LIP, "spark"],
		"service": [UITheme.CORAL_TINT, UITheme.CORAL, UITheme.CORAL_LIP, "coffee"],
		"entrepreneurship": [UITheme.GOLD_TINT, UITheme.GOLD, UITheme.GOLD_LIP, "home"],
	}
	for path_name in content.career_path_order:
		var roles: Array = content.career_paths[path_name]
		var path_id := str(roles[0].get("path_id", ""))
		var track_card := _card("ArtCard")
		var tv := _vbox(0)
		track_card.add_child(tv)
		if path_id == cur_path_id and not cur_path_id.is_empty():
			# Pastel header band instead of duplicating the exact same hero image right below!
			var tp: Array = track_pastels.get(path_id, [UITheme.BLUE_TINT, UITheme.BLUE, UITheme.BLUE_LIP, "briefcase"])
			var band := PanelContainer.new()
			var bsb := StyleBoxFlat.new()
			bsb.bg_color = tp[0]
			bsb.border_color = tp[1]
			bsb.border_width_bottom = 3
			bsb.corner_radius_top_left = 22
			bsb.corner_radius_top_right = 22
			bsb.content_margin_left = 20
			bsb.content_margin_right = 20
			bsb.content_margin_top = 16
			bsb.content_margin_bottom = 16
			band.add_theme_stylebox_override("panel", bsb)
			var brow := HBoxContainer.new()
			brow.add_theme_constant_override("separation", 12)
			band.add_child(brow)
			brow.add_child(_tinted_medallion(str(tp[3]), tp[1], 44))
			var bcol := _vbox(2)
			bcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bcol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			brow.add_child(bcol)
			var bover := _label("YOUR CURRENT TRACK", "Overline")
			bover.add_theme_color_override("font_color", tp[2])
			bcol.add_child(bover)
			var btitle := _label(str(path_name), "H2")
			btitle.add_theme_font_size_override("font_size", 32)
			bcol.add_child(btitle)
			var bbadge := _pill_badge("%d roles" % roles.size(), tp[1])
			bbadge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			brow.add_child(bbadge)
			tv.add_child(band)
		else:
			tv.add_child(_scene_banner(_career_art_for_path(path_id), 156, "Career Track", str(path_name), "", "%d roles" % roles.size(), 24.0, 0.0))
		var tm := _plinth_margin()
		tv.add_child(tm)
		var rv := _vbox(12)
		tm.add_child(rv)
		for i in roles.size():
			rv.add_child(_career_row(roles[i], run, currency, rates, i + 1))
		_content.add_child(track_card)


func _career_ladder_strip(roles: Array, current_id: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var passed := true
	for i in roles.size():
		var r: Dictionary = roles[i]
		var rid := str(r.get("id", ""))
		var is_cur := rid == current_id
		var pill := PanelContainer.new()
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg := UITheme.GOLD_TINT if is_cur else (UITheme.ACCENT_TINT if passed else UITheme.PANEL_2)
		var bd := UITheme.GOLD if is_cur else (UITheme.ACCENT if passed else UITheme.BORDER)
		pill.add_theme_stylebox_override("panel", UITheme._pill(bg, bd, 14, 8, 8))
		var lbl := _label(str(r.get("title", "")), "Tiny")
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", UITheme.GOLD_LIP if is_cur else (UITheme.ACCENT_LIP if passed else UITheme.DIM))
		pill.add_child(lbl)
		row.add_child(pill)
		if is_cur:
			passed = false
	return row


func _next_role_in_path(current: Dictionary) -> Dictionary:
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
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)

	var left := _vbox(5)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(left)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	left.add_child(top)
	var ic := _icon(str(skill.get("icon", "book")), 22)
	ic.modulate = UITheme.GOLD
	top.add_child(ic)
	var sname := _label(str(skill.get("name", skill_id)), "H3")
	sname.add_theme_font_size_override("font_size", 24)
	sname.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sname)
	var slvl := _label("%d / 100" % level, "MonoSmall")
	slvl.add_theme_color_override("font_color", UITheme.IVORY)
	top.add_child(slvl)

	left.add_child(_colored_bar(level, 100, UITheme.BLUE, 12))
	left.add_child(_label("%s  ·  %s EN  ·  +%d" % [_money(int(skill.get("course_cost_paise", 0))), Money.compact_energy(int(skill.get("course_energy_milli", 0))), int(skill.get("course_gain", 5))], "Tiny"))

	var train := _button("Study", "StudyButton", 68)
	train.custom_minimum_size = Vector2(124, 68)
	train.size_flags_horizontal = Control.SIZE_SHRINK_END
	train.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	train.add_theme_font_size_override("font_size", 21)
	train.disabled = level >= 100 or game.economy.cash(game.state) < int(skill.get("course_cost_paise", 0)) or int(run.get("energy_milli", 0)) < int(skill.get("course_energy_milli", 0))
	train.pressed.connect(func(): _after_result(game.train_skill(skill_id), "success"))
	h.add_child(train)
	return h


func _career_row(role: Dictionary, run: Dictionary, currency: String, rates: Dictionary, tier_num: int = 0) -> Control:
	## Chunky rounded tier rung card (kills flat HR divider table!)
	var job_id := str(role.get("id", ""))
	var status: Dictionary = game.simulation.requirements_for_job(job_id)
	var eligible := bool(status.get("ok", false))
	var current := str(run.get("career", {}).get("job_id", "")) == job_id

	var rung := PanelContainer.new()
	rung.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rung_bg := UITheme.PANEL_WARM if current else (Color("#F0FDF4") if eligible else UITheme.PANEL_2)
	var rung_bd := UITheme.GOLD if current else (UITheme.ACCENT if eligible else UITheme.BORDER)
	rung.add_theme_stylebox_override("panel", UITheme._surface(rung_bg, rung_bd, 18, 14, 0, 2))

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	rung.add_child(h)

	if tier_num > 0:
		var badge := PanelContainer.new()
		badge.custom_minimum_size = Vector2(56, 56)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var b_bg := UITheme.GOLD if current else (UITheme.ACCENT if eligible else UITheme.BG_2)
		var b_bd := UITheme.GOLD_LIP if current else (UITheme.ACCENT_LIP if eligible else UITheme.BORDER_LIP)
		badge.add_theme_stylebox_override("panel", UITheme._surface(b_bg, b_bd, 28, 0, 0, 2))
		var b_text := ("Lv %d\n★" % tier_num) if current else (("Lv %d" % tier_num) if eligible else ("Lv %d\n🔒" % tier_num))
		var blbl := _label(b_text, "H3")
		blbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		blbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		blbl.add_theme_font_size_override("font_size", 14)
		blbl.add_theme_color_override("font_color", UITheme.ACCENT_DARK if current else (UITheme.ON_COLOR if eligible else UITheme.MUTED))
		badge.add_child(blbl)
		h.add_child(badge)

	var left := _vbox(3)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(left)

	var title := _label(str(role.get("title", job_id)), "SerifSmall")
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", UITheme.GOLD_LIP if current else UITheme.TEXT)
	left.add_child(title)

	var sal_lbl := _label("%s/day  ·  %s EN" % [Money.format(int(role.get("salary_paise_per_day", 0)), currency, rates), Money.compact_energy(int(role.get("energy_cost_milli", 0)))], "MonoSmall")
	sal_lbl.add_theme_font_size_override("font_size", 18)
	sal_lbl.add_theme_color_override("font_color", UITheme.TEXT if (current or eligible) else UITheme.MUTED)
	left.add_child(sal_lbl)

	var req_text := "Current role" if current else ("Eligible to apply" if eligible else "Needs: " + ", ".join(status.get("missing", [])))
	left.add_child(_wrapped(req_text, 17, UITheme.ACCENT_LIP if (current or eligible) else UITheme.MUTED))

	var cur_job: Dictionary = game.simulation.current_job()
	var cur_sal := int(cur_job.get("salary_paise_per_day", 0)) if not cur_job.is_empty() else 0
	var is_demotion := not current and cur_sal > 0 and int(role.get("salary_paise_per_day", 0)) < cur_sal
	if current:
		var act_pill := PanelContainer.new()
		act_pill.custom_minimum_size = Vector2(118, 56)
		act_pill.size_flags_horizontal = Control.SIZE_SHRINK_END
		act_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_pill.add_theme_stylebox_override("panel", UITheme._pill(UITheme.ACCENT_TINT, UITheme.ACCENT, 18, 12, 8))
		var albl := _label("✓ Active", "H3")
		albl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		albl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		albl.add_theme_font_size_override("font_size", 19)
		albl.add_theme_color_override("font_color", UITheme.ACCENT_LIP)
		act_pill.add_child(albl)
		h.add_child(act_pill)
	elif not eligible:
		var lock_pill := PanelContainer.new()
		lock_pill.custom_minimum_size = Vector2(118, 56)
		lock_pill.size_flags_horizontal = Control.SIZE_SHRINK_END
		lock_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lock_pill.add_theme_stylebox_override("panel", UITheme._pill(UITheme.BG_2, UITheme.BORDER_LIP, 18, 12, 8))
		var llbl := _label("🔒 Locked", "H3")
		llbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		llbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		llbl.add_theme_font_size_override("font_size", 18)
		llbl.add_theme_color_override("font_color", UITheme.MUTED)
		lock_pill.add_child(llbl)
		h.add_child(lock_pill)
	else:
		var btn := _button("Switch" if is_demotion else "Apply", "SecondaryButton" if is_demotion else "WorkButton", 58)
		btn.pressed.connect(func(): _after_result(game.take_job(job_id), "success"))
		btn.custom_minimum_size = Vector2(118, 58)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_END
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.add_theme_font_size_override("font_size", 20)
		h.add_child(btn)
	return rung


# ---------------------------------------------------------------------------
# EMPIRE TAB — Hero Architectural Business Cards (THE CENTERPIECE!)
# ---------------------------------------------------------------------------

func _build_business_tab() -> void:
	# Clean unified switcher: Your Block (Businesses) | Properties & Bank
	var switcher := HBoxContainer.new()
	switcher.add_theme_constant_override("separation", 10)
	_content.add_child(switcher)
	var biz_btn := _button("Your Block", "PrimaryButton" if _empire_subtab == "businesses" else "SecondaryButton", 62)
	biz_btn.add_theme_font_size_override("font_size", 20)
	biz_btn.pressed.connect(func():
		_empire_subtab = "businesses"
		_refresh_tab()
	)
	switcher.add_child(biz_btn)
	var prop_btn := _button("Properties & Bank", "PrimaryButton" if _empire_subtab == "wealth" else "SecondaryButton", 62)
	prop_btn.add_theme_font_size_override("font_size", 20)
	prop_btn.pressed.connect(func():
		_empire_subtab = "wealth"
		_refresh_tab()
	)
	switcher.add_child(prop_btn)

	if _empire_subtab == "wealth":
		_build_wealth_tab()
		return

	var state: GameState = game.state
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var owned_count := game.economy.owned_business_count(state)
	var pending := game.economy.pending(state)

	# 1. EMPIRE TREASURY BANNER (Warm golden accent, clean hierarchy, zero boxed KPI clutter)
	var summary := _accent_card(UITheme.GOLD, UITheme.PANEL_WARM)
	var sv := _vbox(12)
	summary.add_child(sv)

	var top := HBoxContainer.new()
	sv.add_child(top)
	var title := _label("Your Empire", "H2")
	title.add_theme_font_size_override("font_size", 46)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var ops := _pill_badge("%d / 3 Operating" % owned_count, UITheme.GOLD if owned_count > 0 else UITheme.MUTED)
	ops.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(ops)

	var money_row := HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 14)
	sv.add_child(money_row)

	var pbox := _vbox(2)
	pbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	money_row.add_child(pbox)
	pbox.add_child(_label("DAILY PASSIVE", "Overline"))
	var pval := _label(Money.format(game.economy.passive_per_day(state), currency, rates) + "/day", "Mono")
	pval.add_theme_font_size_override("font_size", 26)
	pval.add_theme_color_override("font_color", UITheme.ACCENT_LIP)
	pbox.add_child(pval)
	_crest_passive_label = pval

	var vbox_vault := _vbox(2)
	vbox_vault.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	money_row.add_child(vbox_vault)
	vbox_vault.add_child(_label("IN VAULT", "Overline"))
	var pv := _label(Money.format(pending, currency, rates), "H2")
	pv.add_theme_font_size_override("font_size", 34)
	pv.add_theme_color_override("font_color", UITheme.GOLD_LIP)
	vbox_vault.add_child(pv)
	_crest_vault_label = pv

	var collect := _button("Collect", "WorkButton", 78)
	collect.custom_minimum_size = Vector2(168, 78)
	collect.size_flags_horizontal = Control.SIZE_SHRINK_END
	collect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	collect.disabled = pending <= 0
	collect.pressed.connect(func(): _after_result(game.collect_pending(), "cash"))
	money_row.add_child(collect)
	_crest_collect = collect
	_content.add_child(summary)

	# 2. YOUR BLOCK — Showcase Architectural Cards
	_content.add_child(_section_header("Your Block", "Each venture grows into a landmark as you invest and hire."))
	for biz in content.businesses:
		_content.add_child(_plot_tile(biz, state, currency, rates))

	# Quiet gameplay footnote (dynamic offline cap & rate)
	var off_hrs := int(content.balance.get("offline_cap_hours", 6))
	var off_pct := int(content.balance.get("offline_efficiency_bps", 3500)) / 100
	var foot := _wrapped("Every real minute simulates one day. Net profits collect in your vault automatically, including up to %d real hours offline (%d%% vault rate)." % [off_hrs, off_pct], 19, UITheme.DIM)
	_content.add_child(foot)


func _plot_art_path(biz_id: String, level: int) -> String:
	var template := str(PLOT_ART.get(biz_id, ""))
	if template.is_empty():
		return HERO_ART
	var tier := "l%d" % clampi(level, 1, 5)
	return template % tier


func _current_tier_name(biz: Dictionary, level: int) -> String:
	var ups: Array = biz.get("upgrades", [])
	if level <= 0:
		return "Starting Footprint"
	var idx := clampi(level - 1, 0, ups.size() - 1)
	return str(ups[idx].get("name", "Stage %d" % level))


func _plot_tile(biz: Dictionary, state: GameState, currency: String, rates: Dictionary) -> Control:
	## HERO ARCHITECTURAL BUSINESS CARD
	## Artwork is the unmistakable star: edge-to-edge painted twilight building
	## melting cleanly into a warm obsidian plinth with integrated Serif identity,
	## 5-stage evolution pips, crisp daily profit, crew badges, and one tactile CTA.
	var biz_id := str(biz.get("id", ""))
	var biz_state: Dictionary = state.run().get("businesses", {}).get(biz_id, {})
	var owned := bool(biz_state.get("owned", false))
	var level := int(biz_state.get("upgrade_level", 0))
	var display_tier := maxi(level, 1)
	var net := 0
	if owned:
		net = game.economy.business_net_for(biz, biz_state, state)
	else:
		var projected := biz_state.duplicate(true)
		projected["owned"] = true
		projected["reputation"] = int(biz.get("base_reputation", 0))
		net = game.economy.business_net_for(biz, projected, state)

	var panel := PanelContainer.new()
	var card_sb := UITheme.toy_card(UITheme.PANEL, UITheme.GOLD if owned else UITheme.BORDER, UITheme.GOLD_PRESS if owned else UITheme.BORDER_LIP, 26, 0, 12)
	panel.add_theme_stylebox_override("panel", card_sb)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.clip_contents = true
	panel.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 0)
	panel.add_child(layout)

	# --- TOP ~68%: FULL-BLEED ARCHITECTURAL DIORAMA SCENE ---
	var compact := get_viewport_rect().size.y <= 1400.0
	var art_h := 390 if compact else 448
	var art := Control.new()
	art.custom_minimum_size = Vector2(0, art_h)
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art.clip_contents = true
	layout.add_child(art)

	var image := _rounded_texture(_art(_plot_art_path(biz_id, display_tier)), 26.0, 0.0)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.modulate = Color.WHITE if owned else Color(0.86, 0.84, 0.88, 0.96)
	art.add_child(image)

	# Warm sunlit cream (#FFFDF8) bottom dissolve into the crisp ivory card plinth!
	var dissolve := TextureRect.new()
	dissolve.texture = _gradient_texture(
		[Color(1.0, 0.992, 0.973, 0.0), Color(1.0, 0.992, 0.973, 0.0), Color(1.0, 0.992, 0.973, 0.72), UITheme.PANEL],
		[0.0, 0.68, 0.88, 1.0]
	)
	dissolve.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dissolve.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dissolve.stretch_mode = TextureRect.STRETCH_SCALE
	dissolve.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(dissolve)

	# Crisp sunlit floating stage pill in top-right sky
	var badge_pad := MarginContainer.new()
	badge_pad.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	badge_pad.add_theme_constant_override("margin_left", 18)
	badge_pad.add_theme_constant_override("margin_right", 18)
	badge_pad.add_theme_constant_override("margin_top", 16)
	badge_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(badge_pad)

	var badge_row := HBoxContainer.new()
	badge_row.alignment = BoxContainer.ALIGNMENT_END
	badge_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_pad.add_child(badge_row)

	var stage_pill := PanelContainer.new()
	stage_pill.add_theme_stylebox_override("panel", UITheme.toy_pill(UITheme.PANEL, UITheme.GOLD if owned else UITheme.BORDER_LIP, 18, 14, 6, 3))
	var sp_row := HBoxContainer.new()
	sp_row.add_theme_constant_override("separation", 8)
	stage_pill.add_child(sp_row)
	if owned:
		var lv_lbl := _label("LV %d" % display_tier, "MonoSmall")
		lv_lbl.add_theme_font_size_override("font_size", 18)
		lv_lbl.add_theme_color_override("font_color", UITheme.GOLD_LIP)
		sp_row.add_child(lv_lbl)
		sp_row.add_child(_growth_pips(display_tier, 5))
	else:
		var avail_lbl := _label("FOR SALE  ·  " + Money.format(int(biz.get("cost_paise", 0)), currency, rates), "MonoSmall")
		avail_lbl.add_theme_font_size_override("font_size", 18)
		avail_lbl.add_theme_color_override("font_color", UITheme.TEXT)
		sp_row.add_child(avail_lbl)
	badge_row.add_child(stage_pill)

	# --- INTEGRATED WARM PLINTH ---
	var fm := MarginContainer.new()
	fm.add_theme_constant_override("margin_left", 22)
	fm.add_theme_constant_override("margin_right", 22)
	fm.add_theme_constant_override("margin_top", 6)
	fm.add_theme_constant_override("margin_bottom", 20)
	layout.add_child(fm)

	var fv := _vbox(12)
	fm.add_child(fv)

	# Row 1: Editorial Building Name + Tier Subtitle + Crew Badges
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	fv.add_child(head)

	var name_col := _vbox(0)
	name_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name_col)

	var bname := _label(str(biz.get("name", biz_id)), "H2")
	bname.add_theme_font_size_override("font_size", 42)
	bname.add_theme_color_override("font_color", UITheme.TEXT)
	name_col.add_child(bname)

	var tier_sub := _label(_current_tier_name(biz, level) if owned else str(biz.get("tagline", "")), "Tiny")
	tier_sub.add_theme_font_size_override("font_size", 19)
	tier_sub.add_theme_color_override("font_color", UITheme.GOLD if owned else UITheme.MUTED)
	tier_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_col.add_child(tier_sub)

	if game.economy.has_career_synergy(state, biz_id):
		var syn_row := HBoxContainer.new()
		name_col.add_child(syn_row)
		syn_row.add_child(_pill_badge("⚡ +20% Career Synergy", UITheme.ACCENT))
	else:
		var syn_hints := {
			"freelance_agency": "Synergy: Creative / Entrepreneurship",
			"retail_store": "Synergy: Service / Business / Finance",
			"software_startup": "Synergy: Tech / Finance / Entrepreneurship",
		}
		if syn_hints.has(biz_id):
			var sh_lbl := _label(str(syn_hints[biz_id]), "Tiny")
			sh_lbl.add_theme_font_size_override("font_size", 15)
			sh_lbl.add_theme_color_override("font_color", UITheme.DIM)
			name_col.add_child(sh_lbl)

	if owned:
		var staff: Array = biz_state.get("employees", [])
		if not staff.is_empty():
			var crew_box := HBoxContainer.new()
			crew_box.add_theme_constant_override("separation", 6)
			crew_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			head.add_child(crew_box)
			for emp_id in staff.slice(0, 3):
				var emp_data: Dictionary = content.employee_by_id.get(str(emp_id), {})
				if not emp_data.is_empty():
					crew_box.add_child(_crew_badge(emp_data, 36))

	# Row 2: Clean Financial Figure + Tactile Enter/Inspect CTA side-by-side!
	var foot_row := HBoxContainer.new()
	foot_row.add_theme_constant_override("separation", 14)
	fv.add_child(foot_row)

	var money_col := _vbox(0)
	money_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	money_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot_row.add_child(money_col)

	var net_label := _label(("+" if owned else "~") + Money.format(net, currency, rates), "H2")
	net_label.add_theme_font_size_override("font_size", 36)
	net_label.add_theme_color_override("font_color", UITheme.ACCENT_LIP if owned else UITheme.TEXT)
	money_col.add_child(net_label)

	var per_lbl := _label("net profit / day" if owned else "projected daily net", "Tiny")
	per_lbl.add_theme_font_size_override("font_size", 17)
	per_lbl.add_theme_color_override("font_color", UITheme.MUTED)
	money_col.add_child(per_lbl)

	var cost_paise := int(biz.get("cost_paise", 0))
	var can_buy := not owned and game.economy.cash(state) >= cost_paise
	var cta_text := str(BUSINESS_ENTER_VERBS.get(biz_id, "Manage  →")) if owned else (("Buy · " + Money.format(cost_paise, currency, rates)) if can_buy else "Inspect  →")
	var cta_var := "PrimaryButton" if owned else ("WorkButton" if can_buy else "SecondaryButton")
	var cta := _button(cta_text, cta_var, 76)
	cta.custom_minimum_size = Vector2(236, 76)
	cta.size_flags_horizontal = Control.SIZE_SHRINK_END
	cta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cta.add_theme_font_size_override("font_size", 22)
	if can_buy:
		cta.pressed.connect(func(): _after_result(game.buy_business(biz_id), "cash"))
	else:
		cta.pressed.connect(_show_business_hq.bind(biz_id))
	foot_row.add_child(cta)

	return panel


func _crew_badge(emp: Dictionary, badge_size: int = 34) -> Control:
	var color := UITheme.ACCENT
	match str(emp.get("icon", "users")):
		"briefcase": color = UITheme.GOLD
		"chart": color = UITheme.BLUE
		"home": color = UITheme.PURPLE
		"spark": color = UITheme.CORAL
	var badge := PanelContainer.new()
	var ring := StyleBoxFlat.new()
	ring.bg_color = UITheme.PANEL
	ring.border_color = color
	ring.set_border_width_all(2)
	ring.set_corner_radius_all(badge_size / 2)
	badge.add_theme_stylebox_override("panel", ring)
	badge.custom_minimum_size = Vector2(badge_size, badge_size)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var initials := ""
	for part in str(emp.get("name", "?")).split(" "):
		if not part.is_empty():
			initials += part.substr(0, 1)
	initials = initials.substr(0, 2).to_upper()
	var label := _label(initials, "Tiny")
	label.add_theme_font_size_override("font_size", 15 if badge_size <= 36 else 18)
	label.add_theme_color_override("font_color", color.darkened(0.35))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(label)
	return badge


func _show_business_hq(biz_id: String) -> void:
	## STEPPING INSIDE YOUR BUILDING — Immersive architectural inspection & upgrades
	var biz: Dictionary = content.business_by_id.get(biz_id, {})
	if biz.is_empty():
		return
	var state: GameState = game.state
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var biz_state: Dictionary = state.run().get("businesses", {}).get(biz_id, {})
	var owned := bool(biz_state.get("owned", false))
	var level := int(biz_state.get("upgrade_level", 0))
	var display_tier := maxi(level, 1)

	var body := _modal_shell(str(biz.get("name", biz_id)), str(biz.get("tagline", "")), 1160)

	# Full-bleed panoramic architectural scene (clean native rounded clipping)
	var hero_art := _clipped_image_box(_plot_art_path(biz_id, display_tier), 320, 22)
	body.add_child(hero_art)

	# Architectural Stage Ribbon (Base owned = Stage 1; ups.size() upgrades -> Stage ups.size()+1)
	var ups_all: Array = biz.get("upgrades", [])
	var current_stage := level + 1
	var total_stages := ups_all.size() + 1
	var stage_row := HBoxContainer.new()
	stage_row.add_theme_constant_override("separation", 10)
	var stage_lbl := _label(("STAGE %d OF %d  ·  %s" % [current_stage, total_stages, _current_tier_name(biz, level).to_upper()]) if owned else "AVAILABLE VENTURE", "Overline")
	stage_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_row.add_child(stage_lbl)
	if owned:
		stage_row.add_child(_growth_pips(current_stage, total_stages))
	body.add_child(stage_row)
	body.add_child(_wrapped(str(biz.get("description", "")), 20, UITheme.MUTED))

	# Cashflow Summary Strip (borderless editorial typography)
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

	var fin_card := _accent_card(UITheme.GOLD, UITheme.PANEL_WARM)
	var fin_v := _vbox(6)
	fin_card.add_child(fin_v)
	var fin_top := HBoxContainer.new()
	fin_v.add_child(fin_top)
	var fv_left := _vbox(2)
	fv_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fin_top.add_child(fv_left)
	fv_left.add_child(_label("DAILY NET PROFIT" if owned else "PROJECTED NET / DAY", "Overline"))
	var net_lbl := _label(Money.format(net, currency, rates), "H1")
	net_lbl.add_theme_font_size_override("font_size", 48)
	net_lbl.add_theme_color_override("font_color", UITheme.GOLD_LIP)
	fv_left.add_child(net_lbl)
	if owned:
		var staff_col := _vbox(4)
		staff_col.size_flags_horizontal = Control.SIZE_SHRINK_END
		staff_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		fin_top.add_child(staff_col)
		var staff: Array = biz_state.get("employees", [])
		var srow := HBoxContainer.new()
		srow.alignment = BoxContainer.ALIGNMENT_END
		srow.add_theme_constant_override("separation", 6)
		staff_col.add_child(srow)
		for emp_id in staff:
			var emp_data: Dictionary = content.employee_by_id.get(str(emp_id), {})
			if not emp_data.is_empty():
				srow.add_child(_crew_badge(emp_data, 38))
		var scount := _label("%d / %d on team" % [staff.size(), int(biz.get("max_employees", 0))], "Tiny")
		scount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		staff_col.add_child(scount)
	fin_v.add_child(_wrapped("Revenue %s  ·  Operating -%s  ·  Wages -%s" % [Money.format(revenue, currency, rates), Money.format(ops, currency, rates), Money.format(wages, currency, rates)], 18, UITheme.MUTED))
	body.add_child(fin_card)

	if not owned:
		body.add_child(_wrapped("Acquiring this venture brings it onto your block immediately and unlocks upgrades and hiring.", 20, UITheme.DIM))
		var acquire := _button("Buy · " + Money.format(int(biz.get("cost_paise", 0)), currency, rates), "WorkButton", 90)
		acquire.disabled = game.economy.cash(state) < int(biz.get("cost_paise", 0))
		acquire.pressed.connect(func():
			var result := game.buy_business(biz_id)
			_after_result(result, "cash")
			if result.get("ok", false):
				_show_business_hq(biz_id)
		)
		body.add_child(acquire)
		return

	body.add_child(_labeled_bar("Reputation", int(biz_state.get("reputation", 0)), 100, UITheme.GOLD))

	# NEXT ARCHITECTURAL EVOLUTION PREVIEW
	var ups: Array = biz.get("upgrades", [])
	if level < ups.size():
		var upgrade: Dictionary = ups[level]
		var next_level := level + 1
		var next_stage := current_stage + 1
		var up_card := _card("PanelSunken")
		var uv := _vbox(12)
		up_card.add_child(uv)
		var up_head := HBoxContainer.new()
		up_head.add_theme_constant_override("separation", 14)
		uv.add_child(up_head)
		up_head.add_child(_art_thumb(_plot_art_path(biz_id, next_level), 192, 128, 16))
		var uinfo := _vbox(3)
		uinfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		uinfo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		up_head.add_child(uinfo)
		uinfo.add_child(_label("NEXT EVOLUTION  ·  STAGE %d" % next_stage, "Overline"))
		var uname := _label(str(upgrade.get("name", "Upgrade")), "SerifSmall")
		uname.add_theme_font_size_override("font_size", 32)
		uinfo.add_child(uname)
		uinfo.add_child(_wrapped(str(upgrade.get("description", "")), 18, UITheme.IVORY))
		uinfo.add_child(_wrapped("+%s/day revenue  ·  +%d reputation" % [Money.format(int(upgrade.get("revenue_bonus_paise_per_day", 0)), currency, rates), int(upgrade.get("reputation_bonus", 0))], 18, UITheme.ACCENT_LIP))

		var up_btn := _button("Expand to Stage %d  ·  %s" % [next_stage, Money.format(int(upgrade.get("cost_paise", 0)), currency, rates)], "GoldButton", 82)
		up_btn.disabled = game.economy.cash(state) < int(upgrade.get("cost_paise", 0))
		up_btn.pressed.connect(func():
			var result := game.upgrade_business(biz_id)
			_after_result(result, "success")
			if result.get("ok", false):
				_show_business_hq(biz_id)
		)
		uv.add_child(up_btn)
		body.add_child(up_card)
	else:
		var max_badge := _accent_card(UITheme.ACCENT, Color("#F0FDF4"))
		max_badge.add_child(_label("Landmark Tier  ·  Fully Evolved Headquarters", "Accent"))
		body.add_child(max_badge)

	# TEAM ROSTER
	body.add_child(_section_header("Your Team", "Hire up to %d specialists to grow daily output." % int(biz.get("max_employees", 3))))
	var team_card := _card("PanelSunken")
	var tv := _vbox(12)
	team_card.add_child(tv)
	var hired: Array = biz_state.get("employees", [])
	var first := true
	for emp_id in hired:
		var emp: Dictionary = content.employee_by_id.get(str(emp_id), {})
		if not first:
			tv.add_child(_hdivider())
		first = false
		tv.add_child(_employee_row(emp, true, biz_id, currency, rates))
	if hired.size() < int(biz.get("max_employees", 0)):
		for emp_id in biz.get("employee_ids", []):
			if hired.has(str(emp_id)):
				continue
			var emp: Dictionary = content.employee_by_id.get(str(emp_id), {})
			if emp.is_empty():
				continue
			if not first:
				tv.add_child(_hdivider())
			first = false
			tv.add_child(_employee_row(emp, false, biz_id, currency, rates))
	body.add_child(team_card)


func _employee_row(emp: Dictionary, hired: bool, biz_id: String, currency: String, rates: Dictionary) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.add_child(_crew_badge(emp, 48))
	var info := _vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(info)
	var ename := _label(str(emp.get("name", "Employee")), "H3")
	ename.add_theme_font_size_override("font_size", 23)
	info.add_child(ename)
	var delta := int(emp.get("revenue_bonus_paise_per_day", 0)) - int(emp.get("wage_paise_per_day", 0))
	info.add_child(_wrapped("Net +%s/day  (rev +%s · wage -%s)" % [Money.format(delta, currency, rates), Money.format(int(emp.get("revenue_bonus_paise_per_day", 0)), currency, rates), Money.format(int(emp.get("wage_paise_per_day", 0)), currency, rates)], 18, UITheme.MUTED))
	if hired:
		var on_lbl := _pill_badge("On Team", UITheme.ACCENT)
		on_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(on_lbl)
	else:
		var hire := _button("Hire · " + Money.format(int(emp.get("hiring_fee_paise", 0)), currency, rates), "SecondaryButton", 68)
		hire.custom_minimum_size = Vector2(178, 68)
		hire.size_flags_horizontal = Control.SIZE_SHRINK_END
		hire.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hire.add_theme_font_size_override("font_size", 18)
		hire.disabled = game.economy.cash(game.state) < int(emp.get("hiring_fee_paise", 0))
		hire.pressed.connect(func():
			var res := game.hire_employee(biz_id, str(emp.get("id", "")))
			_after_result(res, "success")
			if res.get("ok", false):
				_show_business_hq(biz_id)
		)
		h.add_child(hire)
	return h


# ---------------------------------------------------------------------------
# WEALTH & REAL ESTATE TAB — Luxury Property Showcase & Clean Holdings Ledger
# ---------------------------------------------------------------------------

func _build_wealth_tab() -> void:
	var state: GameState = game.state
	var run := state.run()
	var currency := str(state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})

	# 1. NET WORTH STATEMENT (Warm sunlit pastel emerald card)
	var pos := _accent_card(UITheme.ACCENT, Color("#F0FDF4"))
	var pv := _vbox(12)
	pos.add_child(pv)
	var nw_over := _label("TOTAL NET WORTH", "Overline")
	nw_over.add_theme_color_override("font_color", UITheme.ACCENT_LIP)
	pv.add_child(nw_over)
	var nw := _label(Money.format(game.economy.net_worth(state), currency, rates), "H1")
	nw.add_theme_font_size_override("font_size", 60)
	nw.add_theme_color_override("font_color", UITheme.TEXT)
	pv.add_child(nw)
	pv.add_child(_hdivider())

	var ledger_strip := HBoxContainer.new()
	ledger_strip.add_theme_constant_override("separation", 12)
	pv.add_child(ledger_strip)
	ledger_strip.add_child(_metric_column("CASH", Money.format(int(run.get("cash_paise", 0)), currency, rates), UITheme.ACCENT_LIP))
	ledger_strip.add_child(_vdivider())
	ledger_strip.add_child(_metric_column("SAVINGS", Money.format(int(run.get("savings_paise", 0)), currency, rates), UITheme.BLUE_LIP))
	ledger_strip.add_child(_vdivider())
	ledger_strip.add_child(_metric_column("VAULT", Money.format(game.economy.pending(state), currency, rates), UITheme.GOLD_LIP))
	ledger_strip.add_child(_vdivider())
	ledger_strip.add_child(_metric_column("DEBT", Money.format(int(run.get("liabilities_paise", 0)), currency, rates), UITheme.CORAL_LIP))
	_content.add_child(pos)

	# 2. SAVINGS ACCOUNT (Compact, side-by-side actions)
	var sav_card := _card()
	var sv := _vbox(10)
	sav_card.add_child(sv)
	var annual := int(content.balance.get("savings", {}).get("annual_interest_bps", 800))
	var shead := HBoxContainer.new()
	sv.add_child(shead)
	var stitle := _label("Savings Reserve", "H2")
	stitle.add_theme_font_size_override("font_size", 36)
	stitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shead.add_child(stitle)
	shead.add_child(_pill_badge("%.1f%% APY" % (float(annual) / 100.0), UITheme.BLUE))
	sv.add_child(_wrapped("Earn steady daily interest on idle cash while keeping it ready to withdraw anytime.", 20, UITheme.MUTED))
	var sbtns := HBoxContainer.new()
	sbtns.add_theme_constant_override("separation", 8)
	sv.add_child(sbtns)
	var cur_cash_p := int(run.get("cash_paise", 0))
	var dep50 := _button("Deposit 50%", "SecondaryButton", 74)
	dep50.add_theme_font_size_override("font_size", 19)
	dep50.disabled = cur_cash_p < 200
	dep50.pressed.connect(func(): _after_result(game.deposit_savings(cur_cash_p / 2), "cash"))
	sbtns.add_child(dep50)
	var dep := _button("Deposit All", "GhostButton", 74)
	dep.add_theme_font_size_override("font_size", 19)
	dep.disabled = cur_cash_p <= 0
	dep.pressed.connect(func(): _after_result(game.deposit_savings(cur_cash_p), "cash"))
	sbtns.add_child(dep)
	var wd := _button("Withdraw All", "GhostButton", 74)
	wd.add_theme_font_size_override("font_size", 19)
	wd.disabled = int(run.get("savings_paise", 0)) <= 0
	wd.pressed.connect(func(): _after_result(game.withdraw_savings(int(run.get("savings_paise", 0))), "cash"))
	sbtns.add_child(wd)
	_content.add_child(sav_card)

	# 3. REAL ESTATE SHOWCASE (Distinct luxury architectural cards — NO 4-box grids!)
	_content.add_child(_section_header("Real Estate", "Places to own, rent out, and call home."))
	for prop in content.properties:
		_content.add_child(_property_card(prop, state, currency, rates))

	# 4. MONEY TRAIL LINK
	var trail_btn := _button("Inspect Full Money Trail  →", "GhostButton", 76)
	trail_btn.pressed.connect(_show_ledger_modal)
	_content.add_child(trail_btn)


func _property_card(prop: Dictionary, state: GameState, currency: String, rates: Dictionary) -> Control:
	## LUXURY REAL ESTATE CARD — Edge-to-edge painted home illustration,
	## editorial title & story tagline, crisp single-line rental economics.
	var prop_id := str(prop.get("id", ""))
	var owned := bool(state.run().get("properties", {}).get(prop_id, {}).get("owned", false))
	var price := int(prop.get("price_paise", 0))
	var rent := int(prop.get("daily_rent_paise", 0))
	var maint := int(prop.get("daily_maintenance_paise", 0))
	var net := rent - maint

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UITheme.toy_card(UITheme.PANEL, UITheme.GOLD if owned else UITheme.BORDER, UITheme.GOLD_PRESS if owned else UITheme.BORDER_LIP, 26, 0, 12))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.clip_contents = true
	card.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW

	var outer := _vbox(0)
	card.add_child(outer)

	# Full-bleed architectural home scene
	var art_h := 272
	var art := Control.new()
	art.custom_minimum_size = Vector2(0, art_h)
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	art.clip_contents = true
	outer.add_child(art)

	var img := _rounded_texture(_art(str(PROPERTY_ART.get(prop_id, HERO_ART))), 26.0, 0.0)
	img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.add_child(img)

	var dissolve := TextureRect.new()
	dissolve.texture = _gradient_texture(
		[Color(1.0, 0.992, 0.973, 0.0), Color(1.0, 0.992, 0.973, 0.05), Color(1.0, 0.992, 0.973, 0.72), UITheme.PANEL],
		[0.0, 0.56, 0.85, 1.0]
	)
	dissolve.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dissolve.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dissolve.stretch_mode = TextureRect.STRETCH_SCALE
	dissolve.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(dissolve)

	# Floating ownership / value seal in top-right sky
	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	pad.add_theme_constant_override("margin_right", 18)
	pad.add_theme_constant_override("margin_top", 16)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_child(pad)
	var prow := HBoxContainer.new()
	prow.alignment = BoxContainer.ALIGNMENT_END
	pad.add_child(prow)
	prow.add_child(_pill_badge("Owned Residence" if owned else Money.format(price, currency, rates), UITheme.ACCENT if owned else UITheme.GOLD, true))

	# Clean editorial real-estate plinth
	var pm := _plinth_margin()
	outer.add_child(pm)
	var pv := _vbox(10)
	pm.add_child(pv)

	var pname := _label(str(prop.get("name", prop_id)), "H2")
	pname.add_theme_font_size_override("font_size", 40)
	pv.add_child(pname)
	pv.add_child(_wrapped(str(prop.get("description", "")), 20, UITheme.MUTED))

	pv.add_child(_hdivider())

	# Clean typographic income line (replaces 4 ugly boxed KPI tiles!)
	var econ := HBoxContainer.new()
	econ.add_theme_constant_override("separation", 12)
	pv.add_child(econ)
	var net_col := _vbox(0)
	net_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	econ.add_child(net_col)
	var nval := _label("+" + Money.format(net, currency, rates) + " / day", "Mono")
	nval.add_theme_font_size_override("font_size", 28)
	nval.add_theme_color_override("font_color", UITheme.ACCENT if owned else UITheme.GOLD)
	net_col.add_child(nval)
	net_col.add_child(_label("Rent %s  ·  Upkeep -%s" % [Money.format(rent, currency, rates), Money.format(maint, currency, rates)], "Tiny"))

	if not owned:
		var buy := _button("Buy  ·  " + Money.format(price, currency, rates), "PrimaryButton", 74)
		buy.custom_minimum_size = Vector2(226, 74)
		buy.size_flags_horizontal = Control.SIZE_SHRINK_END
		buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		buy.add_theme_font_size_override("font_size", 21)
		buy.disabled = game.economy.cash(state) < price
		buy.pressed.connect(func(): _after_result(game.buy_property(prop_id), "cash"))
		econ.add_child(buy)
	else:
		var val_lbl := _label("Value " + Money.format(price, currency, rates), "MonoSmall")
		val_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		econ.add_child(val_lbl)

	return card


# ---------------------------------------------------------------------------
# PEOPLE TAB — Personal, Warm, Human Relationship Story (Zero CRM Aesthetic)
# ---------------------------------------------------------------------------

func _build_relationships_tab() -> void:
	var rel: Dictionary = game.state.run().get("relationship", {})
	var active := bool(rel.get("active", false))
	var stage_names: Array = content.relationship.get("stage_names", ["Acquaintance", "Friend", "Dating", "Partner"])

	if not active:
		var card := _card("ArtCard")
		var ov := _vbox(0)
		card.add_child(ov)
		ov.add_child(_scene_banner(str(EVENT_ART["unexpected_opportunity"]), 300, "Close to You", "Someone worth knowing.", "A life is more than a balance sheet.", "", 28.0, 0.0))
		var pm := _plinth_margin()
		ov.add_child(pm)
		var pv := _vbox(12)
		pm.add_child(pv)
		pv.add_child(_wrapped("Meeting someone is free. Affection and trust grow through shared time, honest conversations, and showing up.", 21, UITheme.MUTED))
		var meet := _button("Meet Someone New", "PrimaryButton", 88)
		meet.pressed.connect(func(): _after_result(game.relationship_action("meet"), "success"))
		pv.add_child(meet)
		_content.add_child(card)
		_content.add_child(_relationship_journey(0))
		return

	var stage := clampi(int(rel.get("stage", 0)), 0, stage_names.size() - 1)
	var partner_name := str(rel.get("name", "Maya"))
	var affection := int(rel.get("affection", 0))
	var trust := int(rel.get("trust", 0))
	var compat := int(rel.get("compatibility", 0))

	# Intimate Character Story Card
	var card := _card("ArtCard")
	var outer := _vbox(0)
	card.add_child(outer)

	# Atmospheric evening header with cleanly framed warm portrait (ZERO overlapping badges!)
	var hero := Control.new()
	hero.custom_minimum_size = Vector2(0, 290)
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.clip_contents = true
	outer.add_child(hero)

	var bg := _rounded_texture(_art(str(EVENT_ART["unexpected_opportunity"])), 24.0, 0.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.modulate = Color(1.0, 0.96, 0.90, 0.85)
	hero.add_child(bg)

	# Warm sunset readability scrim ONLY over the photo banner so white text pops cleanly
	var grad := TextureRect.new()
	grad.texture = _gradient_texture(
		[Color(0.22, 0.14, 0.24, 0.20), Color(0.18, 0.11, 0.22, 0.48), Color(0.16, 0.10, 0.22, 0.72)],
		[0.0, 0.60, 1.0]
	)
	grad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grad.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grad.stretch_mode = TextureRect.STRETCH_SCALE
	grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero.add_child(grad)

	var hpad := MarginContainer.new()
	hpad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hpad.add_theme_constant_override("margin_left", 24)
	hpad.add_theme_constant_override("margin_right", 24)
	hpad.add_theme_constant_override("margin_top", 24)
	hpad.add_theme_constant_override("margin_bottom", 20)
	hero.add_child(hpad)

	var hrow := HBoxContainer.new()
	hrow.alignment = BoxContainer.ALIGNMENT_CENTER
	hrow.add_theme_constant_override("separation", 20)
	hpad.add_child(hrow)

	hrow.add_child(_portrait_circle(_avatar_for(partner_name), 156, true))

	var info := _vbox(6)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hrow.add_child(info)

	var badge_wrap := HBoxContainer.new()
	info.add_child(badge_wrap)
	badge_wrap.add_child(_pill_badge(str(stage_names[stage]), UITheme.CORAL if stage >= 2 else UITheme.GOLD, true))

	var pname := _label(partner_name, "H1")
	pname.add_theme_font_size_override("font_size", 56)
	pname.add_theme_color_override("font_color", UITheme.ON_COLOR)
	info.add_child(pname)

	var compat_lbl := _label("Compatibility %d / 100" % compat, "Muted")
	compat_lbl.add_theme_color_override("font_color", Color("#FFFBEB"))
	info.add_child(compat_lbl)

	# Body: Living Partner Quote + Affection & Trust Meters + Warm Narrative Moment Actions
	var pm := _plinth_margin()
	outer.add_child(pm)
	var v := _vbox(16)
	pm.add_child(v)

	var p_quote := game.partner_dialogue()
	if not p_quote.is_empty():
		var q_box := _card("PanelSunken")
		q_box.add_child(_wrapped("💬  " + p_quote, 19, UITheme.TEXT))
		v.add_child(q_box)

	v.add_child(_labeled_bar("Affection", affection, 100, UITheme.CORAL))
	v.add_child(_labeled_bar("Trust", trust, 100, UITheme.BLUE))

	var thresholds: Array = content.relationship.get("commit_thresholds", [20, 50, 80])
	if stage < 3:
		var threshold := int(thresholds[mini(stage, thresholds.size() - 1)])
		v.add_child(_wrapped("Next chapter: %s once Affection and Trust both reach %d." % [str(stage_names[stage + 1]), threshold], 19, UITheme.MUTED))
	else:
		v.add_child(_label("Life Partner  ·  Built on time and trust.", "Accent"))

	v.add_child(_hdivider())

	# Human Moment Cards (lock Make It Official until threshold is met!)
	var commit_threshold := int(thresholds[mini(stage, thresholds.size() - 1)]) if stage < 3 else 100
	var commit_met := stage < 3 and affection >= commit_threshold and trust >= commit_threshold
	for action in content.relationship.get("actions", []):
		if str(action.get("id", "")) == "meet":
			continue
		var action_id := str(action.get("id", ""))
		var cost_parts: Array[String] = []
		if int(action.get("cost_paise", 0)) > 0:
			cost_parts.append(_money(int(action.get("cost_paise", 0))))
		if int(action.get("energy_milli", 0)) > 0:
			cost_parts.append(Money.compact_energy(int(action.get("energy_milli", 0))) + " EN")
		var subtitle := str(action.get("description", ""))
		var cost_tag := " · ".join(cost_parts)
		var can_afford := game.economy.cash(game.state) >= int(action.get("cost_paise", 0)) and int(game.state.run().get("energy_milli", 0)) >= int(action.get("energy_milli", 0))
		var is_commit_ready := false
		var btn_var := "ChoiceButton"
		if action_id == "commit":
			if stage >= 3:
				can_afford = false
				cost_tag = "✓ Partner"
				btn_var = "GhostButton"
			elif not commit_met:
				can_afford = false
				cost_tag = "🔒 Needs %d/%d" % [commit_threshold, commit_threshold]
				btn_var = "GhostButton"
			elif can_afford:
				is_commit_ready = true
				btn_var = "PrimaryButton"
		var btn := _rich_button(str(action.get("title", action_id)), subtitle, btn_var, 96, is_commit_ready, cost_tag)
		btn.disabled = not can_afford
		btn.pressed.connect(func(): _after_result(game.relationship_action(action_id), "success"))
		v.add_child(btn)

	v.add_child(_hdivider())
	var is_dating := stage >= 2
	var end_label := ("Break Up with %s" if is_dating else "Part Ways with %s") % partner_name
	var breakup_btn := Button.new()
	breakup_btn.text = end_label
	breakup_btn.theme_type_variation = "GhostButton"
	breakup_btn.custom_minimum_size = Vector2(0, 50)
	breakup_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	breakup_btn.focus_mode = Control.FOCUS_ALL
	breakup_btn.add_theme_font_size_override("font_size", 18)
	breakup_btn.add_theme_color_override("font_color", UITheme.CORAL_LIP)
	breakup_btn.add_theme_color_override("font_hover_color", UITheme.CORAL)
	breakup_btn.add_theme_stylebox_override("normal", UITheme._surface(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 14, 10, 0, 0))
	breakup_btn.add_theme_stylebox_override("hover", UITheme._surface(UITheme.CORAL_TINT, Color(0, 0, 0, 0), 14, 10, 0, 0))
	breakup_btn.add_theme_stylebox_override("pressed", UITheme._surface(UITheme.CORAL_TINT, Color(0, 0, 0, 0), 14, 10, 0, 0))
	_wire_click(breakup_btn)
	breakup_btn.pressed.connect(func():
		_confirm(
			"End Relationship?" if is_dating else "Part Ways?",
			("Break up with %s? This will end your relationship and affect your mood, letting you meet someone new." if is_dating else "Part ways with %s? You'll stay free to meet someone new.") % partner_name,
			"Break Up" if is_dating else "Part Ways",
			func(): _after_result(game.relationship_action("breakup"), "event"),
			true,
			true
		)
	)
	v.add_child(breakup_btn)

	_content.add_child(card)
	_content.add_child(_relationship_journey(stage))


func _relationship_journey(stage: int) -> Control:
	## Connected 3-step horizontal relationship journey (replaces 3 database rows!)
	var card := _card()
	var v := _vbox(12)
	card.add_child(v)
	v.add_child(_label("SHARED JOURNEY", "Overline"))
	var names: Array = content.relationship.get("stage_names", ["Acquaintance", "Friend", "Dating", "Partner"])
	var thresholds: Array = content.relationship.get("commit_thresholds", [20, 50, 80])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	for i in range(1, 4):
		var met := stage >= i
		var node_card := PanelContainer.new()
		node_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg := UITheme.ACCENT_TINT if met else UITheme.PANEL_2
		var bd := UITheme.ACCENT if met else UITheme.BORDER
		node_card.add_theme_stylebox_override("panel", UITheme._pill(bg, bd, 18, 12, 14))
		var nv := _vbox(2)
		node_card.add_child(nv)
		var icon_lbl := _label("✓" if met else "○", "Mono")
		icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon_lbl.add_theme_color_override("font_color", UITheme.ACCENT_LIP if met else UITheme.DIM)
		nv.add_child(icon_lbl)
		var title := _label(str(names[i]), "SerifSmall")
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 24)
		title.add_theme_color_override("font_color", UITheme.TEXT if met else UITheme.MUTED)
		nv.add_child(title)
		var sub := _label("Reached" if met else "%d / %d" % [int(thresholds[i - 1]), int(thresholds[i - 1])], "Tiny")
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.add_theme_font_size_override("font_size", 16)
		sub.add_theme_color_override("font_color", UITheme.ACCENT_LIP if met else UITheme.DIM)
		nv.add_child(sub)
		row.add_child(node_card)
	return card


# ---------------------------------------------------------------------------
# ORIGIN SETUP — Full-Bleed Atmospheric Origin Cards, Clean Footer
# ---------------------------------------------------------------------------

func _show_creation(overwrite_warning: bool) -> void:
	if game.has_save() and overwrite_warning:
		_confirm("Begin a New Life?", "Starting fresh replaces your current local save. Your previous save stays as a backup on this device.", "Start Fresh", func(): _show_creation(false), false, true)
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
	if _fx_layer != null:
		move_child(_fx_layer, get_child_count() - 1)

	var bg := TextureRect.new()
	bg.texture = BACKGROUND
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_creation_layer.add_child(bg)

	var safe := MarginContainer.new()
	safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe.add_theme_constant_override("margin_left", 22)
	safe.add_theme_constant_override("margin_right", 22)
	safe.add_theme_constant_override("margin_top", 22)
	safe.add_theme_constant_override("margin_bottom", 20)
	_creation_layer.add_child(safe)
	_creation_safe = safe

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	safe.add_child(root)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	root.add_child(top)
	var back := _button("← Back", "GhostButton", 68)
	back.custom_minimum_size = Vector2(124, 68)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.add_theme_font_size_override("font_size", 21)
	back.pressed.connect(_close_creation)
	top.add_child(back)
	var head_title := _label("Begin Your Story", "H2")
	head_title.add_theme_font_size_override("font_size", 42)
	head_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(head_title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.scroll_deadzone = 12
	root.add_child(scroll)
	var content_margin := MarginContainer.new()
	content_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_margin.add_theme_constant_override("margin_right", 4)
	scroll.add_child(content_margin)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_theme_constant_override("separation", 16)
	page.child_entered_tree.connect(_make_scrollable)
	content_margin.add_child(page)
	_creation_page = page

	# Name Card
	var name_card := _card()
	var nv := _vbox(8)
	name_card.add_child(nv)
	nv.add_child(_label("YOUR NAME", "Overline"))
	_creation_name_edit = LineEdit.new()
	_creation_name_edit.text = "Alex"
	_creation_name_edit.max_length = 24
	_creation_name_edit.custom_minimum_size = Vector2(0, 82)
	_creation_name_edit.placeholder_text = "Enter a name"
	nv.add_child(_creation_name_edit)
	page.add_child(name_card)

	page.add_child(_section_header("Where You Begin", "Each origin shapes your first act, starting capital, and natural instincts."))
	_background_buttons = {}
	_origin_markers = {}
	for i in self.content.backgrounds.size():
		page.add_child(_origin_card(self.content.backgrounds[i], i))
	_make_scrollable(page)

	# Clean Sticky Footer (fixed text visibility bug!)
	var footer := PanelContainer.new()
	footer.theme_type_variation = "Glass"
	root.add_child(footer)
	var footer_row := HBoxContainer.new()
	footer_row.add_theme_constant_override("separation", 14)
	footer.add_child(footer_row)
	var sel_box := _vbox(2)
	sel_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sel_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	footer_row.add_child(sel_box)
	_creation_selected_label = _label("", "SerifSmall")
	_creation_selected_label.add_theme_font_size_override("font_size", 30)
	sel_box.add_child(_creation_selected_label)
	_creation_selected_cash = _label("", "MonoSmall")
	_creation_selected_cash.add_theme_font_size_override("font_size", 21)
	_creation_selected_cash.add_theme_color_override("font_color", UITheme.GOLD_LIP)
	sel_box.add_child(_creation_selected_cash)
	_creation_begin = _button("Begin Life", "PrimaryButton", 86)
	_creation_begin.custom_minimum_size = Vector2(216, 86)
	_creation_begin.size_flags_horizontal = Control.SIZE_SHRINK_END
	_creation_begin.pressed.connect(_start_new_life)
	footer_row.add_child(_creation_begin)
	_select_background("ordinary")


func _origin_card(background: Dictionary, _index: int) -> Button:
	var bg_id := str(background.get("id", ""))
	var btn := Button.new()
	btn.theme_type_variation = "OriginCard"
	btn.custom_minimum_size = Vector2(0, 344)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.clip_contents = true
	btn.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	btn.pressed.connect(_select_background.bind(bg_id))
	_wire_click(btn)

	var card_v := VBoxContainer.new()
	card_v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_v.add_theme_constant_override("separation", 0)
	btn.add_child(card_v)

	var header := _scene_banner(
		_origin_art_for(bg_id),
		210,
		"",
		str(background.get("name", bg_id)),
		"",
		_format_bg_cash(int(background.get("cash_paise", 0))) + " start",
		24.0,
		0.0
	)
	var mpad := MarginContainer.new()
	mpad.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	mpad.add_theme_constant_override("margin_left", 16)
	mpad.add_theme_constant_override("margin_top", 14)
	var marker := _pill_badge("◆ Selected", UITheme.GOLD_BRIGHT)
	marker.visible = false
	mpad.add_child(marker)
	header.add_child(mpad)
	_origin_markers[bg_id] = marker
	card_v.add_child(header)

	var bm := MarginContainer.new()
	bm.add_theme_constant_override("margin_left", 20)
	bm.add_theme_constant_override("margin_right", 20)
	bm.add_theme_constant_override("margin_top", 10)
	bm.add_theme_constant_override("margin_bottom", 14)
	card_v.add_child(bm)
	var bv := _vbox(4)
	bm.add_child(bv)
	var perk := _label(str(background.get("perk", "")), "MonoSmall")
	perk.add_theme_font_size_override("font_size", 19)
	perk.add_theme_color_override("font_color", UITheme.GOLD)
	bv.add_child(perk)
	bv.add_child(_wrapped(str(background.get("description", "")), 19, UITheme.MUTED))

	_set_mouse_ignore_recursive(card_v)
	_background_buttons[bg_id] = btn
	return btn


func _format_bg_cash(paise: int) -> String:
	var currency := str(game.state.meta().get("currency", "INR")) if game.state != null else "INR"
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	return Money.format(paise, currency, rates)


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
			_creation_selected_cash.text = _format_bg_cash(int(background.get("cash_paise", 0))) + " starting cash"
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


# ---------------------------------------------------------------------------
# MODALS — Moments, Welcome Back, Vitals, Awards, Settings
# ---------------------------------------------------------------------------

func _show_vitals_modal() -> void:
	var run := game.state.run()
	var body := _modal_shell("Vitals & Character", "Attributes shape opportunities, events, and career ceilings.", 780)
	var card := _card("PanelSunken")
	var v := _vbox(14)
	card.add_child(v)
	var attrs := [
		["health", UITheme.CORAL],
		["happiness", UITheme.PURPLE],
		["reputation", UITheme.GOLD],
		["intelligence", UITheme.BLUE],
		["charisma", UITheme.GOLD_BRIGHT],
		["discipline", UITheme.ACCENT],
		["creativity", UITheme.PURPLE],
	]
	for item in attrs:
		v.add_child(_labeled_bar(_pretty(str(item[0])), int(run.get("attributes", {}).get(item[0], 0)), 100, item[1]))
	body.add_child(card)
	var bg: Dictionary = content.background_by_id.get(str(run.get("background_id", "")), {})
	body.add_child(_wrapped("Origin: %s — %s" % [str(bg.get("name", "Unknown")), str(bg.get("perk", ""))], 20, UITheme.MUTED))


func _show_achievements_modal() -> void:
	var unlocked: Array = game.state.run().get("achievements", [])
	var body := _modal_shell("Trophies", "%d of %d earned in this lifetime." % [unlocked.size(), content.achievements.size()], 860)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	body.add_child(grid)
	for def in content.achievements:
		var ach_id := str(def.get("id", ""))
		var earned := unlocked.has(ach_id)
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb := UITheme.toy_card(
			UITheme.PANEL_WARM if earned else UITheme.PANEL_2,
			UITheme.GOLD if earned else UITheme.BORDER,
			UITheme.GOLD_PRESS if earned else UITheme.BORDER_LIP,
			20, 14, 6 if earned else 0
		)
		panel.add_theme_stylebox_override("panel", sb)
		var v := _vbox(6)
		panel.add_child(v)
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 10)
		v.add_child(head)
		var badge := _ach_badge(ach_id, 56)
		badge.modulate = Color.WHITE if earned else Color(1, 1, 1, 0.22)
		head.add_child(badge)
		var tcol := _vbox(1)
		tcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tcol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(tcol)
		var title := _label(str(def.get("title", "Award")), "H3")
		title.add_theme_font_size_override("font_size", 21)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.add_theme_color_override("font_color", UITheme.TEXT if earned else UITheme.DIM)
		tcol.add_child(title)
		var reward_val := int(def.get("reward_paise", 0))
		var status := _label(("Earned" + (" · +" + _money(reward_val) if reward_val > 0 else "")) if earned else "Locked", "Tiny")
		status.add_theme_font_size_override("font_size", 16)
		status.add_theme_color_override("font_color", UITheme.GOLD if earned else UITheme.DIM)
		tcol.add_child(status)
		v.add_child(_wrapped(str(def.get("description", "")), 17, UITheme.MUTED if earned else UITheme.DIM))
		grid.add_child(panel)


func _show_activity_modal() -> void:
	var body := _modal_shell("Life Journal", "Recent turning points, milestones, and choices.", 760)
	var feed: Array = game.state.run().get("feed", [])
	if feed.is_empty():
		body.add_child(_para("Your story is just beginning."))
	else:
		for i in range(feed.size() - 1, maxi(-1, feed.size() - 25), -1):
			var item: Dictionary = feed[i]
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			var dot := _label("●", "Tiny")
			dot.add_theme_color_override("font_color", _feed_color(str(item.get("kind", "action"))))
			row.add_child(dot)
			row.add_child(_wrapped(str(item.get("text", "")), 20, UITheme.IVORY))
			body.add_child(row)


func _show_goals_modal() -> void:
	var views := game.goal_views()
	var body := _modal_shell("Life Chapters", "Daily goals refresh at UTC midnight; weekly goals refresh Monday.", 840)
	for section in [["Daily Focus", "daily"], ["Weekly Milestones", "weekly"]]:
		body.add_child(_label(str(section[0]).to_upper(), "Overline"))
		for goal in views.get(section[1], []):
			var row := _card("PanelSunken")
			var v := _vbox(6)
			row.add_child(v)
			var top := HBoxContainer.new()
			v.add_child(top)
			var title := _label(str(goal.get("title", "Goal")), "SerifSmall")
			title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			top.add_child(title)
			var claimed := bool(goal.get("claimed", false))
			var st := _label("Complete" if claimed else "+" + _money(int(goal.get("reward_paise", 0))), "MonoSmall")
			st.add_theme_color_override("font_color", UITheme.ACCENT if claimed else UITheme.GOLD)
			top.add_child(st)
			v.add_child(_wrapped(str(goal.get("description", "")), 19, UITheme.MUTED))
			v.add_child(_colored_bar(int(goal.get("progress", 0)), int(goal.get("target", 1)), UITheme.ACCENT if claimed else UITheme.GOLD, 8))
			body.add_child(row)


func _show_ledger_modal() -> void:
	var body := _modal_shell("Money Trail", "The last 100 ledger entries, newest first.", 780)
	var ledger: Array = game.state.meta().get("ledger", [])
	if ledger.is_empty():
		body.add_child(_para("No transactions yet."))
		return
	var start := maxi(0, ledger.size() - 100)
	for i in range(ledger.size() - 1, start - 1, -1):
		var entry: Dictionary = ledger[i]
		if i < ledger.size() - 1:
			body.add_child(_hdivider())
		var h := HBoxContainer.new()
		var reason := _wrapped(str(entry.get("reason", "Transaction")), 19, UITheme.IVORY)
		reason.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(reason)
		var amount := int(entry.get("amount_paise", 0))
		var amt := _label(("+" if amount > 0 else "") + _money(amount), "MonoSmall")
		amt.add_theme_color_override("font_color", UITheme.ACCENT if amount > 0 else UITheme.CORAL)
		h.add_child(amt)
		body.add_child(h)


func _show_tutorial() -> void:
	## PLAYABLE 3-CLICK DAY-1 STORY INTRO (Warm morning workspace, fun copy, zero void!)
	if _modal_open:
		return
	_modal_kind = "tutorial"
	var body := _modal_shell("Day 1 · Age 18", "Your first decision sets the tone.", 635, false)
	body.add_child(_clipped_scene_banner("res://assets/business_plots/business_agency_l1.webp", 196, "Chapter One", "Your story begins.", "", "Age 18", 20))
	body.add_child(_wrapped("Morning light hits your desk. Your phone buzzes with two early offers — or you can carve your own path. What's your first move?", 20, UITheme.TEXT))

	var choices := [
		["barista", "Take the Barista Job", "Free espresso, steady daily pay, and early-morning hustle.", "₹700/day"],
		["gig", "Grab the Freelance Gig", "Pull a fast sprint for a picky client and pocket instant cash.", "+₹1,500"],
		["plan", "Study & Map Your Path", "Sharpen your mind and plot a bold career jumpstart.", "Head Start"],
	]
	for ch in choices:
		var cid := str(ch[0])
		var btn := _rich_button(str(ch[1]), str(ch[2]), "ChoiceButton", 90, false, str(ch[3]))
		btn.pressed.connect(func():
			var res: Dictionary = game.resolve_intro_choice(cid)
			_close_modal()
			Sfx.play("cash" if cid == "gig" else "success")
			Sfx.haptic(20)
			_emit_action_deltas()
			_last_unlock_stage = game.get_unlock_stage()
			_refresh_header()
			_refresh_nav()
			_refresh_tab()
			_show_toast(str(res.get("choice_text", "Your story begins!")), "goal")
		)
		body.add_child(btn)


func _show_event(view: Dictionary) -> void:
	## A TURNING POINT IN YOUR LIFE — Full-bleed atmospheric scene + clean story choices
	if _modal_open and _modal_kind == "event":
		return
	_modal_kind = "event"
	_event_opened_msec = Time.get_ticks_msec()
	var body := _modal_shell(str(view.get("title", "A Moment in Life")), "Every choice leaves a mark.", 770, false)
	if _active_modal_panel != null and not bool(game.state.meta().get("reduced_motion", false)):
		_active_modal_panel.pivot_offset = _active_modal_panel.custom_minimum_size * 0.5
		_active_modal_panel.scale = Vector2(0.95, 0.95)
		_active_modal_panel.modulate = Color(1, 1, 1, 0.0)
		var et := create_tween()
		et.set_parallel(true)
		et.tween_property(_active_modal_panel, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		et.tween_property(_active_modal_panel, "modulate", Color.WHITE, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var event_id := str(view.get("id", ""))
	var event_art := str(EVENT_ART.get(event_id, HERO_ART))
	body.add_child(_clipped_scene_banner(event_art, 230, "Turning Point", "", "", "", 20))
	var story := _wrapped(str(view.get("body", "")), 23, UITheme.IVORY)
	body.add_child(story)
	var choices: Array = view.get("choices", [])
	for choice in choices:
		var idx := int(choice.get("index", 0))
		var desc := str(choice.get("description", ""))
		var affects: Array = choice.get("affects", [])
		if not affects.is_empty():
			var tag_strs: Array[String] = []
			for a in affects:
				tag_strs.append(str(a))
			desc += "\nTouches: " + " · ".join(tag_strs)
		var reasons: Array = choice.get("reasons", [])
		if not reasons.is_empty():
			desc += "  ·  Unavailable: " + ", ".join(reasons)
		var available := bool(choice.get("available", false))
		var btn := _rich_button(str(choice.get("text", "Choose")), desc, "ChoiceButton" if available else "GhostButton", 136, false)
		btn.disabled = not available
		btn.pressed.connect(_choose_event.bind(idx))
		body.add_child(btn)


func _choose_event(index: int) -> void:
	var result: Dictionary = game.resolve_event(index)
	if not result.get("ok", false):
		_show_toast(str(result.get("message", "Choice failed.")), "error")
		return
	Sfx.play("event")
	Sfx.haptic(18)
	_emit_action_deltas()
	_refresh_header()
	_show_event_outcome(result)


func _show_event_outcome(result: Dictionary) -> void:
	## Clear, high-impact Consequence Receipt so players FEEL every decision!
	_modal_kind = "event_outcome"
	var body := _modal_shell(str(result.get("event_title", "Outcome")), "Your choice left its mark.", 520, false)
	var chosen_lbl := _label("CHOSE: " + str(result.get("choice_text", "")).to_upper(), "Overline")
	chosen_lbl.add_theme_color_override("font_color", UITheme.GOLD)
	body.add_child(chosen_lbl)

	var desc := str(result.get("choice_desc", result.get("message", "")))
	if not desc.is_empty():
		body.add_child(_wrapped(desc, 22, UITheme.IVORY))

	var deltas: Array = result.get("deltas", [])
	var impact_card := _card("PanelSunken")
	var iv := _vbox(10)
	impact_card.add_child(iv)
	iv.add_child(_label("IMPACT ON YOUR LIFE", "Overline"))
	if deltas.is_empty():
		iv.add_child(_wrapped("No immediate stat change — keep watching your chronicle.", 19, UITheme.MUTED))
	else:
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		iv.add_child(flow)
		for d in deltas:
			var pos := bool(d.get("positive", true))
			var kind := str(d.get("kind", "attr"))
			var col := UITheme.ACCENT if pos else UITheme.CORAL
			if kind == "delayed":
				col = UITheme.GOLD
			flow.add_child(_pill_badge(str(d.get("label", "")), col))
	body.add_child(impact_card)

	var cont := _button("Continue", "PrimaryButton", 86)
	cont.pressed.connect(func():
		_close_modal()
		if _shell_root != null and _shell_root.visible:
			_refresh_header()
			_refresh_tab()
	)
	body.add_child(cont)


func _show_offline(payload: Dictionary) -> void:
	## WELCOME BACK — Warm celebratory summary, clean editorial receipt (NO 6 KPI boxes!)
	var summary: Dictionary = payload.get("summary", {})
	if summary.is_empty():
		return
	_modal_kind = "offline"
	var currency := str(game.state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var elapsed_sec := int(summary.get("elapsed_real_seconds", 0))
	var hrs := elapsed_sec / 3600
	var mins := (elapsed_sec % 3600) / 60
	var away_badge := ("%dh %dm" % [hrs, mins]) if hrs > 0 else ("%dm" % maxi(1, mins))
	if bool(summary.get("capped", false)):
		away_badge += " (capped)"
	var body := _modal_shell("Welcome Back", "Your vault filled up while you were away.", 820)

	body.add_child(_clipped_scene_banner("res://assets/illustrations/events/event_celebration.webp", 180, "While You Were Away", "", "", away_badge, 20))

	var pending_paise := int(payload.get("pending_paise", 0))
	var large := _label("+" + Money.format(pending_paise, currency, rates), "H1")
	large.add_theme_font_size_override("font_size", 64)
	large.add_theme_color_override("font_color", UITheme.GOLD_LIP)
	body.add_child(large)
	body.add_child(_label("Ready to collect from your vault (0 days aged)", "Muted"))

	# Clean editorial receipt card
	var receipt := _card("PanelSunken")
	var rv := _vbox(10)
	receipt.add_child(rv)
	var rows: Array = []
	var stipend_paise := int(summary.get("offline_stipend_paise", 0))
	if stipend_paise > 0:
		var slabel := str(summary.get("offline_stipend_label", "Auto-Shift Stipend"))
		rows.append([slabel, "+" + Money.format(stipend_paise, currency, rates), UITheme.ACCENT_LIP])
	var biz_rev := int(summary.get("business_revenue_paise", 0))
	if biz_rev > 0:
		rows.append(["Business Revenue", "+" + Money.format(biz_rev, currency, rates), UITheme.ACCENT_LIP])
		rows.append(["Operating Costs", "-" + Money.format(int(summary.get("business_operating_paise", 0)), currency, rates), UITheme.CORAL_LIP])
		rows.append(["Team Wages", "-" + Money.format(int(summary.get("wages_paise", 0)), currency, rates), UITheme.CORAL_LIP])
	var prop_net := int(summary.get("property_rent_paise", 0)) - int(summary.get("property_maintenance_paise", 0))
	if prop_net != 0:
		rows.append(["Property Net", Money.format(prop_net, currency, rates), UITheme.GOLD_LIP])
	var sav_int := int(summary.get("savings_interest_paise", 0))
	if sav_int > 0:
		rows.append(["Savings Interest", "+" + Money.format(sav_int, currency, rates), UITheme.BLUE_LIP])
	rows.append(["Energy Restored", "+" + Money.compact_energy(int(summary.get("energy_gained_milli", 0))) + " EN", UITheme.ACCENT_LIP])
	for i in rows.size():
		if i > 0:
			rv.add_child(_hdivider())
		var line := HBoxContainer.new()
		var k := _label(str(rows[i][0]), "Muted")
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(k)
		var val := _label(str(rows[i][1]), "MonoSmall")
		val.add_theme_color_override("font_color", rows[i][2])
		line.add_child(val)
		rv.add_child(line)
	body.add_child(receipt)

	var cap_hours := int(summary.get("offline_cap_hours", int(content.balance.get("offline_cap_hours", 6))))
	var eff_pct := int(summary.get("offline_efficiency_pct", int(content.balance.get("offline_efficiency_bps", 3500)) / 100))
	if bool(summary.get("capped", false)):
		body.add_child(_wrapped("Offline vault caps at %d real hours (%d%% rate)." % [cap_hours, eff_pct], 18, UITheme.MUTED))
	if bool(summary.get("clock_anomaly", false)):
		body.add_child(_wrapped("Device clock moved backwards; no offline progress granted.", 18, UITheme.CORAL))
	for note in summary.get("delayed_notes", []):
		body.add_child(_wrapped("• " + str(note), 19, UITheme.MUTED))

	var collect := _button("Collect " + Money.format(pending_paise, currency, rates), "PrimaryButton", 90)
	collect.disabled = pending_paise <= 0
	collect.pressed.connect(func():
		var res := game.collect_pending()
		_after_result(res, "cash")
		_close_modal()
		_show_pending_event_if_any()
	)
	body.add_child(collect)
	var later := _button("Leave in Vault", "GhostButton", 70)
	later.pressed.connect(func():
		_close_modal()
		_show_pending_event_if_any()
	)
	body.add_child(later)
	_pending_offline = {}


func _open_settings() -> void:
	if not game.has_active_session():
		return
	_modal_kind = "settings"
	var body := _modal_shell("Settings", "Offline-first & saved locally on your device.", 820)

	# Clear Auto-Save reassurance card
	var autosave_card := _accent_card(UITheme.ACCENT, Color("#F0FDF4"))
	var av := _vbox(4)
	autosave_card.add_child(av)
	var ahead := HBoxContainer.new()
	ahead.add_theme_constant_override("separation", 8)
	av.add_child(ahead)
	var adot := _label("●", "Tiny")
	adot.add_theme_color_override("font_color", UITheme.ACCENT)
	ahead.add_child(adot)
	var atitle := _label("AUTO-SAVE ACTIVE", "Overline")
	atitle.add_theme_color_override("font_color", UITheme.ACCENT)
	ahead.add_child(atitle)
	av.add_child(_wrapped("Progress saves automatically after every action, every 15 seconds, and whenever you pause or leave the app.", 18, UITheme.IVORY))
	body.add_child(autosave_card)

	var help_btn := _button("How to Play & Guide", "SecondaryButton", 74)
	help_btn.pressed.connect(_show_help_modal)
	body.add_child(help_btn)

	body.add_child(_label("DISPLAY CURRENCY", "Overline"))
	var currency_row := HBoxContainer.new()
	currency_row.add_theme_constant_override("separation", 8)
	body.add_child(currency_row)
	var current_currency := str(game.state.meta().get("currency", "INR"))
	for currency in ["INR", "USD", "EUR"]:
		var btn := _button(currency, "PrimaryButton" if current_currency == currency else "SecondaryButton", 68)
		btn.add_theme_font_size_override("font_size", 20)
		btn.pressed.connect(func():
			game.set_setting("currency", currency)
			_open_settings()
		)
		currency_row.add_child(btn)
	body.add_child(_toggle_row("Sound Effects", "sound", bool(game.state.meta().get("sound", true))))
	body.add_child(_toggle_row("Ambient Music", "music", bool(game.state.meta().get("music", true))))
	body.add_child(_toggle_row("Haptic Feedback", "haptics", bool(game.state.meta().get("haptics", true))))
	body.add_child(_toggle_row("Reduced Motion", "reduced_motion", bool(game.state.meta().get("reduced_motion", false))))
	var save_btn := _button("Manual Save Backup Now", "GhostButton", 68)
	save_btn.pressed.connect(func():
		if game.save_now():
			_show_toast("Progress saved locally.", "success")
	)
	body.add_child(save_btn)

	body.add_child(_hdivider())
	var retire_btn := _button("Retire & Score Legacy", "GoldButton", 74)
	retire_btn.pressed.connect(func():
		_confirm("Retire & Score Your Legacy?", "End this life on your own terms and receive your final Legacy Grade (S–F).", "Retire Now", func():
			game.retire_now()
		, false, true)
	)
	body.add_child(retire_btn)
	var new_btn := _button("Begin a New Life", "SecondaryButton", 74)
	new_btn.pressed.connect(func():
		_close_modal()
		_show_creation(true)
	)
	body.add_child(new_btn)
	var reset_btn := _button("Reset All Local Progress", "DangerButton", 74)
	reset_btn.pressed.connect(_confirm_reset)
	body.add_child(reset_btn)
	var about := _button("About, Credits & Licenses", "GhostButton", 68)
	about.pressed.connect(_show_about)
	body.add_child(about)


func _show_help_modal() -> void:
	_modal_kind = "help"
	var body := _modal_shell("How to Play", "Master your energy, career, and empire.", 860)
	var guide := [
		["01", "Follow Your Next Goal", "Your Life screen always shows your Rank (1–6) and Next Goal bar — follow it from your first shift to owning the whole block."],
		["02", "The + DAY Lever & Streaks", "Tap + DAY in the center of the bottom bar to sleep (+65% Energy), advance 1 day, earn passive income, and roll life events. Staying active builds a Streak (+5%/day pay, up to +25%)."],
		["03", "Real Stakes & Game Over", "Health, Mood, and unpaid daily bills matter! Don't let Health hit 0 or Debt pile up, or your run can end in Collapse or Bankruptcy — culminating in your Legacy Grade (S–F)."],
		["04", "Career & Empire", "Open Career Tracks to climb roles (1-tap Study for your next promotion). Open Empire to buy Your Block businesses, hire teams, and invest in Properties & Bank."],
		["05", "Automatic Local Save", "Progress auto-saves after every action, every 15 seconds, and whenever you pause or leave the app."],
	]
	for item in guide:
		var row := _card("PanelSunken")
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		row.add_child(h)
		var num := _label(item[0], "H2")
		num.add_theme_font_size_override("font_size", 36)
		num.add_theme_color_override("font_color", UITheme.GOLD)
		num.custom_minimum_size = Vector2(52, 0)
		h.add_child(num)
		var v := _vbox(3)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(v)
		v.add_child(_label(item[1], "H3"))
		v.add_child(_wrapped(item[2], 19, UITheme.MUTED))
		body.add_child(row)


func _toggle_row(label_text: String, key: String, value: bool) -> Control:
	var panel := _card("PanelSunken")
	var h := HBoxContainer.new()
	panel.add_child(h)
	var label := _label(label_text, "Muted")
	label.add_theme_color_override("font_color", UITheme.IVORY)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(label)
	var btn := _button("On" if value else "Off", "PrimaryButton" if value else "GhostButton", 58)
	btn.custom_minimum_size = Vector2(116, 58)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	btn.add_theme_font_size_override("font_size", 19)
	btn.pressed.connect(func():
		game.set_setting(key, not value)
		_open_settings()
	)
	h.add_child(btn)
	return panel


func _confirm_reset() -> void:
	_confirm("Reset Everything?", "This permanently deletes your local save and backups on this device.", "Delete Save", func():
		if game.reset_all_progress():
			_show_toast("Local progress deleted.", "warning")
			_close_modal()
			_show_title()
		else:
			_show_toast("Could not delete all save files.", "error")
	, true, true)


func _confirm(title: String, body_text: String, confirm_text: String, on_confirm: Callable, danger: bool = false, allow_close: bool = true) -> void:
	var body := _modal_shell(title, "Please confirm before continuing.", 340, allow_close)
	body.add_child(_wrapped(body_text, 22, UITheme.IVORY))
	var confirm := _button(confirm_text, "DangerButton" if danger else "PrimaryButton", 86)
	confirm.pressed.connect(func():
		_close_modal()
		on_confirm.call()
	)
	body.add_child(confirm)


func _show_about() -> void:
	_modal_kind = "about"
	var body := _modal_shell("About LIFE.EXE", "Your life. Your empire. Your legacy.", 760)
	body.add_child(_para("LIFE.EXE is an offline-first life and empire simulation built with Godot 4.7.2 and GDScript. No accounts, no tracking, no ads."))
	body.add_child(_label("ART & LICENSES", "Overline"))
	body.add_child(_para("Typography: Space Grotesk, Instrument Serif, and IBM Plex Mono (SIL OFL 1.1). Architectural business evolutions, editorial portraits, audio, and UI icons are original work; environmental reference scenes use curated CC0 / PDM / CC-BY imagery harmonized into the game's twilight gouache style. Full provenance is recorded in docs/ASSET_REGISTER.csv and assets/ASSETS.md."))
	body.add_child(_label("BUILD", "Overline"))
	body.add_child(_para("Version 0.1.0 · Godot 4.7.2 · Local Schema v1."))


func _modal_shell(title_text: String, subtitle: String = "", content_height: int = 760, allow_close: bool = true) -> VBoxContainer:
	_clear(_overlay_layer)
	_modal_prev_focus = get_viewport().gui_get_focus_owner()
	if _shell_root != null:
		_shell_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
		_shell_root.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	_overlay_layer.visible = true
	_overlay_layer.mouse_filter = Control.MOUSE_FILTER_STOP

	var dim := ColorRect.new()
	dim.color = Color(0.12, 0.10, 0.18, 0.54)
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
	var vp_w := int(get_viewport_rect().size.x)
	panel.custom_minimum_size = Vector2(mini(668, vp_w - safe_l - safe_r), 0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(panel)
	_active_modal_panel = panel

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 14)
	panel.add_child(outer)

	var header := _vbox(2)
	outer.add_child(header)
	var htitle := _label(title_text, "H2")
	htitle.add_theme_font_size_override("font_size", 46)
	htitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_child(htitle)
	if not subtitle.is_empty():
		header.add_child(_wrapped(subtitle, 20, UITheme.MUTED))

	var scroll := ScrollContainer.new()
	var max_scroll := maxi(320, int(get_viewport_rect().size.y) - safe_t - safe_b - 310)
	content_height = mini(content_height, max_scroll)
	scroll.custom_minimum_size = Vector2(mini(620, vp_w - safe_l - safe_r - 48), content_height)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.scroll_deadzone = 12
	outer.add_child(scroll)
	_active_modal_scroll = scroll

	var content_box := VBoxContainer.new()
	content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_box.add_theme_constant_override("separation", 14)
	content_box.child_entered_tree.connect(_make_scrollable)
	scroll.add_child(content_box)
	_active_modal_content = content_box
	call_deferred("_make_scrollable", content_box)

	if allow_close:
		var close := _button("Close", "GhostButton", 74)
		close.pressed.connect(_close_modal)
		outer.add_child(close)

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


# ---------------------------------------------------------------------------
# TOASTS & ACHIEVEMENT BANNERS
# ---------------------------------------------------------------------------

func _show_achievement(def: Dictionary) -> void:
	if def.is_empty():
		return
	var currency := str(game.state.meta().get("currency", "INR"))
	var rates: Dictionary = content.balance.get("currency", {}).get("rates_to_inr", {})
	var panel := PanelContainer.new()
	panel.theme_type_variation = "PanelGold"
	panel.custom_minimum_size = Vector2(580, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	panel.add_child(h)
	h.add_child(_ach_badge(str(def.get("id", "")), 56))
	var v := _vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(_label("TROPHY UNLOCKED", "Overline"))
	v.add_child(_label(str(def.get("title", "Achievement")), "SerifSmall"))
	var reward := int(def.get("reward_paise", 0))
	if reward > 0:
		v.add_child(_label("+" + Money.format(reward, currency, rates), "MonoSmall"))
	_toast_box.add_child(panel)
	Sfx.play("success")
	_animate_toast(panel, 3.2)


func _show_toast(text: String, kind: String) -> void:
	if _toast_box == null or text.strip_edges().is_empty():
		return
	for existing in _toast_box.get_children():
		if str(existing.get_meta("toast_text", "")) == text:
			return
	var panel := PanelContainer.new()
	panel.set_meta("toast_text", text)
	panel.theme_type_variation = "Toast"
	panel.custom_minimum_size = Vector2(560, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	panel.add_child(h)
	var dot := _label("●", "Tiny")
	dot.add_theme_color_override("font_color", _toast_color(kind))
	h.add_child(dot)
	h.add_child(_wrapped(text, 20, UITheme.IVORY))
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
		"error": return UITheme.CORAL
		"warning", "achievement", "goal": return UITheme.GOLD
		"event": return UITheme.PURPLE
		_: return UITheme.ACCENT


# ---------------------------------------------------------------------------
# SHARED GAME-DESIGNED COMPONENTS
# ---------------------------------------------------------------------------

func _art(path: String) -> Texture2D:
	if not _art_cache.has(path):
		_art_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _art_cache[path]


func _rounded_texture(texture: Texture2D, radius_top: float = 24.0, radius_bottom: float = 24.0) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = texture
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = _rounded_shader
	mat.set_shader_parameter("radius_top", radius_top)
	mat.set_shader_parameter("radius_bottom", radius_bottom)
	mat.set_shader_parameter("rect_size", Vector2(640, 320))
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
	tex.width = 32
	tex.height = 256
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	return tex


func _scene_banner(path: String, height: int, overline: String = "", title: String = "", detail: String = "", badge: String = "", radius_top: float = 24.0, radius_bottom: float = 0.0) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, height)
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.clip_contents = true

	var tex := _art(path)
	if tex != null:
		var image := _rounded_texture(tex, radius_top, radius_bottom)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.add_child(image)

	# Soft dark readability scrim ONLY over photo/illustration banners where white text sits on artwork
	var grad := TextureRect.new()
	grad.texture = _gradient_texture(
		[Color(0.08, 0.06, 0.14, 0.08), Color(0.08, 0.06, 0.14, 0.34), Color(0.08, 0.06, 0.14, 0.82)],
		[0.0, 0.48, 1.0]
	)
	grad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grad.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grad.stretch_mode = TextureRect.STRETCH_SCALE
	grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(grad)

	if not badge.is_empty():
		var bm := MarginContainer.new()
		bm.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		bm.add_theme_constant_override("margin_right", 18)
		bm.add_theme_constant_override("margin_top", 16)
		bm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(bm)
		var brow := HBoxContainer.new()
		brow.alignment = BoxContainer.ALIGNMENT_END
		brow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bm.add_child(brow)
		brow.add_child(_pill_badge(badge, UITheme.GOLD, true))

	if not title.is_empty() or not overline.is_empty() or not detail.is_empty():
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 22)
		margin.add_theme_constant_override("margin_right", 22)
		margin.add_theme_constant_override("margin_bottom", 14)
		margin.add_theme_constant_override("margin_top", 16)
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(margin)
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_END
		v.add_theme_constant_override("separation", 2)
		margin.add_child(v)
		if not overline.is_empty():
			var over := _label(overline.to_upper(), "Overline")
			over.add_theme_color_override("font_color", UITheme.GOLD_BRIGHT)
			v.add_child(over)
		if not title.is_empty():
			var heading := _label(title, "H2")
			heading.add_theme_font_size_override("font_size", 42)
			heading.add_theme_color_override("font_color", UITheme.ON_COLOR)
			heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(heading)
		if not detail.is_empty():
			v.add_child(_wrapped(detail, 20, Color("#FFFBEB")))
		_set_mouse_ignore_recursive(v)
	return holder


func _portrait_circle(path: String, diameter: int, sticker_border: bool = false) -> Control:
	var frame := PanelContainer.new()
	var ring := StyleBoxFlat.new()
	ring.bg_color = UITheme.PANEL
	ring.border_color = UITheme.PANEL if sticker_border else UITheme.GOLD
	ring.set_border_width_all(4 if sticker_border else 3)
	ring.set_corner_radius_all(diameter / 2)
	ring.set_content_margin_all(4)
	ring.shadow_color = UITheme.SHADOW_WARM
	ring.shadow_size = 8
	ring.shadow_offset = Vector2(0, 3)
	ring.anti_aliasing = true
	frame.add_theme_stylebox_override("panel", ring)
	frame.custom_minimum_size = Vector2(diameter, diameter)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var inner_d := float(diameter - 8)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(inner_d, inner_d)
	holder.clip_contents = true
	var tex := _art(path)
	if tex != null:
		var tr := _rounded_texture(tex, inner_d * 0.5, inner_d * 0.5)
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.add_child(tr)
	frame.add_child(holder)
	return frame


func _clipped_image_box(path: String, height: int, radius: int = 20) -> Control:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UITheme._surface(UITheme.PANEL, Color(0, 0, 0, 0), radius, 0, 0, 0))
	frame.custom_minimum_size = Vector2(0, height)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.clip_contents = true
	frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var tr := TextureRect.new()
	tr.texture = _art(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(tr)
	return frame


func _clipped_scene_banner(path: String, height: int, overline: String = "", title: String = "", detail: String = "", badge: String = "", radius: int = 20) -> Control:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UITheme._surface(UITheme.PANEL, Color(0, 0, 0, 0), radius, 0, 0, 0))
	frame.custom_minimum_size = Vector2(0, height)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.clip_contents = true
	frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	frame.add_child(_scene_banner(path, height, overline, title, detail, badge, 0.0, 0.0))
	return frame


func _art_thumb(path: String, width: int, height: int, radius: float = 16.0) -> Control:
	var frame := PanelContainer.new()
	var r := mini(int(radius), mini(width, height) / 2 - 1)
	frame.add_theme_stylebox_override("panel", UITheme._surface(UITheme.PANEL, Color(0, 0, 0, 0), r, 0, 0, 0))
	frame.custom_minimum_size = Vector2(width, height)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.clip_contents = true
	frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var tr := TextureRect.new()
	tr.texture = _art(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(tr)
	return frame


func _ach_badge(ach_id: String, badge_size: int) -> Control:
	var path := str(ACHIEVEMENT_ART.get(ach_id, ""))
	if path.is_empty():
		return _tinted_medallion("spark", UITheme.GOLD, badge_size)
	return _art_thumb(path, badge_size, badge_size, float(badge_size) * 0.5)


func _tinted_medallion(icon_name: String, color: Color, med_size: int = 42) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UITheme._surface(Color(color.r, color.g, color.b, 0.16), Color(0, 0, 0, 0), int(med_size * 0.42), 0, 0, 0))
	p.custom_minimum_size = Vector2(med_size, med_size)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var c := CenterContainer.new()
	p.add_child(c)
	var ic := _icon(icon_name, int(med_size * 0.54))
	ic.modulate = color
	c.add_child(ic)
	return p


func _pill_badge(text: String, color: Color, on_art: bool = false) -> PanelContainer:
	var p := PanelContainer.new()
	var bg := UITheme.PANEL if on_art else color.lightened(0.84)
	var sb := UITheme.toy_pill(bg, color, 16, 13, 6, 3) if on_art else UITheme._pill(bg, color, 16, 13, 6)
	p.add_theme_stylebox_override("panel", sb)
	var lbl := _label(text, "MonoSmall")
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", color.darkened(0.32))
	p.add_child(lbl)
	return p


func _accent_card(accent_color: Color, bg_color: Color) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = accent_color
	sb.border_width_left = 4
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 5
	sb.set_corner_radius_all(24)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	sb.shadow_color = UITheme.SHADOW_WARM
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 5)
	sb.anti_aliasing = true
	p.add_theme_stylebox_override("panel", sb)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return p


func _plinth_margin() -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 22)
	m.add_theme_constant_override("margin_right", 22)
	m.add_theme_constant_override("margin_top", 12)
	m.add_theme_constant_override("margin_bottom", 20)
	return m


func _metric_column(k: String, val: String, color: Color) -> VBoxContainer:
	var v := _vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var kl := _label(k, "Tiny")
	kl.add_theme_font_size_override("font_size", 15)
	kl.add_theme_color_override("font_color", UITheme.DIM)
	v.add_child(kl)
	var vl := _label(val, "MonoSmall")
	vl.add_theme_font_size_override("font_size", 22)
	vl.add_theme_color_override("font_color", color)
	v.add_child(vl)
	return v


func _mini_meter(name_text: String, value: int, color: Color) -> VBoxContainer:
	var v := _vbox(6)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h := HBoxContainer.new()
	v.add_child(h)
	var nl := _label(name_text, "Tiny")
	nl.add_theme_font_size_override("font_size", 17)
	nl.add_theme_color_override("font_color", UITheme.TEXT)
	nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(nl)
	var vl := _label(str(value), "MonoSmall")
	vl.add_theme_font_size_override("font_size", 18)
	vl.add_theme_color_override("font_color", color.darkened(0.22))
	h.add_child(vl)
	v.add_child(_colored_bar(value, 100, color, 14))
	return v


func _colored_bar(value: int, max_value: int, color: Color, height: int = 14) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = max(1, max_value)
	bar.value = clampi(value, 0, max(1, max_value))
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_theme_stylebox_override("background", UITheme.candy_track())
	bar.add_theme_stylebox_override("fill", UITheme.candy_fill(color))
	return bar


func _labeled_bar(label_text: String, value: int, max_value: int, color: Color) -> Control:
	var v := _vbox(6)
	var h := HBoxContainer.new()
	var kl := _label(label_text, "Muted")
	kl.add_theme_font_size_override("font_size", 20)
	kl.add_theme_color_override("font_color", UITheme.TEXT)
	kl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(kl)
	var val := _label("%d / %d" % [value, max_value], "MonoSmall")
	val.add_theme_color_override("font_color", color.darkened(0.22))
	h.add_child(val)
	v.add_child(h)
	v.add_child(_colored_bar(value, max_value, color, 14))
	return v


func _growth_pips(current: int, total: int) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for i in total:
		var pip := _label("●", "Tiny")
		pip.add_theme_font_size_override("font_size", 16)
		pip.add_theme_color_override("font_color", UITheme.GOLD if i < current else UITheme.BORDER_LIP)
		row.add_child(pip)
	return row


func _section_header(title: String, subtitle: String = "") -> VBoxContainer:
	var v := _vbox(2)
	var t := _label(title, "H2")
	t.add_theme_font_size_override("font_size", 36)
	v.add_child(t)
	if not subtitle.is_empty():
		v.add_child(_wrapped(subtitle, 19, UITheme.MUTED))
	return v


func _link_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.theme_type_variation = "GhostButton"
	btn.custom_minimum_size = Vector2(0, 46)
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", UITheme.GOLD_LIP)
	btn.add_theme_color_override("font_hover_color", UITheme.ACCENT_DARK)
	btn.add_theme_stylebox_override("normal", UITheme._pill(UITheme.GOLD_TINT, UITheme.GOLD, 16, 14, 6))
	btn.add_theme_stylebox_override("hover", UITheme._pill(UITheme.GOLD_BRIGHT, UITheme.GOLD_LIP, 16, 14, 6))
	btn.add_theme_stylebox_override("pressed", UITheme._pill(UITheme.GOLD, UITheme.GOLD_LIP, 16, 14, 6))
	_wire_click(btn)
	return btn


func _hdivider() -> ColorRect:
	var d := ColorRect.new()
	d.color = UITheme.HAIRLINE
	d.custom_minimum_size = Vector2(0, 1)
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return d


func _vdivider() -> ColorRect:
	var d := ColorRect.new()
	d.color = UITheme.HAIRLINE
	d.custom_minimum_size = Vector2(1, 34)
	d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return d


func _avatar_for(name_str: String) -> String:
	var names: Array = content.relationship.get("names", [])
	var idx := names.find(name_str)
	if idx < 0:
		idx = abs(name_str.hash()) % AVATAR_ART.size()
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


func _rich_button(title: String, description: String, variation: String = "ChoiceButton", min_height: int = 98, dark_ink: bool = false, right_tag: String = "") -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.theme_type_variation = variation
	btn.custom_minimum_size = Vector2(0, maxi(min_height, 94))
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
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 3)
	margin.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	v.add_child(head)
	var title_label := _label(title, "H3")
	title_label.add_theme_font_size_override("font_size", 24)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if dark_ink:
		title_label.add_theme_color_override("font_color", UITheme.ACCENT_DARK)
	head.add_child(title_label)
	if not right_tag.is_empty():
		var tag := _label(right_tag, "MonoSmall")
		tag.add_theme_font_size_override("font_size", 18)
		tag.add_theme_color_override("font_color", Color("#3B2B10") if dark_ink else UITheme.GOLD_LIP)
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(tag)
	if not description.is_empty():
		v.add_child(_wrapped(description, 19, Color("#3B2B10") if dark_ink else UITheme.MUTED))
	_set_mouse_ignore_recursive(margin)
	return btn


func _wrapped(text: String, font_size: int = 21, color: Color = UITheme.MUTED, centered: bool = false) -> RichTextLabel:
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


func _button(text: String, variation: String = "", min_height: int = 84) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.theme_type_variation = variation if not variation.is_empty() else "SecondaryButton"
	btn.custom_minimum_size = Vector2(0, maxi(min_height, 64))
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_ALL
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.button_down.connect(func():
		btn.pivot_offset = btn.size * 0.5
		btn.scale = Vector2(0.982, 0.982)
	)
	btn.button_up.connect(func(): btn.scale = Vector2.ONE)
	btn.mouse_exited.connect(func(): btn.scale = Vector2.ONE)
	_wire_click(btn)
	return btn


func _card(variation: String = "Card") -> PanelContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = variation
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if variation == "ArtCard":
		panel.clip_contents = true
		panel.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	return panel


func _vbox(separation: int = 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v


func _bar(value: int, max_value: int, variation: String = "", height: int = 10) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = max(1, max_value)
	bar.value = clampi(value, 0, max(1, max_value))
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	if not variation.is_empty():
		bar.theme_type_variation = variation
	return bar


func _icon(icon_name: String, icon_size: int) -> TextureRect:
	var path := str(ICON_PATHS.get(icon_name, ICON_PATHS["spark"]))
	var rect := TextureRect.new()
	if ResourceLoader.exists(path):
		rect.texture = load(path)
	rect.custom_minimum_size = Vector2(icon_size, icon_size)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _para(text: String) -> RichTextLabel:
	return _wrapped(text, 20, UITheme.MUTED)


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


func _make_scrollable(node: Node) -> void:
	## Ensures touch drags inside any ScrollContainer pass cleanly to the ScrollContainer
	## while Buttons and LineEdits still receive taps cleanly (via scroll_deadzone).
	if node is BaseButton or node is LineEdit:
		node.mouse_filter = Control.MOUSE_FILTER_PASS
		return
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_make_scrollable(child)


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
		if not p.is_empty():
			out.append(p.substr(0, 1).to_upper() + p.substr(1))
	return " ".join(out)


func _feed_color(kind: String) -> Color:
	match kind:
		"achievement", "goal": return UITheme.GOLD
		"event", "warning", "error": return UITheme.CORAL
		"wealth", "business", "career": return UITheme.ACCENT
		_: return UITheme.BLUE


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
		return
	_show_pending_event_if_any()


func _capture_hud_snapshot() -> void:
	if game == null or game.state == null:
		return
	var run := game.state.run()
	_snap_cash_paise = int(run.get("cash_paise", 0))
	_snap_energy_milli = int(run.get("energy_milli", 0))
	_snap_day = game.get_life_days()
	_snap_xp = int(run.get("career", {}).get("career_xp", 0))
	_snap_attrs = run.get("attributes", {}).duplicate(true)
	_snap_skills = run.get("skills", {}).duplicate(true)


func _emit_action_deltas() -> void:
	if game == null or game.state == null or _fx_layer == null:
		return
	if _snap_cash_paise < 0:
		_capture_hud_snapshot()
		return
	var run := game.state.run()
	var cash_now := int(run.get("cash_paise", 0))
	var en_now := int(run.get("energy_milli", 0))
	var day_now := game.get_life_days()
	var xp_now := int(run.get("career", {}).get("career_xp", 0))

	var cash_diff := cash_now - _snap_cash_paise
	var en_diff := en_now - _snap_energy_milli
	var day_diff := day_now - _snap_day
	var xp_diff := xp_now - _snap_xp

	var vp := get_viewport_rect().size
	var left_x := 228.0
	var right_x := maxf(416.0, vp.x * 0.58)
	var base_y := 160.0

	var left_stack := 0
	var right_stack := 0

	if cash_diff != 0 and left_stack < 3:
		var sign_str := "+" if cash_diff > 0 else "-"
		var c := UITheme.ACCENT if cash_diff > 0 else UITheme.CORAL
		_spawn_floating_pill(sign_str + _money(abs(cash_diff)), c, Vector2(left_x, base_y + left_stack * 34.0))
		left_stack += 1
		if _header_cash != null:
			_pulse_control(_header_cash, 1.10)

	if day_diff > 0 and left_stack < 3:
		_spawn_floating_pill("Day %d  ·  Rested" % (day_now + 1), UITheme.GOLD, Vector2(left_x, base_y + left_stack * 34.0))
		left_stack += 1
		if _header_age != null and is_instance_valid(_header_age):
			_pulse_control(_header_age, 1.08)

	if en_diff != 0 and right_stack < 3:
		var en_sign := "+" if en_diff > 0 else "-"
		var en_col := UITheme.ACCENT if en_diff > 0 else UITheme.GOLD
		_spawn_floating_pill("%s%s EN" % [en_sign, Money.compact_energy(abs(en_diff))], en_col, Vector2(right_x, base_y + right_stack * 34.0))
		right_stack += 1
		if _header_energy_box != null:
			_pulse_control(_header_energy_box, 1.06)

	if xp_diff > 0 and right_stack < 3:
		_spawn_floating_pill("+%d Career XP" % xp_diff, UITheme.BLUE, Vector2(right_x, base_y + right_stack * 34.0))
		right_stack += 1

	var attrs_now: Dictionary = run.get("attributes", {})
	for key in attrs_now:
		var diff := int(attrs_now[key]) - int(_snap_attrs.get(key, 0))
		if diff != 0 and left_stack < 3:
			var a_col := UITheme.ACCENT if diff > 0 else UITheme.CORAL
			_spawn_floating_pill("%s%d %s" % ["+" if diff > 0 else "", diff, _pretty(str(key))], a_col, Vector2(left_x, base_y + left_stack * 34.0))
			left_stack += 1

	var skills_now: Dictionary = run.get("skills", {})
	for key in skills_now:
		var diff := int(skills_now[key]) - int(_snap_skills.get(key, 0))
		if diff > 0 and right_stack < 3:
			_spawn_floating_pill("+%d %s" % [diff, _pretty(str(key))], UITheme.PURPLE, Vector2(right_x, base_y + right_stack * 34.0))
			right_stack += 1

	_capture_hud_snapshot()


func _spawn_floating_pill(text: String, color: Color, pos: Vector2) -> void:
	if _fx_layer == null:
		return
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_theme_stylebox_override("panel", UITheme.toy_pill(UITheme.PANEL, color, 18, 14, 6, 4))
	var lbl := _label(text, "MonoSmall")
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", color.darkened(0.30))
	pill.add_child(lbl)
	pill.position = pos
	_fx_layer.add_child(pill)

	if bool(game.state.meta().get("reduced_motion", false)):
		get_tree().create_timer(1.1).timeout.connect(pill.queue_free)
		return
	pill.modulate = Color(1, 1, 1, 0)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(pill, "modulate", Color.WHITE, 0.14)
	t.tween_property(pill, "position:y", pos.y - 46.0, 1.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.chain().tween_property(pill, "modulate", Color(1, 1, 1, 0), 0.25)
	t.chain().tween_callback(pill.queue_free)


func _pulse_control(ctrl: Control, peak: float = 1.08) -> void:
	if ctrl == null or not is_instance_valid(ctrl):
		return
	if bool(game.state.meta().get("reduced_motion", false)):
		return
	ctrl.pivot_offset = ctrl.size * 0.5
	var t := create_tween()
	t.tween_property(ctrl, "scale", Vector2(peak, peak), 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(ctrl, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _shake_control(ctrl: Control) -> void:
	if ctrl == null or not is_instance_valid(ctrl):
		return
	if bool(game.state.meta().get("reduced_motion", false)):
		return
	var orig_x := ctrl.position.x
	var t := create_tween()
	t.tween_property(ctrl, "position:x", orig_x - 8.0, 0.05)
	t.tween_property(ctrl, "position:x", orig_x + 8.0, 0.06)
	t.tween_property(ctrl, "position:x", orig_x - 4.0, 0.05)
	t.tween_property(ctrl, "position:x", orig_x, 0.05)


func _show_life_over_modal(report: Dictionary) -> void:
	## CELEBRATORY SUNLIT GAME OVER / LEGACY SCORECARD MODAL (Grade S / A / B / C / F)
	if report.is_empty():
		report = game.get_legacy_report()
	_modal_kind = "gameover"
	var grade := str(report.get("grade", "C"))
	var medal_bg := UITheme.PANEL_2
	var medal_ring := UITheme.BORDER_LIP
	var medal_lip := UITheme.BORDER_LIP
	var medal_ink := UITheme.MUTED
	var stars_text := "★  ☆  ☆"
	match grade:
		"S":
			medal_bg = UITheme.GOLD_TINT
			medal_ring = UITheme.GOLD
			medal_lip = UITheme.GOLD_PRESS
			medal_ink = UITheme.GOLD_LIP
			stars_text = "★  ★  ★"
		"A":
			medal_bg = UITheme.ACCENT_TINT
			medal_ring = UITheme.ACCENT
			medal_lip = UITheme.ACCENT_LIP
			medal_ink = UITheme.ACCENT_LIP
			stars_text = "★  ★  ★"
		"B":
			medal_bg = UITheme.BLUE_TINT
			medal_ring = UITheme.BLUE
			medal_lip = UITheme.BLUE_LIP
			medal_ink = UITheme.BLUE_LIP
			stars_text = "★  ★  ☆"
		"F":
			medal_bg = UITheme.CORAL_TINT
			medal_ring = UITheme.CORAL
			medal_lip = UITheme.CORAL_LIP
			medal_ink = UITheme.CORAL_LIP
			stars_text = "☆  ☆  ☆"

	var body := _modal_shell(str(report.get("headline", "Life Complete")), str(report.get("ribbon", "Your Legacy")), 560, false)

	# Vibrant 3-star celebration banner above the Grade crest
	var stars := _label(stars_text, "H2")
	stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stars.add_theme_font_size_override("font_size", 34)
	stars.add_theme_color_override("font_color", UITheme.GOLD if grade != "F" else UITheme.CORAL)
	body.add_child(stars)

	# Double-ring Golden Medal Seal (#FEF3C7 fill, 6px #F59E0B border, 8px #D97706 lip)
	var seal_center := CenterContainer.new()
	body.add_child(seal_center)
	var seal := PanelContainer.new()
	seal.custom_minimum_size = Vector2(158, 158)
	var seal_sb := StyleBoxFlat.new()
	seal_sb.bg_color = medal_bg
	seal_sb.border_color = medal_ring
	seal_sb.border_width_top = 6
	seal_sb.border_width_left = 6
	seal_sb.border_width_right = 6
	seal_sb.border_width_bottom = 9
	seal_sb.set_corner_radius_all(79)
	seal_sb.shadow_color = UITheme.SHADOW_WARM
	seal_sb.shadow_size = 12
	seal_sb.shadow_offset = Vector2(0, 5)
	seal_sb.anti_aliasing = true
	seal.add_theme_stylebox_override("panel", seal_sb)
	seal_center.add_child(seal)

	var inner_ring := PanelContainer.new()
	inner_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ir_sb := UITheme._surface(Color(0, 0, 0, 0), medal_lip, 68, 0, 0, 2)
	ir_sb.expand_margin_left = -8
	ir_sb.expand_margin_right = -8
	ir_sb.expand_margin_top = -8
	ir_sb.expand_margin_bottom = -8
	inner_ring.add_theme_stylebox_override("panel", ir_sb)
	seal.add_child(inner_ring)

	var glbl := _label(grade, "H1")
	glbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	glbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	glbl.add_theme_font_size_override("font_size", 96)
	glbl.add_theme_color_override("font_color", medal_ink)
	inner_ring.add_child(glbl)

	var slbl := _label("LEGACY SCORE  ·  %d / 100" % int(report.get("score", 0)), "Overline")
	slbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	slbl.add_theme_font_size_override("font_size", 19)
	slbl.add_theme_color_override("font_color", medal_ink)
	body.add_child(slbl)

	body.add_child(_wrapped(str(report.get("summary", "")), 20, UITheme.TEXT, true))

	# 4 Chunky Color-Tinted Stat Cards (Emerald, Gold, Blue, Violet)
	var rgrid := GridContainer.new()
	rgrid.columns = 2
	rgrid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rgrid.add_theme_constant_override("h_separation", 10)
	rgrid.add_theme_constant_override("v_separation", 10)
	rgrid.add_child(_legacy_stat_card("PEAK NET WORTH", _money(int(report.get("peak_net_worth_paise", 0))), UITheme.ACCENT_TINT, UITheme.ACCENT, UITheme.ACCENT_LIP))
	rgrid.add_child(_legacy_stat_card("LIFE LIVED", "%d days · %s" % [int(report.get("days_lived", 1)), str(report.get("age_reached", "18y 0m"))], UITheme.GOLD_TINT, UITheme.GOLD, UITheme.GOLD_LIP))
	rgrid.add_child(_legacy_stat_card("CAREER PEAK", str(report.get("peak_job", "Self-Employed")), UITheme.BLUE_TINT, UITheme.BLUE, UITheme.BLUE_LIP))
	rgrid.add_child(_legacy_stat_card("EMPIRE BUILT", "%d biz · %d homes" % [int(report.get("businesses_owned", 0)), int(report.get("properties_owned", 0))], UITheme.PURPLE_TINT, UITheme.PURPLE, UITheme.PURPLE_LIP))
	body.add_child(rgrid)

	var lp_earned := int(report.get("lp_earned", 0))
	var next_bonus := int(report.get("legacy_bonus_pct", 0))
	if lp_earned > 0 or next_bonus > 0:
		var lp_card := PanelContainer.new()
		lp_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lp_card.add_theme_stylebox_override("panel", UITheme.toy_pill(UITheme.GOLD_TINT, UITheme.GOLD, 18, 16, 10, 4))
		var lp_lbl := _label("★ +%d Legacy Points  ·  Next Life: +%d%% All Earnings" % [lp_earned, next_bonus], "H3")
		lp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lp_lbl.add_theme_font_size_override("font_size", 18)
		lp_lbl.add_theme_color_override("font_color", UITheme.ACCENT_DARK)
		lp_card.add_child(lp_lbl)
		body.add_child(lp_card)

	var replay := _button("Live Another Life", "WorkButton", 86)
	replay.pressed.connect(func():
		_close_modal()
		_show_creation(false)
	)
	body.add_child(replay)
	Sfx.play("event")


func _legacy_stat_card(k: String, val: String, bg: Color, border: Color, ink: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", UITheme.toy_pill(bg, border, 18, 14, 10, 4))
	var v := _vbox(2)
	p.add_child(v)
	var kl := _label(k, "Overline")
	kl.add_theme_font_size_override("font_size", 13)
	kl.add_theme_color_override("font_color", ink)
	v.add_child(kl)
	var vl := _label(val, "H3")
	vl.add_theme_font_size_override("font_size", 21)
	vl.add_theme_color_override("font_color", UITheme.TEXT)
	vl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(vl)
	return p


func _after_result(result: Dictionary, sound: String = "success") -> void:
	if result.get("ok", false):
		var lucky := bool(result.get("lucky_break", false))
		var rank_up := str(result.get("rank_up", ""))
		Sfx.play("cash" if (lucky or not rank_up.is_empty()) else sound)
		Sfx.haptic(28 if (lucky or not rank_up.is_empty()) else 16)
		if not rank_up.is_empty():
			_spawn_floating_pill("★ RANK UP: %s!" % rank_up.to_upper(), UITheme.GOLD_BRIGHT, Vector2(get_viewport_rect().size.x * 0.18, 92.0))
			_show_toast("Rank Up! You are now a %s." % rank_up, "achievement")
		elif lucky:
			_spawn_floating_pill("★ LUCKY BREAK!", UITheme.GOLD_BRIGHT, Vector2(get_viewport_rect().size.x * 0.28, 96.0))
			_show_toast(str(result.get("message", "Lucky break!")), "goal")
		_emit_action_deltas()
		var new_stage := game.get_unlock_stage()
		if _last_unlock_stage >= 0 and new_stage > _last_unlock_stage:
			match new_stage:
				2:
					_unseen_unlock_banner = {
						"title": "★ CAREER & SELF-CARE UNLOCKED!",
						"body": "Workout, Self-Study & the Career tab are now open.",
						"tab": "career",
						"cta": "Open Career →",
					}
					if not _unseen_tabs.has("career"):
						_unseen_tabs.append("career")
					game.append_feed("★ Career & Self-Care unlocked! Workout, Self-Study & Career tab are open.", "achievement", [{"text": "Unlocked!", "kind": "achievement"}])
					Sfx.play("achievement")
					Sfx.haptic(22)
				3:
					_unseen_unlock_banner = {
						"title": "★ EMPIRE UNLOCKED!",
						"body": "Side Hustle & your Business Empire are now open.",
						"tab": "business",
						"cta": "Explore Empire →",
					}
					if not _unseen_tabs.has("business"):
						_unseen_tabs.append("business")
					Sfx.play("achievement")
					Sfx.haptic(22)
				4:
					_unseen_unlock_banner = {
						"title": "★ FULL LIFE UNLOCKED!",
						"body": "People, Socialize & Trophies are now open.",
						"tab": "relationships",
						"cta": "Meet People →",
					}
					if not _unseen_tabs.has("relationships"):
						_unseen_tabs.append("relationships")
					Sfx.play("achievement")
					Sfx.haptic(22)
		_last_unlock_stage = new_stage
	else:
		Sfx.play("error")
		var msg := str(result.get("message", "Action unavailable."))
		if msg.to_lower().find("energy") != -1:
			msg = "Low energy — tap + DAY below to sleep & recharge!"
			_shake_control(_header_energy_box)
			if _next_day_btn != null and is_instance_valid(_next_day_btn):
				_pulse_control(_next_day_btn, 1.06)
		_show_toast(msg, "error")
		_capture_hud_snapshot()
	if _shell_root != null and _shell_root.visible:
		_refresh_header()
		_refresh_nav()
		if not _modal_open:
			_refresh_tab()
	_refresh_header()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _modal_open and _modal_kind != "event":
		_close_modal()
		get_viewport().set_input_as_handled()
