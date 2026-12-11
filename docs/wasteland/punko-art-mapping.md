# Punko artwork and animation mapping

## Source and extraction

The source artwork is the 10 PNG sheets in `assets/wasteland/sheets/`. `tools/extract_punko_assets.py` crops the supplied pixels into `assets/wasteland/runtime/` and never edits the originals. The runtime set contains 74 static cutouts and 108 phase frames. Crops preserve each source aspect ratio; the game renderer fits each texture inside its display box without stretching it. Panel backgrounds are removed with a local flood fill.

The portrait renderer crops the displayed source region of the wide goblin and hound cutouts and selects one supplied pose from the composite Pyromancer and Ninja tower cutouts. These are draw-time source rectangles; the PNGs and original sheets remain unchanged.

`assets/wasteland/runtime/manifest.json` records the runtime PNG filenames. The Web renderer reads this manifest and loads each resource by path instead of enumerating `res://` at runtime; this keeps extracted sprites available in exported browser builds.

## Existing static art

| Game art | Runtime cutout | Source sheet |
| --- | --- | --- |
| Punko and original wall | `hero_idle.png`, `fortress_wall.png` | `02_model_sprite_sheet_part1.png` |
| Nine base towers and nine evolved towers | `tower_*.png`, `tower_*_evo.png` | Base: `02_model_sprite_sheet_part1.png` and `03_model_sprite_sheet_part2.png`; evolved: `04_evo_lv5_towers.png` |
| Goblin, hound, brute, wasp, necromancer, bomber, toxic spitter | `enemy_*.png` | `02_model_sprite_sheet_part1.png` and `03_model_sprite_sheet_part2.png` |
| Mecha Colossus, Wasteland Warlord, Pharaoh Tomb Colossus, Kraken Mecha-Leviathan | `boss_*.png` | `02_model_sprite_sheet_part1.png` and `03_model_sprite_sheet_part2.png` |
| Hero bolt, cannon blast, iron slam, fireball, lightning, ice shard, shuriken, dark void, cleric heal | `projectile_*.png` | `07_projectiles_attack_vfx.png` |
| Eight skill cards | `skill_*.png` | `03_model_sprite_sheet_part2.png` |
| Main-menu key art | `title_key_art.png` | Aspect-preserving crop of `01_title_key_art.png` |

## Current mobile gameplay revision

The portrait prototype no longer draws raised circular tower pads. A new run starts with one Cannon; summon cards are paged three at a time, and a selected tower can be placed directly at a valid point on the flat grass deployment area, subject to spacing and Mana. Spell cards are paged four at a time. Clearing a wave opens a choice of one of three active upgrades (for example, tower damage/speed, Mana, wall repair, cooldown recovery, or tower durability) before play resumes. Tower bodies receive only slight procedural bob and a very short firing recoil/flash as visual feedback.

Important asset limit: every supplied tower model is a single static pose (with a separate evolved-level illustration). The source sheets do not contain tower-specific idle/attack frame sequences or rigs, so those bodies are not frame-by-frame animated. The recoil/flash is procedural feedback, not a substitute for authored animation. Request tower idle/attack sprites or animation rigs if full body animation is required. The current prototype borrows the survival-TD loop and mobile card/spell structure, but it is not a faithful replica of Punko's complete production UI or systems.

## Frame-sequence mapping

The sequence runner uses four equally timed phases. It draws Cast, Active, Climax, then Aftermath; the last phase fades and the VFX entry is removed when its timer expires. VFX are drawn rather than instanced as nodes, and the shared array is capped at 80 entries.

| Game event | Source sheet and runtime IDs | Timing and sound |
| --- | --- | --- |
| 8 active skills | `08_active_skill_animations.png`; `anim_skill_{fireball,lightning,freeze,shield,snowball,arrow,fire_spin,molotov}_{cast,active,climax,aftermath}.png` | Each plays for 1.2 s. Its `skill_*` cue starts on Cast; `hit` starts on Climax. Game IDs `freeze_storm`, `bubble_shield`, and `arrow_volley` map to `freeze`, `shield`, and `arrow`. |
| 9 enemy/boss attacks | `09_monster_boss_attacks.png`; `anim_attack_{goblin,hound,brute,necro,wasp,bomber,warlord,pharaoh,kraken}_{cast,active,climax,aftermath}.png` | Runs when an enemy hits a tower or wall and when a boss arrives. `boss` starts on Cast for boss sequences; `hit` or `wall` plays on Climax. |
| 9 projectile families | `07_projectiles_attack_vfx.png`; `anim_projectile_{hero_bolt,cannon_blast,iron_slam,fireball,lightning,ice_shard,shuriken,dark_void,cleric_heal}_{cast,active,climax,aftermath}.png` | Cast/Active appear at launch, the matching Active frame follows the moving shot, and Climax/Aftermath play at impact. Cleric healing uses the complete four-phase healing sequence. The firing cue starts on Cast; `hit` plays on Climax. |
| Death | `10_final_assets_ui.png`; `anim_death_impact.png`, `anim_death_smoke.png`, `anim_death_echo.png`, `anim_death_bone.png` | Four sequential phases play on enemy or tower death. `death` starts on Impact. |

## Sheet 10 state and event art

| Runtime art | Source content and game use |
| --- | --- |
| `hero_rush_idle.png`, `hero_rush_charge.png`, `hero_rush_overdrive.png` | Punko's three supplied rush modes. The renderer changes from Idle to Charging at 30% Rush and to Overdrive at 75%; `rush.ogg` plays once when the meter reaches 75%. |
| `wall_state_100.png`, `fortress_wall_75.png`, `fortress_wall_50.png`, `fortress_wall_25.png` | Four supplied fortress states selected at 100%, below 100%, 50% or lower, and 25% or lower wall HP. The drawing uses aspect-preserving fit. |
| `drop_exp_gem.png`, `drop_mana_orb.png`, `drop_gold_coin.png`, `drop_supply_box.png` | Supplied item-drop art cycles on enemy death and fades with the death VFX lifetime. |
| `banner_boss_warning.png`, `banner_victory.png`, `banner_defeat.png` | Boss-arrival warning and end-state banners. Victory/defeat OGG cues start with their corresponding game-state event. |

The older static cutouts for towers, enemies, bosses, cards, and the original fortress remain available for existing UI and gameplay references. Their source locations remain listed in the original runtime extraction table in `tools/extract_punko_assets.py`.

## SFX mapping and playback

`tools/audio/generate_wasteland_sfx.py` deterministically synthesizes 25 short mono OGG/Vorbis cues at 22.05 kHz. The cue files are in `assets/wasteland/audio/`; durations range from 0.15 to 0.70 seconds. The generated set is approximately 130 KB. No source art or sound cue is AI-generated.

| Cue group | Cue IDs | Trigger |
| --- | --- | --- |
| Tower actions | `place`, `upgrade`, `sell` | Successful tower placement, upgrade, and sale. |
| Tower and hero attacks | `shot_melee`, `shot_cannon`, `shot_fire`, `shot_lightning`, `shot_ice`, `shot_blade` | Projectile Cast; one cue is selected by tower/hero attack type. |
| Skills | `skill_fireball`, `skill_lightning`, `skill_freeze`, `skill_shield`, `skill_snowball`, `skill_arrow`, `skill_fire_spin`, `skill_molotov` | Skill Cast frame. |
| Combat and round state | `hit`, `death`, `boss`, `wall`, `wave`, `victory`, `defeat`, `rush` | Projectile/attack Climax, death Impact, boss arrival/attack, wall impact, wave start, match result, and Rush-ready threshold. |

The shared project calls `Sfx.play_custom()` on its existing SFX autoload. The standalone Web export created by `scripts/build_wasteland_web.sh` uses `scripts/wasteland/sfx_pool.gd`, a dedicated eight-player `AudioStreamPlayer` pool and `SFX` bus with a volume control, per-cue cooldowns, and same-frame deduplication. Audio streams are loaded once when the game scene is ready; no player nodes are created per event.

## Web export

Run `scripts/build_wasteland_web.sh` to build the isolated portrait scene into `play/`. The builder includes only the Wasteland scene, its cards/fonts/runtime art and OGG cues, plus its SFX pool; it does not export unrelated project autoloads. This avoids missing-resource/parse failures caused by the root Web preset's scene-only export filter while leaving the shared project configuration intact.
