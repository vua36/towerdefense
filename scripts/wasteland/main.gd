extends Control

const CARD_ROOT := "res://assets/wasteland/cards/"
const TOWER_IDS := ["iron_golem", "cannon", "pyromancer", "electromancer", "cryomancer", "ninja", "dark_mage", "cleric", "mana_crystal"]
const TOWER_NAMES := ["Iron Golem", "Cannon", "Pyromancer", "Electromancer", "Cryomancer", "Ninja", "Dark Mage", "Cleric", "Mana Crystal"]
const TOWER_COSTS := [55, 70, 65, 75, 65, 60, 85, 60, 50]
const SKILL_IDS := ["fireball", "lightning", "freeze_storm", "bubble_shield", "snowball", "arrow_volley", "fire_spin", "molotov"]
const SKILL_NAMES := ["Cầu lửa", "Sét chuỗi", "Bão băng", "Khiên", "Cầu tuyết", "Mưa tên", "Lửa xoáy", "Molotov"]
const SKILL_COSTS := [25, 22, 28, 20, 22, 24, 26, 20]
const LANES := [145.0, 340.0, 535.0, 730.0]
const ROWS := [235.0, 365.0, 495.0]
const FONT_PATH := "res://assets/wasteland/fonts/noto_regular.tres"
const ART_ROOT := "res://assets/wasteland/runtime/"
const TOWER_ART := [
	"tower_iron_golem", "tower_cannon", "tower_pyromancer", "tower_electromancer",
	"tower_cryomancer", "tower_ninja", "tower_dark_mage", "tower_cleric", "tower_mana_crystal",
]
const TOWER_EVO_ART := [
	"tower_iron_golem_evo", "tower_cannon_evo", "tower_pyromancer_evo", "tower_electromancer_evo",
	"tower_cryomancer_evo", "tower_ninja_evo", "tower_dark_mage_evo", "tower_cleric_evo", "tower_mana_crystal_evo",
]
const ENEMY_ART := {
	"goblin": "enemy_goblin", "hound": "enemy_hound", "brute": "enemy_brute",
	"necro": "enemy_necro", "wasp": "enemy_wasp", "bomber": "enemy_bomber",
}
const BOSS_ART := {
	"Wasteland Warlord": "boss_wasteland_warlord",
	"Pharaoh Tomb Colossus": "boss_pharaoh_colossus",
	"Kraken Mecha-Leviathan": "boss_kraken_leviathan",
}
const PROJECTILE_ART := {
	-1: "projectile_hero_bolt", 0: "projectile_iron_slam", 1: "projectile_cannon_blast",
	2: "projectile_fireball", 3: "projectile_lightning", 4: "projectile_ice_shard",
	5: "projectile_shuriken", 6: "projectile_dark_void",
}
const SKILL_FX_ART := [
	"fx_fireball_cast", "fx_lightning_climax", "fx_freeze_climax", "fx_shield_active",
	"fx_snowball_climax", "fx_arrow_climax", "fx_fire_spin_climax", "fx_molotov_climax",
]

var ui_font: Font
var mode := "title"
var paused := false
var ended := false
var victory := false
var wave := 0
var max_waves := 12
var wall_hp := 100.0
var mana := 130.0
var rush := 0.0
var selected_tower := -1
var selected_skill := -1
var selected_entity := -1
var next_id := 1
var spawn_queue: Array[Dictionary] = []
var spawn_clock := 0.0
var spawn_gap := 0.8
var wave_active := false
var wave_kills := 0
var message := "Chọn tháp bên phải, rồi chạm một ô trống."
var message_clock := 5.0
var hero_clock := 0.0
var enemies: Array[Dictionary] = []
var towers: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var fields: Array[Dictionary] = []
var vfx: Array[Dictionary] = []
var cooldowns := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var textures: Dictionary = {}
var artwork: Dictionary = {}
var elapsed := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	ui_font = load(FONT_PATH)
	for id in TOWER_IDS + SKILL_IDS + ["punko_hero"]:
		var path: String = CARD_ROOT + id + ".png"
		if ResourceLoader.exists(path): textures[id] = load(path)
	var art_dir := DirAccess.open(ART_ROOT)
	if art_dir != null:
		for file_name in art_dir.get_files():
			if file_name.ends_with(".png"):
				var art_id := file_name.trim_suffix(".png")
				artwork[art_id] = load(ART_ROOT + file_name)
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	message_clock = maxf(0.0, message_clock - delta)
	if mode != "battle":
		queue_redraw()
		return
	if paused:
		queue_redraw()
		return
	var dt := minf(delta, 0.05)
	_update_vfx(dt)
	if ended:
		queue_redraw()
		return
	mana = minf(999.0, mana + dt * 2.4)
	for i in range(cooldowns.size()): cooldowns[i] = maxf(0.0, cooldowns[i] - dt)
	for f in fields: f.time -= dt
	_update_fields(dt)
	_update_spawning(dt)
	_update_towers(dt)
	_update_hero(dt)
	_update_shots(dt)
	_update_enemies(dt)
	fields = fields.filter(func(f): return f.time > 0.0)
	shots = shots.filter(func(s): return s.time > 0.0)
	if wave_active and spawn_queue.is_empty() and enemies.is_empty():
		wave_active = false
		if wave >= max_waves:
			ended = true
			victory = true
			message = "Ba chương đã được bảo vệ!"
			_spawn_vfx("banner_victory", Vector2(640, 300), 2.2, Vector2(360, 112))
		else:
			mana += 22.0
			message = "Đợt %d đã bị đẩy lui. Nhận thêm 22 Mana." % wave
		message_clock = 4.0
	queue_redraw()

func _draw() -> void:
	if mode == "title":
		_draw_title()
	else:
		_draw_battle()

func _draw_title() -> void:
	_draw_backdrop()
	_draw_text(Vector2(640, 92), "WASTELAND WARDENS", 42, Color("f1d09b"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(640, 127), "THỦ THÀNH • 12 ĐỢT • 3 TRẬN BOSS", 16, Color("9cb4b8"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_card("punko_hero", Rect2(430, 158, 420, 236))
	_draw_panel(Rect2(300, 420, 680, 104), Color("172832"))
	_draw_text(Vector2(640, 452), "Punko tự động bảo vệ thành. Đặt tháp trên các ô trống,", 17, Color("e7e3d7"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(640, 478), "kiếm Mana, dùng kỹ năng và sống sót qua các đợt quái.", 17, Color("e7e3d7"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(490, 552, 300, 62), "BẮT ĐẦU PHÒNG THỦ", Color("bd713e"))
	_draw_text(Vector2(640, 652), "Chạm để chơi • Bàn phím: 1–9 chọn tháp, Space tạm dừng, Enter gọi đợt", 14, Color("8fa0a2"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_backdrop() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("101a22"))
	for i in range(6):
		var y := 155.0 + i * 76.0
		draw_polygon(PackedVector2Array([Vector2(0, y + 80), Vector2(180 + i * 42, y - 90), Vector2(390 + i * 35, y + 80)]), PackedColorArray([Color("1c3036")]))
		draw_polygon(PackedVector2Array([Vector2(680 + i * 55, y + 75), Vector2(890 + i * 40, y - 110), Vector2(1280, y + 90)]), PackedColorArray([Color("1b2c34")]))
	draw_rect(Rect2(0, 540, 1280, 180), Color("201e1a"))
	for i in range(13): draw_rect(Rect2(i * 104, 545 + (i % 3) * 24, 42, 6), Color("44392e"))

func _draw_battle() -> void:
	_draw_backdrop()
	_draw_header()
	_draw_field()
	_draw_shop()
	_draw_skills()
	if paused: _draw_modal("TẠM DỪNG", "Chạm tiếp tục để trở lại trận chiến.", "TIẾP TỤC")
	if ended: _draw_modal("CHIẾN THẮNG" if victory else "THÀNH THẤT THỦ", "Đã hoàn thành %d / %d đợt • Hạ %d quái" % [wave, max_waves, wave_kills], "CHƠI LẠI")

func _draw_header() -> void:
	_draw_panel(Rect2(0, 0, 1280, 82), Color("15242b"))
	_draw_text(Vector2(25, 32), "WASTELAND WARDENS", 20, Color("f1d09b"))
	_draw_text(Vector2(25, 60), "CHƯƠNG %d  •  ĐỢT %d / %d" % [mini(3, int(ceil(float(maxi(1, wave)) / 4.0))), wave, max_waves], 13, Color("a9bbbc"))
	_draw_text(Vector2(390, 31), "TƯỜNG THÀNH", 12, Color("bdc7bf"))
	_draw_bar(Rect2(390, 42, 205, 14), wall_hp / 100.0, Color("d46a52"))
	_draw_text(Vector2(600, 55), "%d%%" % int(wall_hp), 13, Color("f5e8d5"))
	_draw_text(Vector2(655, 31), "MANA", 12, Color("bdc7bf"))
	_draw_bar(Rect2(655, 42, 155, 14), mana / 180.0, Color("60c7c5"))
	_draw_text(Vector2(818, 55), str(int(mana)), 13, Color("f5e8d5"))
	var start_label := "ĐỢT ĐANG TỚI" if wave_active else ("GỌI ĐỢT %d" % (wave + 1) if wave < max_waves else "XONG")
	_draw_button(Rect2(1010, 15, 180, 52), start_label, Color("ad653d"), wave_active or ended)
	_draw_button(Rect2(1198, 15, 65, 52), "Ⅱ", Color("354c54"))

func _draw_field() -> void:
	for lane in range(4):
		var x := 45.0 + lane * 205.0
		draw_rect(Rect2(x, 92, 192, 490), Color("26332f" if lane % 2 == 0 else "222f2d"))
		for y in range(112, 570, 55): draw_rect(Rect2(x + 34 + (y % 3) * 4, y, 24, 3), Color("39423a"))
		_draw_text(Vector2(x + 10, 111), "LÀN %d" % (lane + 1), 10, Color("81918a"))
	for lane in range(4):
		for row in range(3):
			var pos := Vector2(LANES[lane], ROWS[row])
			draw_circle(pos + Vector2(0, 13), 38, Color("171f20"))
			draw_circle(pos + Vector2(0, 7), 34, Color("5e5947"))
			draw_circle(pos + Vector2(0, 2), 29, Color("8c7952"))
			var tower := _tower_at(pos)
			if tower.is_empty():
				draw_arc(pos + Vector2(0, 2), 22, 0, TAU, 36, Color("c7a96f"), 2.0)
			else:
				_draw_tower(tower)
		# Hero and fortress wall use the supplied sprite sheet artwork.
			_draw_panel(Rect2(388, 548, 150, 45), Color("36454a"))
			var wall_asset := "fortress_wall"
			if wall_hp <= 25.0: wall_asset = "fortress_wall_25"
			elif wall_hp <= 50.0: wall_asset = "fortress_wall_50"
			elif wall_hp < 100.0: wall_asset = "fortress_wall_75"
			_draw_asset(wall_asset, Vector2(464, 555), Vector2(140, 62))
		_draw_asset("hero_idle", Vector2(464, 508), Vector2(68, 92))
		_draw_text(Vector2(464, 580), "PUNKO", 11, Color("f0d59f"), HORIZONTAL_ALIGNMENT_CENTER)
		# Enemies, projectile trails and status rings.
		for e in enemies: _draw_enemy(e)
		for s in shots:
			var color: Color = s.color
			draw_line(s.pos, s.pos - s.dir * 12.0, Color(color, 0.28), 2.0)
			_draw_asset(str(PROJECTILE_ART.get(int(s.kind), "")), s.pos, Vector2(34, 34), s.dir.angle())
		for f in fields: _draw_effect(f)
		for fx in vfx: _draw_vfx(fx)
	if not message.is_empty() and message_clock > 0.0:
		_draw_panel(Rect2(225, 92, 520, 34), Color("122129"))
		_draw_text(Vector2(485, 115), message, 13, Color("f1dfc3"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(474, 612), "TƯỜNG THÀNH", 11, Color("dfb782"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_shop() -> void:
	_draw_panel(Rect2(950, 82, 330, 538), Color("17252c"))
	_draw_text(Vector2(970, 107), "THÁP PHÒNG THỦ", 15, Color("edcf9d"))
	for i in range(9):
		var x := 966.0 + float(i % 3) * 101.0
		var y := 119.0 + float(i / 3) * 112.0
		var rect := Rect2(x, y, 94, 103)
		var chosen := selected_tower == i
		_draw_panel(rect, Color("3a4a4a") if chosen else Color("26373b"))
		_draw_card(TOWER_IDS[i], Rect2(x + 5, y + 5, 84, 53))
		_draw_text(Vector2(x + 47, y + 76), TOWER_NAMES[i], 10, Color("f1eee1"), HORIZONTAL_ALIGNMENT_CENTER)
		_draw_text(Vector2(x + 47, y + 94), "%d Mana" % TOWER_COSTS[i], 10, Color("8ed4c0"), HORIZONTAL_ALIGNMENT_CENTER)
	if selected_entity >= 0:
		var t := _tower_by_id(selected_entity)
		if not t.is_empty():
			_draw_text(Vector2(969, 475), "%s  •  Cấp %d" % [TOWER_NAMES[t.kind], t.level], 12, Color("f3d9a2"))
			_draw_button(Rect2(968, 492, 140, 42), "NÂNG  %d" % (int(TOWER_COSTS[t.kind] * t.level * 0.7)), Color("627955"))
			_draw_button(Rect2(1115, 492, 144, 42), "BÁN  +%d" % int(TOWER_COSTS[t.kind] * 0.45), Color("725344"))
	_draw_text(Vector2(970, 571), "Chọn tháp rồi đặt vào ô trống", 11, Color("9cadaa"))

func _draw_skills() -> void:
	_draw_panel(Rect2(0, 620, 1280, 100), Color("121e24"))
	_draw_text(Vector2(20, 642), "KỸ NĂNG", 11, Color("edcf9d"))
	for i in range(8):
		var x := 18.0 + i * 155.0
		var r := Rect2(x, 649, 146, 59)
		_draw_panel(r, Color("313b43") if selected_skill == i else Color("253239"))
		_draw_card(SKILL_IDS[i], Rect2(x + 4, 653, 48, 43))
		_draw_text(Vector2(x + 59, 671), SKILL_NAMES[i], 11, Color("eee5d6"))
		var label := "%.0f M" % SKILL_COSTS[i] if cooldowns[i] <= 0.0 else "%.0fs" % cooldowns[i]
		_draw_text(Vector2(x + 59, 694), label, 10, Color("90d3c6"))

func _draw_enemy(e: Dictionary) -> void:
	var p: Vector2 = e.pos
	var c: Color = e.color
	var asset_id := str(BOSS_ART.get(str(e.kind), "")) if e.boss else str(ENEMY_ART.get(str(e.kind), "enemy_goblin"))
	if e.boss:
		draw_circle(p, 27, Color(0.8, 0.35, 0.2, 0.2))
		_draw_asset(asset_id, p + Vector2(0, -34), Vector2(92, 106))
		draw_rect(Rect2(p.x - 15, p.y - 31, 30, 5), Color("2c211e"))
		_draw_bar(Rect2(p.x - 15, p.y - 31, 30, 5), float(e.hp) / float(e.max_hp), Color("e56851"))
	else:
		_draw_asset(asset_id, p + Vector2(0, -14), Vector2(48, 52))
		if e.hp < e.max_hp: _draw_bar(Rect2(p.x - 14, p.y - 21, 28, 4), float(e.hp) / float(e.max_hp), Color("df7060"))
	if e.burn > 0: draw_circle(p + Vector2(0, -16), 3, Color("ff914b"))
	if e.slow > 0: draw_arc(p, 17, 0, TAU, 24, Color("79deeb"), 2.0)

func _draw_tower(t: Dictionary) -> void:
	var p: Vector2 = t.pos
	if selected_entity == t.id: draw_arc(p, 39, 0, TAU, 32, Color("fff0a5"), 2.0)
	var art_id: String = TOWER_EVO_ART[t.kind] if t.level >= 3 else TOWER_ART[t.kind]
	_draw_asset(art_id, p + Vector2(0, -16), Vector2(76, 88))
	_draw_text(p + Vector2(0, 30), "★".repeat(t.level), 9, Color("f5dd87"), HORIZONTAL_ALIGNMENT_CENTER)
	if t.hp < t.max_hp: _draw_bar(Rect2(p.x - 18, p.y - 27, 36, 4), t.hp / t.max_hp, Color("75d091"))

func _draw_asset(asset_id: String, center: Vector2, box: Vector2, rotation := 0.0) -> void:
	if asset_id.is_empty() or not artwork.has(asset_id): return
	var texture := artwork[asset_id] as Texture2D
	if texture == null: return
	var native := texture.get_size()
	var scale := minf(box.x / native.x, box.y / native.y)
	draw_set_transform(center, rotation, Vector2(scale, scale))
	draw_texture_rect(texture, Rect2(-native * 0.5, native), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_effect(f: Dictionary) -> void:
	var p: Vector2 = f.pos
	var r := float(f.radius)
	var alpha := clampf(float(f.time) / maxf(0.1, float(f.duration)), 0.08, 0.65)
	var color: Color = f.color
	color.a = alpha
	if f.type == "fire_spin":
		for i in range(3):
			var angle := elapsed * 5.0 + i * TAU / 3.0
			draw_circle(p + Vector2(cos(angle), sin(angle)) * 38, 10, Color("ff9a46"))
	else:
		draw_circle(p, r, color)
		draw_arc(p, r, 0, TAU, 40, color.lightened(0.4), 2.0)

func _draw_vfx(fx: Dictionary) -> void:
	var p: Vector2 = fx.pos
	var duration: float = maxf(0.1, float(fx.duration))
	var progress: float = clampf(1.0 - float(fx.time) / duration, 0.0, 1.0)
	var alpha := clampf(1.0 - progress, 0.0, 1.0)
	var color: Color = fx.get("color", Color.WHITE)
	color.a = 0.2 * alpha
	draw_circle(p, 18.0 + progress * 28.0, color)
	var box: Vector2 = fx.get("box", Vector2(82, 82))
	var scale := 0.82 + progress * 0.18
	_draw_asset(str(fx.asset), p, box * scale, float(fx.get("rotation", 0.0)))

func _draw_modal(title: String, body: String, button: String) -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.04, 0.05, 0.78))
	_draw_panel(Rect2(350, 245, 580, 220), Color("1c2d34"))
	_draw_asset("banner_victory" if victory else "banner_defeat", Vector2(640, 286), Vector2(300, 92))
	_draw_text(Vector2(640, 337), title, 28, Color("f0ce92"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(640, 370), body, 15, Color("d4ded7"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(475, 395, 330, 56), button, Color("ad653d"))

func _draw_card(id: String, rect: Rect2) -> void:
	if textures.has(id): draw_texture_rect(textures[id], rect, false)
	else: draw_rect(rect, Color("344249"))

func _draw_panel(rect: Rect2, color: Color) -> void:
	draw_rect(rect, color)
	draw_rect(rect, Color(0.76, 0.62, 0.42, 0.7), false, 1.0)

func _draw_button(rect: Rect2, label: String, color: Color, disabled := false) -> void:
	_draw_panel(rect, color.darkened(0.45) if disabled else color)
	_draw_text(rect.get_center() + Vector2(0, 5), label, 13, Color("f6ebd9"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_text(pos: Vector2, text: String, size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(ui_font, pos, text, align, -1, size, color)

func _draw_bar(rect: Rect2, ratio: float, color: Color) -> void:
	draw_rect(rect, Color("283337"))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(ratio, 0.0, 1.0), rect.size.y)), color)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_tap(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_handle_tap(event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		if mode == "title" and event.keycode == KEY_ENTER: _start_game()
		elif event.keycode == KEY_SPACE and mode == "battle" and not ended: paused = not paused
		elif event.keycode == KEY_ENTER and mode == "battle" and not paused and not ended: _start_wave()
		elif event.keycode >= KEY_1 and event.keycode <= KEY_9 and mode == "battle": selected_tower = int(event.keycode - KEY_1); selected_skill = -1
		elif event.keycode == KEY_ESCAPE: selected_tower = -1; selected_skill = -1; selected_entity = -1
		queue_redraw()

func _handle_tap(p: Vector2) -> void:
	if mode == "title":
		if Rect2(450, 530, 380, 100).has_point(p): _start_game()
		queue_redraw(); return
	if ended:
		if Rect2(475, 380, 330, 75).has_point(p): _start_game()
		queue_redraw(); return
	if paused:
		if Rect2(475, 380, 330, 75).has_point(p): paused = false
		queue_redraw(); return
	if Rect2(1190, 10, 85, 60).has_point(p): paused = true; queue_redraw(); return
	if Rect2(1005, 10, 195, 65).has_point(p): _start_wave(); queue_redraw(); return
	if p.y >= 649 and p.x < 1260:
		var skill := clampi(int(p.x / 155.0), 0, 7)
		if cooldowns[skill] <= 0 and mana >= SKILL_COSTS[skill]:
			selected_skill = skill; selected_tower = -1
			message = "Chạm chiến trường để dùng %s." % SKILL_NAMES[skill]; message_clock = 2.2
		else:
			message = "Chưa đủ Mana hoặc kỹ năng đang hồi."; message_clock = 2.2
		queue_redraw(); return
	if p.x >= 960 and p.y >= 119 and p.y < 455:
		var col := clampi(int((p.x - 966) / 101.0), 0, 2)
		var row := clampi(int((p.y - 119) / 112.0), 0, 2)
		selected_tower = row * 3 + col; selected_skill = -1; selected_entity = -1
		message = "%s • %d Mana. Chọn một ô trên chiến trường." % [TOWER_NAMES[selected_tower], TOWER_COSTS[selected_tower]]; message_clock = 2.8
		queue_redraw(); return
	if p.x >= 960 and Rect2(968, 492, 140, 42).has_point(p): _upgrade_selected(); queue_redraw(); return
	if p.x >= 960 and Rect2(1115, 492, 144, 42).has_point(p): _sell_selected(); queue_redraw(); return
	if p.x < 945 and p.y >= 170 and p.y <= 530:
		if selected_skill >= 0: _cast_skill(selected_skill, p); selected_skill = -1; queue_redraw(); return
		var cell := _cell_from_point(p)
		if cell.x >= 0:
			var pos := Vector2(LANES[cell.x], ROWS[cell.y])
			var existing := _tower_at(pos)
			if not existing.is_empty():
				selected_entity = existing.id
				if selected_tower >= 0:
					_place_tower(cell.x, cell.y)
				else:
					selected_tower = -1
			else:
				_place_tower(cell.x, cell.y)
			queue_redraw()

func _start_game() -> void:
	mode = "battle"; paused = false; ended = false; victory = false; wave = 0
	wall_hp = 100.0; mana = 130.0; rush = 0.0; selected_tower = -1; selected_skill = -1; selected_entity = -1
	enemies.clear(); towers.clear(); shots.clear(); fields.clear(); vfx.clear(); spawn_queue.clear(); wave_kills = 0; next_id = 1
	cooldowns.fill(0.0); wave_active = false; message = "Chọn tháp bên phải, rồi chạm một ô trống."; message_clock = 5.0

func _start_wave() -> void:
	if wave_active or ended or paused or wave >= max_waves: return
	wave += 1; wave_active = true; spawn_queue.clear()
	var count := 5 + mini(7, wave)
	for i in range(count):
		var kind := "goblin"
		if wave >= 2 and i % 4 == 1: kind = "hound"
		if wave >= 3 and i % 4 == 2: kind = "brute"
		if wave >= 5 and i % 5 == 3: kind = "necro"
		if wave >= 7 and i % 5 == 4: kind = "wasp"
		if wave >= 9 and i % 6 == 5: kind = "bomber"
		spawn_queue.append({"kind": kind, "lane": (i * 3 + wave) % 4, "boss": false})
	if wave % 4 == 0:
		var boss: String = ["Wasteland Warlord", "Pharaoh Tomb Colossus", "Kraken Mecha-Leviathan"][mini(2, int(wave / 4) - 1)]
		spawn_queue.append({"kind": boss, "lane": 1 + wave % 2, "boss": true})
	spawn_gap = maxf(0.34, 0.86 - wave * 0.025); spawn_clock = 0.1
	message = "Đợt %d đang áp sát!" % wave; message_clock = 3.0

func _update_spawning(dt: float) -> void:
	if not wave_active or spawn_queue.is_empty(): return
	spawn_clock -= dt
	if spawn_clock <= 0.0:
		var spec: Dictionary = spawn_queue.pop_front()
		_spawn_enemy(spec.kind, spec.lane, spec.boss)
		spawn_clock = spawn_gap

func _spawn_enemy(kind: String, lane: int, boss: bool) -> void:
	var hp := 34.0 + wave * 7.0
	var speed := 29.0 + wave * 1.2
	var damage := 5.0
	var color := Color("9cb954")
	match kind:
		"hound": hp *= 0.75; speed *= 1.7; damage = 6.0; color = Color("d59b65")
		"brute": hp *= 2.8; speed *= 0.55; damage = 13.0; color = Color("8c7778")
		"necro": hp *= 1.2; speed *= 0.72; color = Color("a988c4")
		"wasp": hp *= 0.65; speed *= 1.35; color = Color("78bdcf")
		"bomber": hp *= 0.9; speed *= 1.05; damage = 24.0; color = Color("e0a356")
	if boss: hp = 950.0 + wave * 180.0; speed = 20.0; damage = 20.0; color = Color("d44f46")
	var spawn_pos := Vector2(LANES[lane], 90.0)
	enemies.append({"id": _id(), "kind": kind, "lane": lane, "pos": spawn_pos, "hp": hp, "max_hp": hp, "speed": speed, "damage": damage, "cool": 0.0, "slow": 0.0, "burn": 0.0, "burn_clock": 0.0, "boss": boss, "color": color})
	if boss: _spawn_vfx("fx_boss_attack", spawn_pos + Vector2(0, 34), 0.85, Vector2(120, 90))

func _update_towers(dt: float) -> void:
	for t in towers:
		t.cool -= dt
		if t.kind == 8:
			t.prod -= dt
			if t.prod <= 0.0: mana += 7.0; t.prod = 3.0
		if t.kind == 7:
			t.cool = minf(t.cool, 0.0)
			if t.cool <= 0.0:
				if wall_hp < 100.0: wall_hp = minf(100.0, wall_hp + 2.0 * t.level)
				for other in towers:
					if other.id != t.id and other.hp < other.max_hp and t.pos.distance_to(other.pos) < 260.0: other.hp = minf(other.max_hp, other.hp + 4.0 * t.level)
				t.cool = 1.8
			continue
		if t.cool > 0.0: continue
		var target := _nearest_enemy(t.pos, 250.0 + t.level * 15.0)
		if target.is_empty(): continue
		var kind: int = t.kind
		if kind == 0:
			if t.pos.distance_to(target.pos) < 85.0:
				for e in enemies:
					if t.pos.distance_to(e.pos) < 105.0: _damage_enemy(e.id, 25.0 * t.level, "earth")
				fields.append({"type":"slam", "pos":t.pos, "radius":85.0, "time":0.25, "duration":0.25, "color":Color("f0bd60")})
				t.cool = 1.45
			else: t.cool = 0.3
			continue
		var dmg: float = [27.0, 38.0, 22.0, 23.0, 18.0, 19.0, 31.0, 0.0, 0.0][kind] * (1.0 + (t.level - 1) * 0.48)
		var interval: float = [1.1, 1.6, 0.95, 1.15, 1.0, 0.7, 1.25, 1.8, 3.0][kind]
		if kind == 8: continue
		var color: Color = [Color("bfc0bd"), Color("e5a45a"), Color("ff7844"), Color("63d8e1"), Color("8be5ed"), Color("efe0a8"), Color("bb76e9"), Color("fff0b0"), Color("69d5db")][kind]
		shots.append({"pos":t.pos, "target":target.id, "dir":Vector2.RIGHT, "speed":330.0, "damage":dmg, "kind":kind, "level":t.level, "color":color, "time":1.5})
		t.cool = interval

func _update_hero(dt: float) -> void:
	hero_clock -= dt
	if hero_clock > 0: return
	var target := _nearest_enemy(Vector2(465, 520), 570.0)
	if target.is_empty(): return
	shots.append({"pos":Vector2(470, 520), "target":target.id, "dir":Vector2.RIGHT, "speed":500.0, "damage":20.0, "kind":-1, "color":Color("ffdc83"), "time":1.2})
	hero_clock = 0.58

func _update_shots(dt: float) -> void:
	for s in shots:
		var target := _enemy_by_id(s.target)
		if target.is_empty(): s.time = 0.0; continue
		var delta: Vector2 = target.pos - s.pos
		s.dir = delta.normalized()
		s.pos += s.dir * s.speed * dt
		s.time -= dt
		if delta.length() < 13.0:
			var kind: int = s.kind
			_spawn_vfx("fx_hit_impact", target.pos, 0.38, Vector2(62, 48))
			if kind == 1:
				for e in enemies:
					if e.pos.distance_to(target.pos) < 78.0: _damage_enemy(e.id, s.damage, "blast")
				fields.append({"type":"blast", "pos":target.pos, "radius":70.0, "time":0.35, "duration":0.35, "color":Color("f6a24d")})
			elif kind == 2: _damage_enemy(target.id, s.damage, "fire"); target.burn = 3.0
			elif kind == 3:
				_damage_enemy(target.id, s.damage, "lightning")
				var second := _nearest_enemy(target.pos, 105.0, target.id)
				if not second.is_empty(): _damage_enemy(second.id, s.damage * 0.62, "lightning")
			elif kind == 4: _damage_enemy(target.id, s.damage, "ice"); target.slow = 2.6
			elif kind == 5:
				_damage_enemy(target.id, s.damage, "ninja")
				var other := _nearest_enemy(target.pos, 120.0, target.id)
				if not other.is_empty(): _damage_enemy(other.id, s.damage * 0.7, "ninja")
			elif kind == 6 and int(s.level) >= 3:
				for e in enemies:
					if e.pos.distance_to(target.pos) < 100.0: e.pos = e.pos.lerp(target.pos, 0.32); _damage_enemy(e.id, s.damage, "dark")
			else: _damage_enemy(target.id, s.damage, "hero" if kind == -1 else "dark")
			s.time = 0.0

func _update_enemies(dt: float) -> void:
	for e in enemies:
		if e.burn > 0.0:
			e.burn -= dt; e.burn_clock -= dt
			if e.burn_clock <= 0.0: e.hp -= 5.0; e.burn_clock = 0.65
		e.slow = maxf(0.0, e.slow - dt)
		e.cool -= dt
		var blocker := _tower_blocking(e)
		if not blocker.is_empty() and e.pos.y >= blocker.pos.y - 27.0:
			e.pos.y = blocker.pos.y - 27.0
			if e.cool <= 0.0:
				if blocker.shield > 0.0: blocker.shield = maxf(0.0, blocker.shield - e.damage)
				else: blocker.hp -= e.damage
				_spawn_vfx("fx_boss_attack" if e.boss else "fx_hit_impact", blocker.pos, 0.55, Vector2(86, 68))
				e.cool = 0.9
			if e.kind == "bomber":
				for t in towers:
					if t.pos.distance_to(blocker.pos) < 120.0: t.hp -= 45.0
				e.hp = 0.0
		else:
			var speed: float = e.speed * (0.55 if e.slow > 0.0 else 1.0)
			e.pos.y += speed * dt
			if e.pos.y >= 540.0:
				wall_hp = maxf(0.0, wall_hp - e.damage)
				if e.kind == "bomber": wall_hp = maxf(0.0, wall_hp - 12.0)
				_spawn_vfx("fx_boss_attack" if e.boss else "fx_hit_impact", Vector2(464, 555), 0.7, Vector2(100, 78))
				e.hp = 0.0
		if e.hp <= 0.0:
			if not e.has("death_fx"):
				e.death_fx = true
				_spawn_vfx("fx_death", e.pos, 0.8 if not e.boss else 1.15, Vector2(76, 58) if not e.boss else Vector2(130, 100))
			if e.pos.y < 540.0: mana += 4.0; rush = minf(100.0, rush + 5.0); wave_kills += 1
		if wall_hp <= 0.0:
			ended = true; victory = false; wave_active = false; message = "Tường thành đã sụp đổ."; message_clock = 10.0
			_spawn_vfx("banner_defeat", Vector2(640, 300), 2.2, Vector2(360, 112))
	enemies = enemies.filter(func(e): return e.hp > 0.0)
	for t in towers:
		if t.hp <= 0.0 and not t.has("death_fx"):
			t.death_fx = true
			_spawn_vfx("fx_death", t.pos, 0.75, Vector2(70, 54))
	towers = towers.filter(func(t): return t.hp > 0.0)

func _update_fields(dt: float) -> void:
	for f in fields:
		if f.type in ["fire_pool", "molotov"]:
			f.tick -= dt
			if f.tick <= 0.0:
				for e in enemies:
					if e.pos.distance_to(f.pos) <= f.radius: e.hp -= 8.0; e.burn = 1.0
				f.tick = 0.4
		elif f.type == "fire_spin":
			f.tick -= dt
			if f.tick <= 0.0:
				for e in enemies:
					if e.pos.distance_to(f.pos) < 95.0: e.hp -= 16.0; e.burn = 1.5
				f.tick = 0.48
		elif f.type == "snowball":
			f.pos.y -= 350.0 * dt
			for e in enemies:
				if absf(e.pos.y - f.pos.y) < 65.0 and absf(e.pos.x - f.pos.x) < 100.0: e.hp -= 95.0; e.pos.x -= 30.0

func _cast_skill(skill: int, p: Vector2) -> void:
	if mana < SKILL_COSTS[skill]: message = "Không đủ Mana."; message_clock = 2.0; return
	var cd: float = [9.0, 10.0, 13.0, 15.0, 11.0, 12.0, 14.0, 12.0][skill]
	if cooldowns[skill] > 0: message = "Kỹ năng đang hồi."; message_clock = 2.0; return
	var fx_pos := p
	if skill == 3 or skill == 6:
		var t := _nearest_tower(p, 65.0)
		if t.is_empty(): message = "Chạm gần một tháp để dùng kỹ năng này."; message_clock = 2.0; return
		fx_pos = t.pos
		if skill == 3: t.shield = 8.0; fields.append({"type":"shield", "pos":t.pos, "radius":35.0, "time":8.0, "duration":8.0, "color":Color("76dff0")})
		else: fields.append({"type":"fire_spin", "pos":t.pos, "radius":90.0, "time":6.0, "duration":6.0, "tick":0.0, "color":Color("ff773c")})
	elif skill == 4:
		fields.append({"type":"snowball", "pos":Vector2(p.x, 570.0), "radius":45.0, "time":2.3, "duration":2.3, "color":Color("bdeefa")})
	elif skill == 0:
		for e in enemies:
			if e.pos.distance_to(p) < 155.0: e.hp -= 120.0
		fields.append({"type":"blast", "pos":p, "radius":130.0, "time":0.7, "duration":0.7, "color":Color("ff843f")})
	elif skill == 1:
		var first := _nearest_enemy(p, 240.0)
		if not first.is_empty():
			var at: Vector2 = first.pos
			for j in range(4):
				var target := _nearest_enemy(at, 145.0)
				if target.is_empty(): break
				_damage_enemy(target.id, 90.0, "lightning"); at = target.pos
		fields.append({"type":"lightning", "pos":p, "radius":100.0, "time":0.5, "duration":0.5, "color":Color("6fdde7")})
	elif skill == 2:
		for e in enemies:
			if e.pos.distance_to(p) < 210.0: e.slow = 4.0; e.hp -= 32.0
		fields.append({"type":"freeze", "pos":p, "radius":205.0, "time":1.2, "duration":1.2, "color":Color("9feaff")})
	elif skill == 5:
		for i in range(8):
			var at := p + Vector2(randf_range(-95, 95), randf_range(-60, 60))
			fields.append({"type":"arrow", "pos":at, "radius":13.0, "time":0.35, "duration":0.35, "color":Color("e7c677")})
			for e in enemies:
				if e.pos.distance_to(at) < 46.0: e.hp -= 52.0
	else:
		fields.append({"type":"molotov", "pos":p, "radius":105.0, "time":5.0, "duration":5.0, "tick":0.0, "color":Color("f27a3d")})
	_spawn_vfx(SKILL_FX_ART[skill], fx_pos, 1.05, Vector2(125, 105))
	mana -= SKILL_COSTS[skill]; cooldowns[skill] = cd
	message = "%s!" % SKILL_NAMES[skill]; message_clock = 2.0

func _place_tower(lane: int, row: int) -> void:
	if selected_tower < 0 or selected_tower >= 9: return
	var pos := Vector2(LANES[lane], ROWS[row])
	if not _tower_at(pos).is_empty(): return
	var cost: int = TOWER_COSTS[selected_tower]
	if mana < cost: message = "Không đủ Mana để xây tháp."; message_clock = 2.0; return
	mana -= cost
	towers.append({"id":_id(), "kind":selected_tower, "pos":pos, "lane":lane, "row":row, "hp":100.0, "max_hp":100.0, "level":1, "cool":0.25, "prod":2.0, "shield":0.0})
	_spawn_vfx("fx_fireball_cast", pos, 0.7, Vector2(70, 58))
	selected_entity = towers[-1].id
	message = "%s đã dựng." % TOWER_NAMES[selected_tower]; message_clock = 1.8

func _upgrade_selected() -> void:
	var t := _tower_by_id(selected_entity)
	if t.is_empty(): return
	if t.level >= 3: message = "Tháp đã đạt cấp tối đa."; message_clock = 2.0; return
	var cost: int = int(TOWER_COSTS[t.kind] * t.level * 0.7)
	if mana < cost: message = "Cần %d Mana để nâng cấp." % cost; message_clock = 2.0; return
	mana -= cost; t.level += 1; t.max_hp += 30.0; t.hp = minf(t.max_hp, t.hp + 30.0)
	_spawn_vfx("fx_shield_active", t.pos, 0.8, Vector2(82, 70))
	message = "%s lên cấp %d." % [TOWER_NAMES[t.kind], t.level]; message_clock = 2.0

func _sell_selected() -> void:
	for i in range(towers.size()):
			if towers[i].id == selected_entity:
				mana += int(TOWER_COSTS[towers[i].kind] * 0.45)
				_spawn_vfx("fx_snowball_climax", towers[i].pos, 0.65, Vector2(72, 60))
				towers.remove_at(i); selected_entity = -1; message = "Đã thu hồi tháp."; message_clock = 2.0; return

func _damage_enemy(id: int, amount: float, _type: String) -> void:
	var e := _enemy_by_id(id)
	if e.is_empty(): return
	e.hp -= amount

func _spawn_vfx(asset_id: String, pos: Vector2, duration: float, box: Vector2, color := Color.WHITE) -> void:
	if asset_id.is_empty() or not artwork.has(asset_id): return
	vfx.append({"asset": asset_id, "pos": pos, "time": duration, "duration": duration, "box": box, "color": color})
	if vfx.size() > 80: vfx.pop_front()

func _update_vfx(dt: float) -> void:
	for fx in vfx: fx.time -= dt
	vfx = vfx.filter(func(fx): return fx.time > 0.0)

func _tower_blocking(e: Dictionary) -> Dictionary:
	var found: Dictionary = {}
	for t in towers:
		if t.lane == e.lane and t.pos.y > e.pos.y and (found.is_empty() or t.pos.y < found.pos.y): found = t
	return found

func _nearest_enemy(p: Vector2, radius: float, exclude := -1) -> Dictionary:
	var best: Dictionary = {}; var dist := radius
	for e in enemies:
		if e.id == exclude: continue
		var d: float = p.distance_to(e.pos)
		if d < dist: dist = d; best = e
	return best

func _nearest_tower(p: Vector2, radius: float) -> Dictionary:
	var best: Dictionary = {}; var dist := radius
	for t in towers:
		var d: float = p.distance_to(t.pos)
		if d < dist: dist = d; best = t
	return best

func _enemy_by_id(id: int) -> Dictionary:
	for e in enemies:
		if e.id == id: return e
	return {}

func _tower_by_id(id: int) -> Dictionary:
	for t in towers:
		if t.id == id: return t
	return {}

func _tower_at(p: Vector2) -> Dictionary:
	for t in towers:
		if t.pos.distance_to(p) < 1.0: return t
	return {}

func _cell_from_point(p: Vector2) -> Vector2i:
	var lane := 0; var row := 0; var dx := INF; var dy := INF
	for i in range(4):
		var d := absf(p.x - LANES[i]); if d < dx: dx = d; lane = i
	for i in range(3):
		var d := absf(p.y - ROWS[i]); if d < dy: dy = d; row = i
	return Vector2i(lane, row) if dx < 45 and dy < 43 else Vector2i(-1, -1)

func _id() -> int:
	var out := next_id; next_id += 1; return out
