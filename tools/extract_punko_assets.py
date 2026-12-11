from __future__ import annotations

from collections import deque
from pathlib import Path
import json
import math

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SHEETS = ROOT / 'assets/wasteland/sheets'
RUNTIME = ROOT / 'assets/wasteland/runtime'

# Boxes use source-sheet pixels. Existing static cutouts are retained for cards,
# character portraits, and compatibility; the animation tables below add the
# individual frames used by the Wasteland renderer.
ASSETS: dict[str, tuple[str, tuple[int, int, int, int]]] = {
    'title_key_art': ('01_title_key_art.png', (0, 0, 2720, 1530)),
    'hero_idle': ('02_model_sprite_sheet_part1.png', (95, 300, 325, 610)),
    'fortress_wall': ('02_model_sprite_sheet_part1.png', (1430, 300, 2030, 610)),
    'boss_mecha_colossus': ('02_model_sprite_sheet_part1.png', (2180, 300, 2620, 850)),
    'tower_cannon': ('02_model_sprite_sheet_part1.png', (85, 805, 410, 1045)),
    'tower_iron_golem': ('02_model_sprite_sheet_part1.png', (810, 795, 1090, 1055)),
    'tower_electromancer': ('02_model_sprite_sheet_part1.png', (1440, 795, 1730, 1055)),
    'tower_cryomancer': ('02_model_sprite_sheet_part1.png', (1810, 795, 2050, 1055)),
    'enemy_goblin': ('02_model_sprite_sheet_part1.png', (90, 1260, 550, 1450)),
    'enemy_hound': ('02_model_sprite_sheet_part1.png', (680, 1260, 1230, 1450)),
    'enemy_brute': ('02_model_sprite_sheet_part1.png', (1390, 1250, 1680, 1450)),
    'enemy_wasp': ('02_model_sprite_sheet_part1.png', (1790, 1235, 2045, 1445)),
    'tower_pyromancer': ('03_model_sprite_sheet_part2.png', (90, 290, 630, 610)),
    'tower_ninja': ('03_model_sprite_sheet_part2.png', (745, 290, 1260, 610)),
    'tower_dark_mage': ('03_model_sprite_sheet_part2.png', (1340, 290, 1760, 610)),
    'tower_cleric': ('03_model_sprite_sheet_part2.png', (1840, 285, 2220, 610)),
    'tower_mana_crystal': ('03_model_sprite_sheet_part2.png', (2290, 285, 2640, 610)),
    'tower_iron_golem_evo': ('04_evo_lv5_towers.png', (80, 210, 850, 610)),
    'tower_cannon_evo': ('04_evo_lv5_towers.png', (960, 210, 1740, 610)),
    'tower_pyromancer_evo': ('04_evo_lv5_towers.png', (1840, 210, 2640, 610)),
    'tower_electromancer_evo': ('04_evo_lv5_towers.png', (80, 650, 850, 1040)),
    'tower_cryomancer_evo': ('04_evo_lv5_towers.png', (960, 650, 1740, 1040)),
    'tower_ninja_evo': ('04_evo_lv5_towers.png', (1840, 650, 2640, 1040)),
    'tower_dark_mage_evo': ('04_evo_lv5_towers.png', (80, 1080, 850, 1450)),
    'tower_cleric_evo': ('04_evo_lv5_towers.png', (960, 1080, 1740, 1450)),
    'tower_mana_crystal_evo': ('04_evo_lv5_towers.png', (1840, 1080, 2640, 1450)),
    'skill_fireball': ('03_model_sprite_sheet_part2.png', (80, 760, 340, 1020)),
    'skill_lightning': ('03_model_sprite_sheet_part2.png', (395, 760, 665, 1020)),
    'skill_freeze_storm': ('03_model_sprite_sheet_part2.png', (720, 760, 980, 1020)),
    'skill_bubble_shield': ('03_model_sprite_sheet_part2.png', (1040, 760, 1300, 1020)),
    'skill_snowball': ('03_model_sprite_sheet_part2.png', (1360, 760, 1620, 1020)),
    'skill_arrow_volley': ('03_model_sprite_sheet_part2.png', (1680, 760, 1930, 1020)),
    'skill_fire_spin': ('03_model_sprite_sheet_part2.png', (1990, 760, 2240, 1020)),
    'skill_molotov': ('03_model_sprite_sheet_part2.png', (2310, 760, 2640, 1020)),
    'enemy_necro': ('03_model_sprite_sheet_part2.png', (90, 1240, 330, 1450)),
    'enemy_bomber': ('03_model_sprite_sheet_part2.png', (400, 1240, 670, 1450)),
    'enemy_toxic_spitter': ('03_model_sprite_sheet_part2.png', (730, 1240, 1000, 1450)),
    'boss_wasteland_warlord': ('03_model_sprite_sheet_part2.png', (1080, 1240, 1580, 1450)),
    'boss_pharaoh_colossus': ('03_model_sprite_sheet_part2.png', (1640, 1240, 2140, 1450)),
    'boss_kraken_leviathan': ('03_model_sprite_sheet_part2.png', (2200, 1240, 2650, 1450)),
    'projectile_hero_bolt': ('07_projectiles_attack_vfx.png', (235, 300, 485, 485)),
    'projectile_cannon_blast': ('07_projectiles_attack_vfx.png', (1120, 300, 1330, 485)),
    'projectile_iron_slam': ('07_projectiles_attack_vfx.png', (2040, 300, 2320, 485)),
    'projectile_fireball': ('07_projectiles_attack_vfx.png', (190, 735, 430, 920)),
    'projectile_lightning': ('07_projectiles_attack_vfx.png', (1040, 735, 1290, 920)),
    'projectile_ice_shard': ('07_projectiles_attack_vfx.png', (2120, 735, 2390, 920)),
    'projectile_shuriken': ('07_projectiles_attack_vfx.png', (150, 1160, 390, 1330)),
    'projectile_dark_void': ('07_projectiles_attack_vfx.png', (1080, 1160, 1340, 1330)),
    'projectile_cleric_heal': ('07_projectiles_attack_vfx.png', (2050, 1160, 2320, 1330)),
    'fx_fireball_cast': ('08_active_skill_animations.png', (110, 275, 355, 485)),
    'fx_lightning_climax': ('08_active_skill_animations.png', (2070, 275, 2320, 485)),
    'fx_freeze_climax': ('08_active_skill_animations.png', (820, 560, 1080, 790)),
    'fx_shield_active': ('08_active_skill_animations.png', (2070, 560, 2340, 790)),
    'fx_snowball_climax': ('08_active_skill_animations.png', (820, 850, 1080, 1080)),
    'fx_arrow_climax': ('08_active_skill_animations.png', (2070, 850, 2340, 1080)),
    'fx_fire_spin_climax': ('08_active_skill_animations.png', (820, 1140, 1080, 1375)),
    'fx_molotov_climax': ('08_active_skill_animations.png', (2070, 1140, 2340, 1375)),
    'fx_boss_attack': ('09_monster_boss_attacks.png', (1940, 985, 2210, 1195)),
    'fx_hit_impact': ('09_monster_boss_attacks.png', (765, 500, 990, 700)),
    'fx_death': ('10_final_assets_ui.png', (1000, 1150, 1275, 1345)),
    'wall_state_100': ('10_final_assets_ui.png', (1225, 270, 1575, 630)),
    'fortress_wall_75': ('10_final_assets_ui.png', (1580, 280, 1885, 630)),
    'fortress_wall_50': ('10_final_assets_ui.png', (1930, 280, 2250, 640)),
    'fortress_wall_25': ('10_final_assets_ui.png', (2305, 280, 2605, 640)),
    'drop_exp_gem': ('10_final_assets_ui.png', (990, 1345, 1090, 1425)),
    'drop_mana_orb': ('10_final_assets_ui.png', (1190, 1345, 1300, 1425)),
    'drop_gold_coin': ('10_final_assets_ui.png', (1390, 1345, 1500, 1425)),
    'drop_supply_box': ('10_final_assets_ui.png', (1605, 1345, 1715, 1425)),
    'hero_rush_idle': ('10_final_assets_ui.png', (75, 1195, 265, 1420)),
    'hero_rush_charge': ('10_final_assets_ui.png', (360, 1185, 565, 1420)),
    'hero_rush_overdrive': ('10_final_assets_ui.png', (605, 1180, 830, 1420)),
    'banner_boss_warning': ('10_final_assets_ui.png', (1830, 920, 2280, 1045)),
    'banner_victory': ('10_final_assets_ui.png', (1810, 1120, 2280, 1235)),
    'banner_defeat': ('10_final_assets_ui.png', (1800, 1320, 2270, 1460)),
}

PHASES = ('cast', 'active', 'climax', 'aftermath')
ANIMATION_CROPS: dict[str, tuple[str, tuple[int, int, int, int]]] = {}


def _box(cx: int, cy: int, width: int, height: int) -> tuple[int, int, int, int]:
    return (cx - width // 2, cy - height // 2, cx + (width + 1) // 2, cy + (height + 1) // 2)


def _register_sequence(prefix: str, sheet: str, centers: list[int], cy: int, widths: list[int], height: int) -> None:
    for phase, cx, width in zip(PHASES, centers, widths, strict=True):
        ANIMATION_CROPS[f'{prefix}_{phase}'] = (sheet, _box(cx, cy, width, height))


# Sheet 07: three hand-positioned sequence panels in each of three rows.
PROJECTILE_ROWS = {
    'hero_bolt': (0, 390), 'cannon_blast': (1, 390), 'iron_slam': (2, 390),
    'fireball': (0, 845), 'lightning': (1, 845), 'ice_shard': (2, 845),
    'shuriken': (0, 1290), 'dark_void': (1, 1290), 'cleric_heal': (2, 1290),
}
PROJECTILE_CENTERS = [
    [175, 470, 650, 800], [1020, 1265, 1475, 1650], [1930, 2170, 2405, 2590],
]
PROJECTILE_WIDTHS = [210, 220, 225, 190]
for projectile, (column, cy) in PROJECTILE_ROWS.items():
    _register_sequence(
        f'anim_projectile_{projectile}', '07_projectiles_attack_vfx.png',
        PROJECTILE_CENTERS[column], cy, PROJECTILE_WIDTHS, 205,
    )

# Sheet 08: eight skill panels. Widths avoid the drawn stage arrows while keeping
# each painted effect whole; each row uses its own source-pixel baseline.
SKILL_LAYOUT = {
    'fireball': ([206, 515, 850, 1195], 383, 190, [230, 220, 260, 260]),
    'lightning': ([1530, 1850, 2195, 2530], 383, 190, [220, 230, 240, 245]),
    'freeze': ([206, 515, 850, 1195], 708, 200, [230, 230, 255, 260]),
    'shield': ([1530, 1850, 2195, 2530], 708, 200, [220, 240, 240, 245]),
    'snowball': ([206, 515, 850, 1195], 1045, 200, [230, 225, 260, 260]),
    'arrow': ([1530, 1850, 2180, 2530], 1045, 200, [220, 235, 170, 245]),
    'fire_spin': ([206, 515, 850, 1195], 1360, 185, [230, 225, 270, 260]),
    'molotov': ([1530, 1850, 2195, 2530], 1360, 185, [220, 230, 240, 245]),
}
for skill, (centers, cy, height, widths) in SKILL_LAYOUT.items():
    _register_sequence(f'anim_skill_{skill}', '08_active_skill_animations.png', centers, cy, widths, height)

# Sheet 09: three distinct attack panels per row. Centers are measured per
# panel rather than treating the illustrated frames as an even sprite grid.
ATTACK_LAYOUT = {
    'goblin': ([205, 390, 575, 765], 407, [185, 185, 215, 175]),
    'hound': ([1035, 1270, 1505, 1700], 407, [235, 195, 215, 180]),
    'brute': ([1910, 2135, 2340, 2550], 407, [190, 185, 215, 180]),
    'necro': ([205, 400, 600, 770], 866, [185, 185, 210, 175]),
    'wasp': ([1035, 1270, 1505, 1700], 866, [195, 185, 210, 180]),
    'bomber': ([1910, 2135, 2340, 2550], 866, [190, 185, 215, 180]),
    'warlord': ([205, 405, 600, 785], 1321, [195, 195, 220, 185]),
    'pharaoh': ([1035, 1270, 1505, 1700], 1321, [195, 195, 220, 185]),
    'kraken': ([1910, 2135, 2340, 2550], 1321, [200, 195, 220, 185]),
}
for enemy, (centers, cy, widths) in ATTACK_LAYOUT.items():
    for phase, cx, width in zip(PHASES, centers, widths, strict=True):
        ANIMATION_CROPS[f'anim_attack_{enemy}_{phase}'] = (
            '09_monster_boss_attacks.png', _box(cx, cy, width, 190)
        )

# Sheet 10 death sequence. Other requested UI/state art is listed in ASSETS.
DEATH_CENTERS = [1070, 1260, 1465, 1680]
DEATH_WIDTHS = [210, 140, 170, 175]
for phase, cx, width in zip(('impact', 'smoke', 'echo', 'bone'), DEATH_CENTERS, DEATH_WIDTHS, strict=True):
    ANIMATION_CROPS[f'anim_death_{phase}'] = (
        '10_final_assets_ui.png', _box(cx, 1245, width, 185)
    )


def _background_mask(image: Image.Image) -> Image.Image:
    rgb = image.convert('RGB')
    px = rgb.load()
    w, h = rgb.size
    border = []
    for x in range(w):
        border.extend((px[x, 4], px[x, h - 5]))
    for y in range(h):
        border.extend((px[4, y], px[w - 5, y]))
    dark = [v for v in border if max(v) < 130 and max(v) - min(v) < 75]
    samples = dark or border
    bg = tuple(sorted(v[i] for v in samples)[len(samples) // 2] for i in range(3))
    tolerance = 38.0
    visited = bytearray(w * h)
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        q.append((x, 0))
        q.append((x, h - 1))
    for y in range(h):
        q.append((0, y))
        q.append((w - 1, y))
    while q:
        x, y = q.popleft()
        idx = y * w + x
        if visited[idx]:
            continue
        visited[idx] = 1
        r, g, b = px[x, y]
        if math.sqrt((r - bg[0]) ** 2 + (g - bg[1]) ** 2 + (b - bg[2]) ** 2) > tolerance:
            continue
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny * w + nx]:
                q.append((nx, ny))
    alpha = Image.new('L', (w, h), 255)
    ap = alpha.load()
    for i, seen in enumerate(visited):
        if seen:
            ap[i % w, i // w] = 0
    rgba = rgb.convert('RGBA')
    rgba.putalpha(alpha)
    bbox = alpha.getbbox()
    return rgba.crop(bbox) if bbox else rgba


def main() -> None:
    if not SHEETS.is_dir():
        raise SystemExit(f'missing source sheet directory: {SHEETS}')
    source_sheets = sorted(SHEETS.glob('*.png'))
    if len(source_sheets) != 10:
        raise SystemExit(f'expected the 10 supplied source sheets; found {len(source_sheets)} in {SHEETS}')
    RUNTIME.mkdir(parents=True, exist_ok=True)
    crops = {**ASSETS, **ANIMATION_CROPS}
    for name, (sheet_name, box) in crops.items():
        source = SHEETS / sheet_name
        if not source.is_file():
            raise SystemExit(f'missing source sheet for {name}: {source}')
        with Image.open(source) as image:
            if box[0] < 0 or box[1] < 0 or box[2] > image.width or box[3] > image.height:
                raise SystemExit(f'crop is outside {sheet_name}: {name} {box} vs {image.size}')
            crop = image.crop(box)
            if name == 'title_key_art':
                cutout = crop.convert('RGBA').resize((1360, 765), Image.Resampling.LANCZOS)
            else:
                cutout = _background_mask(crop)
            cutout.save(RUNTIME / f'{name}.png', optimize=True)
    manifest = sorted(path.name for path in RUNTIME.glob('*.png'))
    (RUNTIME / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    print(f'used {len(source_sheets)} tracked source sheets without modifying them')
    print(f'created {len(ASSETS)} static cutouts and {len(ANIMATION_CROPS)} animation frames')


if __name__ == '__main__':
    main()
