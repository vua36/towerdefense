# Punko artwork mapping

Mốc 2 dùng các sheet PNG được cung cấp trong `assets/wasteland/sheets/`. Bản crop runtime nằm trong `assets/wasteland/runtime/` và được tạo lại bằng `tools/extract_punko_assets.py`. Script chỉ crop theo tọa độ nguồn, giữ tỷ lệ và flood-fill nền panel cục bộ; các sheet gốc không bị thay đổi.

| Tên trong game | Runtime asset | Sheet nguồn | Nơi dùng |
| --- | --- | --- | --- |
| Punko | `hero_idle.png` | `02_model_sprite_sheet_part1.png` | Hero ở chân tường và đạn hero |
| Tường thành | `fortress_wall.png` | `02_model_sprite_sheet_part1.png` | Khu vực phòng thủ phía dưới chiến trường |
| Iron Golem | `tower_iron_golem.png` | `02_model_sprite_sheet_part1.png` | Ô tháp, loại đánh gần |
| Cannon | `tower_cannon.png` | `02_model_sprite_sheet_part1.png` | Ô tháp, loại bắn đạn |
| Electromancer | `tower_electromancer.png` | `02_model_sprite_sheet_part1.png` | Ô tháp, loại sét |
| Cryomancer | `tower_cryomancer.png` | `02_model_sprite_sheet_part1.png` | Ô tháp, loại băng |
| Pyromancer | `tower_pyromancer.png` | `03_model_sprite_sheet_part2.png` | Ô tháp, loại lửa |
| Ninja | `tower_ninja.png` | `03_model_sprite_sheet_part2.png` | Ô tháp, loại phi tiêu |
| Dark Mage | `tower_dark_mage.png` | `03_model_sprite_sheet_part2.png` | Ô tháp, loại void |
| Cleric | `tower_cleric.png` | `03_model_sprite_sheet_part2.png` | Ô tháp, hồi phục |
| Mana Crystal | `tower_mana_crystal.png` | `03_model_sprite_sheet_part2.png` | Ô tháp, tạo mana |
| Quái thường | `enemy_goblin.png`, `enemy_hound.png`, `enemy_brute.png`, `enemy_wasp.png` | `02_model_sprite_sheet_part1.png` | Các lane trên chiến trường |
| Quái đặc biệt | `enemy_necro.png`, `enemy_bomber.png`, `enemy_toxic_spitter.png` | `03_model_sprite_sheet_part2.png` | Các wave sau |
| Boss | `boss_mecha_colossus.png`, `boss_wasteland_warlord.png`, `boss_pharaoh_colossus.png`, `boss_kraken_leviathan.png` | `02_model_sprite_sheet_part1.png`, `03_model_sprite_sheet_part2.png` | Wave boss |
| Đạn hero | `projectile_hero_bolt.png` | `07_projectiles_attack_vfx.png` | Khi Punko bắn |
| Đạn Cannon | `projectile_cannon_blast.png` | `07_projectiles_attack_vfx.png` | Khi Cannon bắn |
| Đòn Iron Golem | `projectile_iron_slam.png` | `07_projectiles_attack_vfx.png` | Khi Iron Golem đánh |
| Đạn Pyromancer | `projectile_fireball.png` | `07_projectiles_attack_vfx.png` | Khi Pyromancer bắn |
| Tia Electromancer | `projectile_lightning.png` | `07_projectiles_attack_vfx.png` | Khi Electromancer bắn |
| Mảnh Cryomancer | `projectile_ice_shard.png` | `07_projectiles_attack_vfx.png` | Khi Cryomancer bắn |
| Phi tiêu Ninja | `projectile_shuriken.png` | `07_projectiles_attack_vfx.png` | Khi Ninja bắn |
| Void Dark Mage | `projectile_dark_void.png` | `07_projectiles_attack_vfx.png` | Khi Dark Mage bắn |
| Hồi phục Cleric | `projectile_cleric_heal.png` | `07_projectiles_attack_vfx.png` | Dành cho lớp hỗ trợ ở mốc hiệu ứng sau |

Các sheet `01_title_key_art.png`, `04_evo_lv5_towers.png`, `05_card_frames_ui_kit.png`, `06_card_icons.png`, `08_active_skill_animations.png`, `09_monster_boss_attacks.png` và `10_final_assets_ui.png` đã được giữ nguyên trong repo để dùng ở các mốc title, tiến hóa, UI, skill, attack, death và kết quả.
