# 오디오 출처

게임의 모든 소리는 [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)으로 공개된 음원입니다. 출처 표기 의무는 없지만 제작자에게 감사를 전하며 기록합니다. 각 페이지의 라이선스 표기는 2026-12-25에 확인했습니다.

## 배경음악 · `assets/audio/music/`

| 파일 | 쓰임 | 원본 | 제작자 |
| --- | --- | --- | --- |
| `lobby.ogg` | 로비 | [Forest Whisper Theme](https://opengameart.org/content/forest-whisper-theme) | CleytonKauffman |
| `forest.ogg` | 밤의 숲 전투 | [Boss Battle Theme](https://opengameart.org/content/boss-battle-theme) · Battle RPG Theme Var | CleytonKauffman |
| `chapel.ogg` | 폐허의 성당 전투 | [Cathedral in the forest (ambient loop)](https://opengameart.org/content/cathedral-in-the-forest-ambient-loop) | congusbongus |
| `finale.wav` | 붉은 달 | [Boss Battle Music](https://opengameart.org/content/boss-battle-music) · Epic Boss Battle | Juhani Junkala (SubspaceAudio) |

`finale.wav`는 원본의 처음 40초를 잘라 끝 3초를 서서히 줄였습니다. 나머지는 원본 그대로입니다.

## 효과음 · `assets/audio/sfx/`

| 원본 묶음 | 제작자 | 파일 (원본 이름) |
| --- | --- | --- |
| [Interface Sounds](https://opengameart.org/content/interface-sounds) | Kenney | `ui_click.ogg` (click_001), `ui_back.ogg` (back_001), `ui_confirm.ogg` (confirmation_002), `ui_error.ogg` (error_004), `ui_pause.ogg` (minimize_004), `ui_resume.ogg` (maximize_004), `card.ogg` (confirmation_001), `reroll.ogg` (drop_002), `level_up.ogg` (confirmation_004), `magic.ogg` (pluck_002), `frost.ogg` (glass_004) |
| [50 RPG sound effects](https://opengameart.org/content/50-rpg-sound-effects) | Kenney | `hit.ogg` (chop), `hurt.ogg` (knifeSlice2) |
| [63 Digital sound effects](https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc) | Kenney | `chain.mp3` (zap1) |
| [80 CC0 RPG SFX](https://opengameart.org/content/80-cc0-rpg-sfx) | rubberduck | `disc.ogg` (blade_01), `thorns.ogg` (blade_02), `gem.ogg` (item_gem_02), `burst.ogg` (spell_01), `slay.ogg` (creature_die_01), `boss.ogg` (creature_roar_02), `blood_moon.ogg` (creature_roar_03), `coins.ogg` (item_coins_04), `purchase.ogg` (item_coins_02) |
| [RPG Sound Pack](https://opengameart.org/content/rpg-sound-pack) | artisticdude | `swing_1.wav` (swing), `swing_2.wav` (swing2), `swing_3.wav` (swing3), `kill_1.wav` (slime1), `kill_2.wav` (slime2), `kill_3.wav` (slime3), `ward.wav` (metal-ringing), `heal.wav` (bubble), `victory.wav` (spell), `defeat.wav` (shade9) |

어떤 사건에 어떤 파일을 쓰는지, 음량과 재생 간격은 `scripts/sound.gd`의 표 두 개에서 정합니다. 소리를 바꾸려면 같은 이름으로 파일을 교체하거나 표의 파일 이름을 고치면 됩니다.
