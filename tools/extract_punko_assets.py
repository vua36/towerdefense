from __future__ import annotations

from collections import deque
from pathlib import Path
import math
import shutil

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path('/home/ubuntu/.inventory-punko/pack')
SHEETS = ROOT / 'assets/wasteland/sheets'
RUNTIME = ROOT / 'assets/wasteland/runtime'

# Boxes are source-pixel coordinates. They are deliberately hand-set from the
# supplied sheet panels so labels and neighboring assets are not part of the crop.
ASSETS: dict[str, tuple[str, tuple[int, int, int, int]]] = {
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
    # One representative projectile/impact frame per attack family. The game
    # scales these at draw time without changing their source aspect ratio.
    'projectile_hero_bolt': ('07_projectiles_attack_vfx.png', (235, 300, 485, 485)),
    'projectile_cannon_blast': ('07_projectiles_attack_vfx.png', (1120, 300, 1330, 485)),
    'projectile_iron_slam': ('07_projectiles_attack_vfx.png', (2040, 300, 2320, 485)),
    'projectile_fireball': ('07_projectiles_attack_vfx.png', (190, 735, 430, 920)),
    'projectile_lightning': ('07_projectiles_attack_vfx.png', (1040, 735, 1290, 920)),
    'projectile_ice_shard': ('07_projectiles_attack_vfx.png', (2120, 735, 2390, 920)),
    'projectile_shuriken': ('07_projectiles_attack_vfx.png', (150, 1160, 390, 1330)),
    'projectile_dark_void': ('07_projectiles_attack_vfx.png', (1080, 1160, 1340, 1330)),
    'projectile_cleric_heal': ('07_projectiles_attack_vfx.png', (2050, 1160, 2320, 1330)),
    # Representative original frames for transient battlefield VFX. These are
    # source pixels from the supplied animation sheets, not newly drawn art.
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
    'fx_death': ('10_final_assets_ui.png', (1430, 1010, 1730, 1195)),
    'fortress_wall_75': ('10_final_assets_ui.png', (1440, 295, 1715, 610)),
    'fortress_wall_50': ('10_final_assets_ui.png', (1760, 295, 2035, 610)),
    'fortress_wall_25': ('10_final_assets_ui.png', (2080, 295, 2360, 610)),
    'banner_victory': ('10_final_assets_ui.png', (2190, 1020, 2555, 1135)),
    'banner_defeat': ('10_final_assets_ui.png', (2190, 1140, 2555, 1255)),
}


def _background_mask(image: Image.Image) -> Image.Image:
    rgb = image.convert('RGB')
    px = rgb.load()
    w, h = rgb.size
    # Use the top-left panel background as the local key. Flood fill only
    # removes connected panel background, preserving enclosed dark artwork.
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
        q.append((x, 0)); q.append((x, h - 1))
    for y in range(h):
        q.append((0, y)); q.append((w - 1, y))
    while q:
        x, y = q.popleft()
        idx = y * w + x
        if visited[idx]:
            continue
        visited[idx] = 1
        r, g, b = px[x, y]
        if math.sqrt((r-bg[0])**2 + (g-bg[1])**2 + (b-bg[2])**2) > tolerance:
            continue
        for nx, ny in ((x-1,y),(x+1,y),(x,y-1),(x,y+1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny*w+nx]:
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
    SHEETS.mkdir(parents=True, exist_ok=True)
    RUNTIME.mkdir(parents=True, exist_ok=True)
    for sheet in sorted(SOURCE.glob('*.png')):
        shutil.copy2(sheet, SHEETS / sheet.name)
    for name, (sheet_name, box) in ASSETS.items():
        source = SHEETS / sheet_name
        with Image.open(source) as image:
            crop = image.crop(box)
            cutout = _background_mask(crop)
            cutout.save(RUNTIME / f'{name}.png', optimize=True)
    print(f'copied {len(list(SHEETS.glob("*.png")))} source sheets')
    print(f'created {len(ASSETS)} runtime cutouts')


if __name__ == '__main__':
    main()
