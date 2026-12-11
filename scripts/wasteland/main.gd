extends Control

const CARD_ROOT := "res://assets/wasteland/cards/"
const TOWER_IDS := ["iron_golem", "cannon", "pyromancer", "electromancer", "cryomancer", "ninja", "dark_mage", "cleric", "mana_crystal"]
const TOWER_NAMES := ["Iron Golem", "Cannon", "Pyromancer", "Electromancer", "Cryomancer", "Ninja", "Dark Mage", "Cleric", "Mana Crystal"]
const TOWER_COSTS := [55, 70, 65, 75, 65, 60, 85, 60, 50]
const SKILL_IDS := ["fireball", "lightning", "freeze_storm", "bubble_shield", "snowball", "arrow_volley", "fire_spin", "molotov"]
const SKILL_NAMES := ["Cầu lửa", "Sét chuỗi", "Bão băng", "Khiên", "Cầu tuyết", "Mưa tên", "Lửa xoáy", "Molotov"]
const SKILL_COSTS := [25, 22, 28, 20, 22, 24, 26, 20]
const LANES := [82.0, 267.0, 452.0, 637.0]
const ROWS := [315.0, 500.0, 685.0]
const BOARD_LEFT := 0.0
const BOARD_RIGHT := 720.0
const BOARD_TOP := 138.0
const BOARD_BOTTOM := 952.0
const WALL_Y := 890.0
const HERO_POS := Vector2(360.0, 824.0)
const DEPLOY_TOP := 250.0
const DEPLOY_BOTTOM := 760.0
const TOWER_NAMES_MOBILE := ["Thiết giáp", "Pháo", "Pháp sư lửa", "Điện", "Băng", "Ninja", "Hắc thuật", "Hồi phục", "Tinh thể Mana"]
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
const SKILL_ANIM_IDS := ["fireball", "lightning", "freeze", "shield", "snowball", "arrow", "fire_spin", "molotov"]
const SHOT_ANIM_IDS := {-1: "hero_bolt", 0: "iron_slam", 1: "cannon_blast", 2: "fireball", 3: "lightning", 4: "ice_shard", 5: "shuriken", 6: "dark_void"}
const SHOT_SFX_IDS := {-1: "shot_melee", 0: "shot_melee", 1: "shot_cannon", 2: "shot_fire", 3: "shot_lightning", 4: "shot_ice", 5: "shot_blade", 6: "shot_blade"}
const ATTACK_ANIM_IDS := {
	"goblin": "goblin", "hound": "hound", "brute": "brute", "necro": "necro",
	"wasp": "wasp", "bomber": "bomber", "Wasteland Warlord": "warlord",
	"Pharaoh Tomb Colossus": "pharaoh", "Kraken Mecha-Leviathan": "kraken",
}
const DROP_ART := ["drop_exp_gem", "drop_mana_orb", "drop_gold_coin", "drop_supply_box"]
const SFX_ROOT := "res://assets/wasteland/audio/"
const SFX_CUES := ["place", "upgrade", "sell", "shot_melee", "shot_cannon", "shot_fire", "shot_lightning", "shot_ice", "shot_blade", "skill_fireball", "skill_lightning", "skill_freeze", "skill_shield", "skill_snowball", "skill_arrow", "skill_fire_spin", "skill_molotov", "hit", "death", "boss", "wall", "wave", "victory", "defeat", "rush"]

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
var tower_page := 0
var skill_page := 0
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
var sfx_streams: Dictionary = {}
var drop_cycle := 0
var rush_ready_played := false
var elapsed := 0.0
var draft_active := false
var draft_options: Array[Dictionary] = []
var tower_damage_bonus := 1.0
var tower_speed_bonus := 1.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	ui_font = load(FONT_PATH)
	for id in TOWER_IDS + SKILL_IDS + ["punko_hero"]:
		var path: String = CARD_ROOT + id + ".png"
		if ResourceLoader.exists(path): textures[id] = load(path)
	var manifest_file := FileAccess.open(ART_ROOT + "manifest.json", FileAccess.READ)
	if manifest_file != null:
		var manifest_data: Variant = JSON.parse_string(manifest_file.get_as_text())
		if manifest_data is Array:
			for file_name in manifest_data:
				var file_path := str(file_name)
				if file_path.ends_with(".png"):
					var texture := load(ART_ROOT + file_path)
					if texture is Texture2D:
						artwork[file_path.trim_suffix(".png")] = texture
	for cue in SFX_CUES:
		var cue_id := str(cue)
		var stream_path: String = SFX_ROOT + cue_id + ".ogg"
		if ResourceLoader.exists(stream_path): sfx_streams[cue_id] = load(stream_path)
	set_process(true)
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	message_clock = maxf(0.0, message_clock - delta)
	if mode != "battle":
		queue_redraw()
		return
	if paused or draft_active:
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
			_spawn_vfx("banner_victory", Vector2(360, 670), 2.2, Vector2(360, 112))
			_play_sfx("victory", -5.0, 1000)
		else:
			mana += 22.0
			_open_draft()
		message_clock = 4.0
	queue_redraw()

func _draw() -> void:
	if mode == "title":
		_draw_title_mobile()
	else:
		_draw_battle_mobile()

func _draw_backdrop_mobile() -> void:
	draw_rect(Rect2(0, 0, 720, 1560), Color("101a22"))
	for i in range(9):
		var y := 160.0 + i * 118.0
		var offset := float((i * 73) % 150)
		draw_polygon(PackedVector2Array([Vector2(0, y + 74), Vector2(105 + offset, y - 58), Vector2(275 + offset, y + 74)]), PackedColorArray([Color("1c3036")]))
		draw_polygon(PackedVector2Array([Vector2(400 + offset * 0.25, y + 74), Vector2(540 + offset * 0.35, y - 70), Vector2(720, y + 74)]), PackedColorArray([Color("1b2c34")]))
	draw_rect(Rect2(0, BOARD_TOP, 720, BOARD_BOTTOM - BOARD_TOP), Color("27372e"))
	draw_rect(Rect2(0, 960, 720, 600), Color("121d23"))

func _draw_title_mobile() -> void:
	_draw_backdrop_mobile()
	_draw_text(Vector2(360, 103), "WASTELAND WARDENS", 31, Color("f1d09b"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(360, 145), "A SURVIVAL TOWER DEFENSE", 17, Color("a8c0c2"), HORIZONTAL_ALIGNMENT_CENTER)
	var title_art := artwork.get("title_key_art") as Texture2D
	if title_art != null:
		_draw_texture_cover(title_art, Rect2(0, 195, 720, 405))
		draw_rect(Rect2(0, 195, 720, 405), Color(0.02, 0.04, 0.05, 0.12))
	_draw_panel(Rect2(38, 650, 644, 565), Color("172832"))
	_draw_text(Vector2(360, 728), "CHỐNG LẠI ĐÀN XÁC SỐNG", 25, Color("f0d29c"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(360, 784), "12 đợt • 3 boss • chọn chiến thuật mỗi đợt", 20, Color("a8c0c2"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(360, 860), "Bắt đầu với một tháp. Gọi thêm đơn vị bằng Mana,", 19, Color("e1e2d8"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(360, 895), "đặt chúng trên chiến trường và chọn một nâng cấp", 19, Color("e1e2d8"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(360, 930), "sau khi đẩy lui từng đợt quái.", 19, Color("e1e2d8"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(80, 1370, 560, 94), "BẮT ĐẦU PHÒNG THỦ", Color("bd713e"))
	_draw_text(Vector2(360, 1514), "Chạm để bắt đầu", 18, Color("8fa0a2"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_battle_mobile() -> void:
	_draw_backdrop_mobile()
	_draw_header_mobile()
	_draw_field_mobile()
	_draw_tower_actions_mobile()
	_draw_shop_mobile()
	_draw_skills_mobile()
	if draft_active:
		_draw_draft_mobile()
	if paused:
		_draw_modal_mobile("TẠM DỪNG", "Chạm tiếp tục để trở lại trận chiến.", "TIẾP TỤC")
	if ended:
		_draw_modal_mobile("CHIẾN THẮNG" if victory else "THÀNH THẤT THỦ", "Đã hoàn thành %d / %d đợt  •  Hạ %d quái" % [wave, max_waves, wave_kills], "CHƠI LẠI")

func _draw_header_mobile() -> void:
	_draw_panel(Rect2(0, 0, 720, 132), Color("15242b"))
	_draw_text(Vector2(22, 48), "WASTELAND WARDENS", 22, Color("f1d09b"))
	_draw_text(Vector2(22, 76), "CHƯƠNG %d  •  ĐỢT %d / %d" % [mini(3, int(ceil(float(maxi(1, wave)) / 4.0))), wave, max_waves], 16, Color("a9bbbc"))
	var start_label := "ĐỢT %d ĐANG TỚI" % (wave + 1) if not wave_active and wave < max_waves else ("ĐỢT ĐANG DIỄN RA" if wave_active else "HOÀN TẤT")
	_draw_button(Rect2(352, 27, 210, 52), start_label, Color("ad653d"), wave_active or ended)
	_draw_button(Rect2(620, 22, 78, 62), "Ⅱ", Color("354c54"))
	_draw_text(Vector2(22, 105), "THÀNH %d%%" % int(wall_hp), 15, Color("f5e8d5"))
	_draw_bar(Rect2(112, 93, 204, 13), wall_hp / 100.0, Color("d46a52"))
	_draw_text(Vector2(354, 105), "MANA %d" % int(mana), 15, Color("f5e8d5"))
	_draw_bar(Rect2(443, 93, 182, 13), mana / 180.0, Color("60c7c5"))

func _draw_field_mobile() -> void:
	draw_rect(Rect2(0, BOARD_TOP, 720, BOARD_BOTTOM - BOARD_TOP), Color("293b30"))
	for i in range(22):
		var x := float((i * 137 + 29) % 700)
		var y := BOARD_TOP + 24.0 + float((i * 89) % 735)
		draw_line(Vector2(x, y), Vector2(x + 10.0, y - 3.0), Color("3a4a37"), 2.0)
		if i % 2 == 0:
			draw_line(Vector2(x + 5.0, y + 3.0), Vector2(x + 10.0, y + 7.0), Color("354632"), 2.0)
	if selected_tower >= 0:
		draw_rect(Rect2(24, DEPLOY_TOP, 672, DEPLOY_BOTTOM - DEPLOY_TOP), Color(0.35, 0.7, 0.4, 0.055))
		draw_rect(Rect2(24, DEPLOY_TOP, 672, DEPLOY_BOTTOM - DEPLOY_TOP), Color(0.75, 0.85, 0.56, 0.32), false, 2.0)
	for tower in towers:
		_draw_tower_mobile(tower)
	var wall_asset := "wall_state_100"
	if wall_hp <= 25.0: wall_asset = "fortress_wall_25"
	elif wall_hp <= 50.0: wall_asset = "fortress_wall_50"
	elif wall_hp < 100.0: wall_asset = "fortress_wall_75"
	_draw_asset(wall_asset, Vector2(360, 898), Vector2(182, 154))
	var hero_asset := "hero_rush_idle"
	if rush >= 75.0: hero_asset = "hero_rush_overdrive"
	elif rush >= 30.0: hero_asset = "hero_rush_charge"
	_draw_asset(hero_asset, HERO_POS + Vector2(0, -10), Vector2(98, 126))
	_draw_text(Vector2(360, 942), "TƯỜNG THÀNH  •  PUNKO", 13, Color("dfb782"), HORIZONTAL_ALIGNMENT_CENTER)
	for e in enemies:
		_draw_enemy_mobile(e)
	for shot in shots:
		var shot_color: Color = shot.color
		draw_line(shot.pos, shot.pos - shot.dir * 17.0, Color(shot_color, 0.42), 3.0)
		_draw_asset("anim_projectile_%s_active" % str(shot.get("anim", "")), shot.pos, Vector2(46, 46), shot.dir.angle())
	for field in fields: _draw_effect(field)
	for fx in vfx: _draw_vfx(fx)
	if not message.is_empty() and message_clock > 0.0:
		_draw_panel(Rect2(86, 146, 548, 42), Color("122129"))
		_draw_text(Vector2(360, 174), message, 14, Color("f1dfc3"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_enemy_mobile(e: Dictionary) -> void:
	var p: Vector2 = e.pos
	var asset_id := str(BOSS_ART.get(str(e.kind), "")) if e.boss else str(ENEMY_ART.get(str(e.kind), "enemy_goblin"))
	if e.boss:
		draw_circle(p, 48, Color(0.8, 0.35, 0.2, 0.2))
		_draw_asset(asset_id, p + Vector2(0, -58), Vector2(180, 164))
		_draw_bar(Rect2(p.x - 42, p.y - 98, 84, 8), float(e.hp) / float(e.max_hp), Color("e56851"))
	else:
		_draw_enemy_sprite(asset_id, p + Vector2(0, -40), Vector2(102, 92))
		if e.hp < e.max_hp: _draw_bar(Rect2(p.x - 24, p.y - 75, 48, 6), float(e.hp) / float(e.max_hp), Color("df7060"))
	if e.burn > 0.0: draw_circle(p + Vector2(0, -24), 5, Color("ff914b"))
	if e.slow > 0.0: draw_arc(p, 25, 0, TAU, 24, Color("79deeb"), 3.0)

func _draw_enemy_sprite(asset_id: String, center: Vector2, box: Vector2) -> void:
	if not artwork.has(asset_id): return
	var texture := artwork[asset_id] as Texture2D
	if texture == null: return
	var native := texture.get_size()
	var source := Rect2(Vector2.ZERO, native)
	if asset_id == "enemy_goblin": source.size.x = native.x * 0.5
	elif asset_id == "enemy_hound": source.size.x = native.x * 0.49
	var scale := minf(box.x / source.size.x, box.y / source.size.y)
	var dest_size := source.size * scale
	draw_texture_rect_region(texture, Rect2(center - dest_size * 0.5, dest_size), source, Color.WHITE)

func _draw_tower_mobile(t: Dictionary) -> void:
	var p: Vector2 = t.pos
	var art_id: String = TOWER_EVO_ART[t.kind] if t.level >= 3 else TOWER_ART[t.kind]
	var idle_bob := sin(elapsed * 2.0 + float(t.id) * 1.7) * 2.2
	var flash := clampf(float(t.get("flash", 0.0)) / 0.14, 0.0, 1.0)
	_draw_shadow_oval(p + Vector2(3, 11), Vector2(31, 7), Color(0.04, 0.07, 0.05, 0.46))
	_draw_asset(art_id, p + Vector2(0, -18 + idle_bob + flash * 2.5), Vector2(126, 126))
	if flash > 0.0:
		var aim: Vector2 = t.get("aim", Vector2.UP)
		var muzzle := p + Vector2(0, -18 + idle_bob) + aim * 32.0
		draw_circle(muzzle, 4.0 + flash * 7.0, Color(1.0, 0.78, 0.35, flash))
		draw_line(muzzle - aim * 5.0, muzzle + aim * 12.0, Color(1.0, 0.92, 0.68, flash), 3.0)
	if t.level > 1: _draw_text(p + Vector2(0, 42), "★ %d" % t.level, 13, Color("f5dd87"), HORIZONTAL_ALIGNMENT_CENTER)
	if t.hp < t.max_hp: _draw_bar(Rect2(p.x - 28, p.y - 43, 56, 6), t.hp / t.max_hp, Color("75d091"))

func _draw_tower_actions_mobile() -> void:
	_draw_panel(Rect2(16, 946, 688, 82), Color("17252c"))
	var tower := _tower_by_id(selected_entity)
	if tower.is_empty():
		var hint := "Chọn thẻ, rồi chạm trực tiếp lên bãi cỏ để gọi tháp." if selected_tower < 0 else "%s đã chọn  •  chạm bãi cỏ để đặt." % TOWER_NAMES_MOBILE[selected_tower]
		_draw_text(Vector2(30, 997), hint, 19, Color("e6d5b8"))
	else:
		_draw_text(Vector2(28, 981), "%s  •  Cấp %d" % [TOWER_NAMES_MOBILE[tower.kind], tower.level], 18, Color("f3d9a2"))
		_draw_text(Vector2(28, 1012), "Chọn Nâng hoặc Thu hồi", 16, Color("9cadaa"))
		_draw_button(Rect2(390, 960, 142, 55), "NÂNG", Color("627955"))
		_draw_button(Rect2(548, 960, 144, 55), "BÁN", Color("725344"))

func _draw_shop_mobile() -> void:
	_draw_panel(Rect2(8, 1036, 704, 230), Color("17252c"))
	_draw_text(Vector2(22, 1067), "THẺ TRIỆU HỒI", 20, Color("edcf9d"))
	_draw_button(Rect2(566, 1046, 58, 42), "‹", Color("354c54"))
	_draw_text(Vector2(641, 1074), "%d / 3" % (tower_page + 1), 16, Color("d7d8cc"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(668, 1046, 40, 42), "›", Color("354c54"))
	for col in range(3):
		var tower_id := tower_page * 3 + col
		var x := 14.0 + float(col) * 234.0
		var y := 1093.0
		var rect := Rect2(x, y, 224, 158)
		var chosen := selected_tower == tower_id
		_draw_panel(rect, Color("544c3a") if chosen else Color("26373b"))
		_draw_asset(TOWER_ART[tower_id], Vector2(x + 66, y + 69), Vector2(118, 112))
		_draw_text(Vector2(x + 120, y + 59), TOWER_NAMES_MOBILE[tower_id], 18, Color("f1eee1"))
		_draw_text(Vector2(x + 120, y + 91), "%d Mana" % TOWER_COSTS[tower_id], 17, Color("8ed4c0"))
		if chosen: draw_rect(rect, Color("f2d08d"), false, 3.0)

func _draw_skills_mobile() -> void:
	_draw_panel(Rect2(8, 1274, 704, 276), Color("17252c"))
	_draw_text(Vector2(20, 1308), "PHÉP", 20, Color("edcf9d"))
	_draw_button(Rect2(566, 1285, 58, 42), "‹", Color("354c54"))
	_draw_text(Vector2(641, 1313), "%d / 2" % (skill_page + 1), 16, Color("d7d8cc"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(668, 1285, 40, 42), "›", Color("354c54"))
	for col in range(4):
		var skill := skill_page * 4 + col
		var x := 8.0 + float(col) * 178.0
		var rect := Rect2(x, 1334, 170, 200)
		_draw_panel(rect, Color("313b43") if selected_skill == skill else Color("253239"))
		_draw_card(SKILL_IDS[skill], Rect2(x + 10, 1342, 150, 105))
		_draw_text(Vector2(x + 85, 1471), SKILL_NAMES[skill], 18, Color("eee5d6"), HORIZONTAL_ALIGNMENT_CENTER)
		var label := "%d Mana" % SKILL_COSTS[skill] if cooldowns[skill] <= 0.0 else "%.0fs" % cooldowns[skill]
		_draw_text(Vector2(x + 85, 1507), label, 16, Color("90d3c6"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_draft_mobile() -> void:
	draw_rect(Rect2(0, 0, 720, 1560), Color(0.02, 0.035, 0.04, 0.88))
	_draw_panel(Rect2(28, 460, 664, 690), Color("1b2a2d"))
	_draw_text(Vector2(360, 518), "CHỌN NÂNG CẤP", 31, Color("f0ce92"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(360, 554), "Phần thưởng sau đợt %d — chọn một" % wave, 19, Color("d4ded7"), HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(draft_options.size()):
		var option: Dictionary = draft_options[i]
		var rect := Rect2(54, 578.0 + i * 184.0, 612, 150)
		_draw_panel(rect, Color("354944"))
		_draw_asset(str(option.get("art", "")), Vector2(138, rect.position.y + 73), Vector2(112, 112))
		_draw_text(Vector2(218, rect.position.y + 58), str(option.title), 23, Color("f4d99f"))
		_draw_text(Vector2(218, rect.position.y + 97), str(option.description), 18, Color("e0e3d8"))
		_draw_text(Vector2(658, rect.position.y + 127), "›", 28, Color("f3cf8c"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_modal_mobile(title: String, body: String, button: String) -> void:
	draw_rect(Rect2(0, 0, 720, 1560), Color(0.02, 0.04, 0.05, 0.82))
	_draw_panel(Rect2(58, 588, 604, 352), Color("1c2d34"))
	_draw_asset("banner_victory" if victory else "banner_defeat", Vector2(360, 674), Vector2(360, 92))
	_draw_text(Vector2(360, 766), title, 32, Color("f0ce92"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_text(Vector2(360, 809), body, 17, Color("d4ded7"), HORIZONTAL_ALIGNMENT_CENTER)
	_draw_button(Rect2(128, 846, 464, 66), button, Color("ad653d"))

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
			if tower.is_empty(): draw_arc(pos + Vector2(0, 2), 22, 0, TAU, 36, Color("c7a96f"), 2.0)
			else: _draw_tower(tower)
	_draw_panel(Rect2(388, 548, 150, 45), Color("36454a"))
	var wall_asset := "wall_state_100"
	if wall_hp <= 25.0: wall_asset = "fortress_wall_25"
	elif wall_hp <= 50.0: wall_asset = "fortress_wall_50"
	elif wall_hp < 100.0: wall_asset = "fortress_wall_75"
	_draw_asset(wall_asset, Vector2(464, 555), Vector2(150, 100))
	var hero_asset := "hero_rush_idle"
	if rush >= 75.0: hero_asset = "hero_rush_overdrive"
	elif rush >= 30.0: hero_asset = "hero_rush_charge"
	_draw_asset(hero_asset, Vector2(464, 508), Vector2(68, 92))
	_draw_text(Vector2(464, 580), "PUNKO", 11, Color("f0d59f"), HORIZONTAL_ALIGNMENT_CENTER)
	for e in enemies: _draw_enemy(e)
	for shot in shots:
		var color: Color = shot.color
		draw_line(shot.pos, shot.pos - shot.dir * 12.0, Color(color, 0.28), 2.0)
		_draw_asset("anim_projectile_%s_active" % str(shot.get("anim", "")), shot.pos, Vector2(38, 38), shot.dir.angle())
	for field in fields: _draw_effect(field)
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

func _draw_asset(asset_id: String, center: Vector2, box: Vector2, rotation := 0.0, modulate := Color.WHITE) -> void:
	if asset_id.is_empty() or not artwork.has(asset_id): return
	var texture := artwork[asset_id] as Texture2D
	if texture == null: return
	var native := texture.get_size()
	var source := Rect2(Vector2.ZERO, native)
	if asset_id == "tower_pyromancer": source.size.x = native.x * 0.4
	elif asset_id == "tower_ninja": source.size.x = native.x * 0.48
	var scale := minf(box.x / source.size.x, box.y / source.size.y)
	draw_set_transform(center, rotation, Vector2(scale, scale))
	draw_texture_rect_region(texture, Rect2(-source.size * 0.5, source.size), source, modulate)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_texture_cover(texture: Texture2D, rect: Rect2) -> void:
	var source_size := texture.get_size()
	var source := Rect2(Vector2.ZERO, source_size)
	var target_ratio := rect.size.x / rect.size.y
	var source_ratio := source_size.x / source_size.y
	if source_ratio > target_ratio:
		source.size.x = source_size.y * target_ratio
		source.position.x = (source_size.x - source.size.x) * 0.5
	else:
		source.size.y = source_size.x / target_ratio
		source.position.y = (source_size.y - source.size.y) * 0.5
	draw_texture_rect_region(texture, rect, source, Color.WHITE)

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
	var asset_id := str(fx.asset)
	var frames: Array = fx.get("frames", [])
	if not frames.is_empty():
		var frame_index := mini(frames.size() - 1, int(progress * frames.size()))
		asset_id = str(frames[frame_index])
		alpha = 1.0 if frame_index < frames.size() - 1 else clampf((1.0 - progress) * frames.size(), 0.0, 1.0)
	var color: Color = fx.get("color", Color.WHITE)
	color.a = 0.16 * alpha
	draw_circle(p, 18.0 + progress * 28.0, color)
	var box: Vector2 = fx.get("box", Vector2(82, 82))
	var scale := 0.92 + progress * 0.08
	_draw_asset(asset_id, p, box * scale, float(fx.get("rotation", 0.0)), Color(1.0, 1.0, 1.0, alpha))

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
	_draw_text(rect.get_center() + Vector2(0, 7), label, 20, Color("f6ebd9"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_text(pos: Vector2, text: String, size: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var text_pos := pos
	var text_width := ui_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if align == HORIZONTAL_ALIGNMENT_CENTER: text_pos.x -= text_width * 0.5
	elif align == HORIZONTAL_ALIGNMENT_RIGHT: text_pos.x -= text_width
	draw_string(ui_font, text_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw_bar(rect: Rect2, ratio: float, color: Color) -> void:
	draw_rect(rect, Color("283337"))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * clampf(ratio, 0.0, 1.0), rect.size.y)), color)

func _draw_shadow_oval(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for i in range(18):
		var angle := TAU * float(i) / 18.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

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
		if Rect2(80, 1370, 560, 94).has_point(p): _start_game()
		queue_redraw()
		return
	if ended:
		if Rect2(128, 846, 464, 66).has_point(p): _start_game()
		queue_redraw()
		return
	if draft_active:
		for i in range(draft_options.size()):
			var draft_rect := Rect2(54, 578.0 + i * 184.0, 612, 150)
			if draft_rect.has_point(p):
				_choose_draft(i)
				break
		queue_redraw()
		return
	if paused:
		if Rect2(128, 846, 464, 66).has_point(p): paused = false
		queue_redraw()
		return
	if Rect2(620, 22, 78, 62).has_point(p):
		paused = true
		queue_redraw()
		return
	if Rect2(352, 27, 210, 52).has_point(p) and not wave_active and wave < max_waves:
		_start_wave()
		queue_redraw()
		return
	if Rect2(390, 960, 142, 55).has_point(p):
		_upgrade_selected()
		queue_redraw()
		return
	if Rect2(548, 960, 144, 55).has_point(p):
		_sell_selected()
		queue_redraw()
		return
	if p.y >= 1046 and p.y < 1088 and p.x >= 566:
		if p.x < 630:
			tower_page = (tower_page + 2) % 3
			selected_tower = -1
		elif p.x >= 668:
			tower_page = (tower_page + 1) % 3
			selected_tower = -1
		queue_redraw()
		return
	if p.y >= 1285 and p.y < 1327 and p.x >= 566:
		if p.x < 630:
			skill_page = 1 - skill_page
			selected_skill = -1
		elif p.x >= 668:
			skill_page = 1 - skill_page
			selected_skill = -1
		queue_redraw()
		return
	if p.y >= 1334 and p.y < 1534 and p.x < 720:
		var col := clampi(int(p.x / 178.0), 0, 3)
		var skill := skill_page * 4 + col
		if cooldowns[skill] <= 0.0 and mana >= SKILL_COSTS[skill]:
			selected_skill = skill
			selected_tower = -1
			selected_entity = -1
			message = "Chạm chiến trường để dùng %s." % SKILL_NAMES[skill]
			message_clock = 2.2
		else:
			message = "Chưa đủ Mana hoặc kỹ năng đang hồi."
			message_clock = 2.2
		queue_redraw()
		return
	if p.y >= 1093 and p.y < 1251 and p.x < 720:
		var col := clampi(int((p.x - 14.0) / 234.0), 0, 2)
		selected_tower = tower_page * 3 + col
		selected_skill = -1
		selected_entity = -1
		message = "%s đã chọn. Chạm trực tiếp bãi cỏ để đặt." % TOWER_NAMES_MOBILE[selected_tower]
		message_clock = 2.8
		queue_redraw()
		return
	if p.x >= BOARD_LEFT and p.x <= BOARD_RIGHT and p.y >= BOARD_TOP and p.y <= BOARD_BOTTOM:
		if selected_skill >= 0:
			_cast_skill(selected_skill, p)
			selected_skill = -1
			queue_redraw()
			return
		if selected_tower >= 0:
			if p.y < DEPLOY_TOP or p.y > DEPLOY_BOTTOM:
				message = "Đặt tháp trên bãi cỏ, tránh khu tường thành."
				message_clock = 2.0
			else:
				_place_tower_at(p)
		else:
			var existing := _nearest_tower(p, 72.0)
			if not existing.is_empty():
				selected_entity = existing.id
				selected_tower = -1
				message = "%s • Cấp %d" % [TOWER_NAMES_MOBILE[existing.kind], existing.level]
				message_clock = 2.0
		queue_redraw()

func _start_game() -> void:
	mode = "battle"; paused = false; ended = false; victory = false; wave = 0
	wall_hp = 100.0; mana = 130.0; rush = 0.0; selected_tower = -1; selected_skill = -1; selected_entity = -1
	enemies.clear(); towers.clear(); shots.clear(); fields.clear(); vfx.clear(); spawn_queue.clear(); wave_kills = 0; next_id = 1
	drop_cycle = 0; rush_ready_played = false; draft_active = false; draft_options.clear()
	tower_damage_bonus = 1.0; tower_speed_bonus = 1.0
	tower_page = 0; skill_page = 0
	cooldowns.fill(0.0); wave_active = false; message = "Đợt đầu đang tới. Thêm tháp và dùng kỹ năng để sống sót."; message_clock = 4.0
	_seed_tower(1, Vector2(360.0, 610.0))
	_start_wave()

func _seed_tower(kind: int, pos: Vector2) -> void:
	towers.append({"id":_id(), "kind":kind, "pos":pos, "lane":_lane_for_x(pos.x), "hp":130.0, "max_hp":130.0, "level":1, "cool":0.4, "prod":2.0, "shield":0.0})

func _start_wave() -> void:
	if wave_active or ended or paused or draft_active or wave >= max_waves: return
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
	_play_sfx("wave", -5.0, 350)

func _open_draft() -> void:
	draft_active = true
	draft_options.clear()
	var choices: Array[Dictionary] = [
		{"id":"damage", "title":"Lõi hủy diệt", "description":"Tất cả tháp gây thêm 18% sát thương.", "art":"tower_iron_golem"},
		{"id":"speed", "title":"Tinh thể tăng tốc", "description":"Tất cả tháp tấn công nhanh hơn 12%.", "art":"tower_electromancer"},
		{"id":"mana", "title":"Kho Mana", "description":"Nhận ngay 55 Mana để gọi thêm tháp.", "art":"tower_mana_crystal"},
		{"id":"repair", "title":"Gia cố thành", "description":"Hồi lại tối đa 35 điểm tường thành.", "art":"wall_state_100"},
		{"id":"recharge", "title":"Hồi phục phép", "description":"Hồi toàn bộ phép và nhận thêm 25 Mana.", "art":"skill_lightning"},
		{"id":"reinforce", "title":"Giáp tháp", "description":"Tăng 30 máu cho mọi tháp đang có.", "art":"tower_cannon"},
	]
	for i in range(3):
		var pick := randi_range(0, choices.size() - 1)
		draft_options.append(choices.pop_at(pick))
	message = "Chọn một nâng cấp trước đợt tiếp theo."
	message_clock = 4.0

func _choose_draft(index: int) -> void:
	if index < 0 or index >= draft_options.size(): return
	var choice: Dictionary = draft_options[index]
	match str(choice.id):
		"damage": tower_damage_bonus += 0.18
		"speed": tower_speed_bonus = minf(1.6, tower_speed_bonus + 0.12)
		"mana": mana = minf(999.0, mana + 55.0)
		"repair": wall_hp = minf(100.0, wall_hp + 35.0)
		"recharge":
			cooldowns.fill(0.0)
			mana = minf(999.0, mana + 25.0)
		"reinforce":
			for tower in towers:
				tower.max_hp += 30.0
				tower.hp = minf(tower.max_hp, tower.hp + 30.0)
	draft_active = false
	message = "%s đã áp dụng. Chạm GỌI ĐỢT để tiếp tục." % str(choice.title)
	message_clock = 3.0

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
	var spawn_pos := Vector2(LANES[lane], 178.0)
	enemies.append({"id": _id(), "kind": kind, "lane": lane, "pos": spawn_pos, "hp": hp, "max_hp": hp, "speed": speed, "damage": damage, "cool": 0.0, "slow": 0.0, "burn": 0.0, "burn_clock": 0.0, "boss": boss, "color": color})
	if boss:
		_spawn_vfx("banner_boss_warning", Vector2(360, 218), 1.8, Vector2(420, 104))
		_spawn_enemy_attack({"kind": kind, "boss": true}, spawn_pos + Vector2(0, 34), "hit")

func _update_towers(dt: float) -> void:
	for t in towers:
		t.flash = maxf(0.0, float(t.get("flash", 0.0)) - dt)
		t.cool -= dt
		if t.kind == 8:
			t.prod -= dt
			if t.prod <= 0.0: mana += 7.0; t.prod = 3.0
		if t.kind == 7:
			t.cool = minf(t.cool, 0.0)
			if t.cool <= 0.0:
				var healed := false
				if wall_hp < 100.0:
					wall_hp = minf(100.0, wall_hp + 2.0 * t.level)
					healed = true
				for other in towers:
					if other.id != t.id and other.hp < other.max_hp and t.pos.distance_to(other.pos) < 260.0:
						other.hp = minf(other.max_hp, other.hp + 4.0 * t.level)
						healed = true
				if healed: _spawn_sequence("anim_projectile_cleric_heal", t.pos, 0.72, Vector2(88, 82), {0: "skill_shield", 2: "hit"})
				t.cool = 1.8
			continue
		if t.cool > 0.0: continue
		var target := _nearest_enemy(t.pos, 250.0 + t.level * 15.0)
		if target.is_empty(): continue
		var kind: int = t.kind
		if kind == 0:
			if t.pos.distance_to(target.pos) < 85.0:
				for e in enemies:
					if t.pos.distance_to(e.pos) < 105.0: _damage_enemy(e.id, 25.0 * t.level * tower_damage_bonus, "earth")
				t.flash = 0.14
				t.aim = (target.pos - t.pos).normalized()
				fields.append({"type":"slam", "pos":t.pos, "radius":85.0, "time":0.25, "duration":0.25, "color":Color("f0bd60")})
				_spawn_sequence("anim_projectile_iron_slam", t.pos, 0.64, Vector2(100, 90), {0: "shot_melee", 2: "hit"})
				t.cool = 1.45 / tower_speed_bonus
			else: t.cool = 0.3 / tower_speed_bonus
			continue
		var dmg: float = [27.0, 38.0, 22.0, 23.0, 18.0, 19.0, 31.0, 0.0, 0.0][kind] * (1.0 + (t.level - 1) * 0.48) * tower_damage_bonus
		var interval: float = [1.1, 1.6, 0.95, 1.15, 1.0, 0.7, 1.25, 1.8, 3.0][kind] / tower_speed_bonus
		if kind == 8: continue
		var color: Color = [Color("bfc0bd"), Color("e5a45a"), Color("ff7844"), Color("63d8e1"), Color("8be5ed"), Color("efe0a8"), Color("bb76e9"), Color("fff0b0"), Color("69d5db")][kind]
		t.flash = 0.14
		t.aim = (target.pos - t.pos).normalized()
		_spawn_projectile_cast(kind, t.pos)
		shots.append({"pos":t.pos, "target":target.id, "dir":Vector2.RIGHT, "speed":330.0, "damage":dmg, "kind":kind, "level":t.level, "color":color, "time":1.5, "anim":str(SHOT_ANIM_IDS.get(kind, ""))})
		t.cool = interval

func _update_hero(dt: float) -> void:
	hero_clock -= dt
	if hero_clock > 0: return
	var target := _nearest_enemy(HERO_POS, 740.0)
	if target.is_empty(): return
	_spawn_projectile_cast(-1, HERO_POS)
	shots.append({"pos":HERO_POS, "target":target.id, "dir":Vector2.UP, "speed":500.0, "damage":20.0, "kind":-1, "color":Color("ffdc83"), "time":1.5, "anim":str(SHOT_ANIM_IDS.get(-1, ""))})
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
			_spawn_projectile_impact(s, target.pos)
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
				_spawn_enemy_attack(e, e.pos, "hit")
				e.cool = 0.9
			if e.kind == "bomber":
				for t in towers:
					if t.pos.distance_to(blocker.pos) < 120.0: t.hp -= 45.0
				e.hp = 0.0
		else:
			var speed: float = e.speed * (0.55 if e.slow > 0.0 else 1.0)
			e.pos.y += speed * dt
			if e.pos.y >= WALL_Y:
				wall_hp = maxf(0.0, wall_hp - e.damage)
				if e.kind == "bomber": wall_hp = maxf(0.0, wall_hp - 12.0)
				_spawn_enemy_attack(e, Vector2(360, WALL_Y), "wall")
				e.hp = 0.0
		if e.hp <= 0.0:
			if not e.has("death_fx"):
				e.death_fx = true
				_spawn_death_sequence(e.pos, 1.0 if not e.boss else 1.4, Vector2(100, 78) if not e.boss else Vector2(155, 120))
				_spawn_vfx(DROP_ART[drop_cycle % DROP_ART.size()], e.pos + Vector2(10, 16), 0.9, Vector2(34, 34))
				drop_cycle += 1
				if e.pos.y < WALL_Y:
					mana += 4.0
					var previous_rush := rush
					rush = minf(100.0, rush + 5.0)
					if previous_rush < 75.0 and rush >= 75.0 and not rush_ready_played:
						_play_sfx("rush", -5.0, 700)
						rush_ready_played = true
					wave_kills += 1
		if wall_hp <= 0.0 and not ended:
			ended = true; victory = false; wave_active = false; message = "Tường thành đã sụp đổ."; message_clock = 10.0
			_spawn_vfx("banner_defeat", Vector2(360, 670), 2.2, Vector2(360, 112))
			_play_sfx("defeat", -4.0, 1000)
	enemies = enemies.filter(func(e): return e.hp > 0.0)
	for t in towers:
		if t.hp <= 0.0 and not t.has("death_fx"):
			t.death_fx = true
			_spawn_death_sequence(t.pos, 0.95, Vector2(90, 72))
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
		fields.append({"type":"snowball", "pos":Vector2(p.x, WALL_Y - 18.0), "radius":45.0, "time":2.3, "duration":2.3, "color":Color("bdeefa")})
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
	_spawn_sequence("anim_skill_%s" % SKILL_ANIM_IDS[skill], fx_pos, 1.2, Vector2(145, 125), {0: "skill_%s" % SKILL_ANIM_IDS[skill], 2: "hit"})
	mana -= SKILL_COSTS[skill]; cooldowns[skill] = cd
	message = "%s!" % SKILL_NAMES[skill]; message_clock = 2.0

func _place_tower_at(pos: Vector2) -> void:
	if selected_tower < 0 or selected_tower >= 9: return
	for tower in towers:
		if tower.pos.distance_to(pos) < 82.0:
			message = "Chừa khoảng trống giữa các tháp."
			message_clock = 1.8
			return
	var cost: int = TOWER_COSTS[selected_tower]
	if mana < cost: message = "Không đủ Mana để xây tháp."; message_clock = 2.0; return
	mana -= cost
	towers.append({"id":_id(), "kind":selected_tower, "pos":pos, "lane":_lane_for_x(pos.x), "hp":100.0, "max_hp":100.0, "level":1, "cool":0.25, "prod":2.0, "shield":0.0})
	_spawn_vfx("fx_fireball_cast", pos, 0.7, Vector2(70, 58))
	_play_sfx("place", -5.0, 100)
	selected_entity = towers[-1].id
	message = "%s đã dựng." % TOWER_NAMES[selected_tower]; message_clock = 1.8
	selected_tower = -1

func _upgrade_selected() -> void:
	var t := _tower_by_id(selected_entity)
	if t.is_empty(): return
	if t.level >= 3: message = "Tháp đã đạt cấp tối đa."; message_clock = 2.0; return
	var cost: int = int(TOWER_COSTS[t.kind] * t.level * 0.7)
	if mana < cost: message = "Cần %d Mana để nâng cấp." % cost; message_clock = 2.0; return
	mana -= cost; t.level += 1; t.max_hp += 30.0; t.hp = minf(t.max_hp, t.hp + 30.0)
	_spawn_vfx("fx_shield_active", t.pos, 0.8, Vector2(82, 70))
	_play_sfx("upgrade", -5.0, 180)
	message = "%s lên cấp %d." % [TOWER_NAMES[t.kind], t.level]; message_clock = 2.0

func _sell_selected() -> void:
	for i in range(towers.size()):
		if towers[i].id == selected_entity:
			mana += int(TOWER_COSTS[towers[i].kind] * 0.45)
			_spawn_vfx("fx_snowball_climax", towers[i].pos, 0.65, Vector2(72, 60))
			_play_sfx("sell", -6.0, 180)
			towers.remove_at(i); selected_entity = -1; message = "Đã thu hồi tháp."; message_clock = 2.0; return

func _damage_enemy(id: int, amount: float, _type: String) -> void:
	var e := _enemy_by_id(id)
	if e.is_empty(): return
	e.hp -= amount

func _play_sfx(cue: String, volume_db := -6.0, cooldown_msec := 75) -> void:
	var stream := sfx_streams.get(cue) as AudioStream
	var audio_owner := get_node_or_null("/root/Sfx")
	if stream != null and audio_owner != null and audio_owner.has_method("play_custom"):
		audio_owner.call("play_custom", cue, stream, volume_db, cooldown_msec)

func _spawn_vfx(asset_id: String, pos: Vector2, duration: float, box: Vector2, color := Color.WHITE) -> void:
	if asset_id.is_empty() or not artwork.has(asset_id): return
	vfx.append({"asset": asset_id, "pos": pos, "time": duration, "duration": duration, "box": box, "color": color})
	if vfx.size() > 80: vfx.pop_front()

func _spawn_sequence(prefix: String, pos: Vector2, duration: float, box: Vector2, cues: Dictionary = {}) -> void:
	var frames: Array[String] = []
	for phase in ["cast", "active", "climax", "aftermath"]:
		frames.append("%s_%s" % [prefix, phase])
	_spawn_frame_sequence(frames, pos, duration, box, cues)

func _spawn_frame_sequence(frame_ids: Array, pos: Vector2, duration: float, box: Vector2, cues: Dictionary = {}) -> void:
	var frames: Array[String] = []
	for raw_id in frame_ids:
		var asset_id := str(raw_id)
		if artwork.has(asset_id): frames.append(asset_id)
	if frames.is_empty(): return
	vfx.append({"asset": frames[0], "frames": frames, "frame_index": 0, "cues": cues.duplicate(), "pos": pos, "time": duration, "duration": duration, "box": box, "color": Color.WHITE})
	if vfx.size() > 80: vfx.pop_front()
	var first_cue := str(cues.get(0, ""))
	if not first_cue.is_empty(): _play_sfx(first_cue)

func _spawn_projectile_cast(kind: int, pos: Vector2) -> void:
	var anim_id := str(SHOT_ANIM_IDS.get(kind, ""))
	if anim_id.is_empty(): return
	var cast_sfx := str(SHOT_SFX_IDS.get(kind, "shot_melee"))
	_spawn_frame_sequence(["anim_projectile_%s_cast" % anim_id, "anim_projectile_%s_active" % anim_id], pos, 0.22, Vector2(46, 46), {0: cast_sfx})

func _spawn_projectile_impact(shot: Dictionary, pos: Vector2) -> void:
	var anim_id := str(shot.get("anim", ""))
	if anim_id.is_empty(): return
	_spawn_frame_sequence(["anim_projectile_%s_climax" % anim_id, "anim_projectile_%s_aftermath" % anim_id], pos, 0.34, Vector2(76, 70), {0: "hit"})

func _spawn_enemy_attack(enemy: Dictionary, pos: Vector2, impact_cue: String) -> void:
	var anim_id := str(ATTACK_ANIM_IDS.get(str(enemy.get("kind", "goblin")), "goblin"))
	var cues := {2: impact_cue}
	if bool(enemy.get("boss", false)): cues[0] = "boss"
	var box := Vector2(150, 125) if bool(enemy.get("boss", false)) else Vector2(92, 82)
	_spawn_sequence("anim_attack_%s" % anim_id, pos, 0.82, box, cues)

func _spawn_death_sequence(pos: Vector2, duration: float, box: Vector2) -> void:
	_spawn_frame_sequence(["anim_death_impact", "anim_death_smoke", "anim_death_echo", "anim_death_bone"], pos, duration, box, {0: "death"})

func _update_vfx(dt: float) -> void:
	for fx in vfx:
		fx.time -= dt
		var frames: Array = fx.get("frames", [])
		if frames.is_empty(): continue
		var progress := clampf(1.0 - float(fx.time) / maxf(0.1, float(fx.duration)), 0.0, 1.0)
		var frame_index := mini(frames.size() - 1, int(progress * frames.size()))
		var previous_index := int(fx.get("frame_index", 0))
		if frame_index != previous_index:
			fx.frame_index = frame_index
			var cue := str(fx.get("cues", {}).get(frame_index, ""))
			if not cue.is_empty(): _play_sfx(cue)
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

func _lane_for_x(x: float) -> int:
	var lane := 0
	var nearest := INF
	for i in range(LANES.size()):
		var distance := absf(x - LANES[i])
		if distance < nearest:
			nearest = distance
			lane = i
	return lane

func _id() -> int:
	var out := next_id; next_id += 1; return out
