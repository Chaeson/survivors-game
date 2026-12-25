# 아트 리메이크 · 2026-12-25

게임의 그림 전체를 어둡고 사실적인 다크 판타지 픽셀 아트 한 가지 화풍으로 다시 만들었습니다. 이전 그림의 기록은 [생존자](character-art.md), [숲](forest-art.md), [성당](chapel-art.md), [의상](wardrobe-art.md), [확장 의뢰서](expansion-art.md)에 남아 있습니다.

## 만든 방법

- 도구: SpriteCook, 모델 `gpt-image-2`, 품질 medium, 1K, `pixel: false`, `smart_crop: false`. 한 장에 9크레딧이며 모두 39장을 씁니다.
- 화풍 기준: 잿빛 순례자 첫 시안과 그 화풍으로 다시 그린 검의 수호자. 나머지 생존자와 몬스터, 장식은 이 두 장을 스타일 가이드로 넣고 이전 시트를 참조 이미지로 줘서 구성을 유지했습니다.
- 의상 18벌은 새 기본 시트를 `edit_asset_id`로 고쳐 같은 16개 자세에 옷과 무기 색만 바꿨습니다.
- 바닥 4장은 `mode: "texture"`로 가장자리가 이어지게, 타이틀은 9:16으로 만들었습니다.
- 그림별 SpriteCook 에셋 ID와 파일 해시는 [`spritecook-assets.json`](../spritecook-assets.json)에 있습니다.

## 게임에 넣는 방법

생성된 시트는 칸 간격이 고르지 않고 무기 궤적이 옆 칸으로 넘어갑니다. [`tools/pack_sheet.gd`](../tools/pack_sheet.gd)가 이어진 픽셀 덩어리로 자세를 하나씩 찾아 규격 격자에 다시 그립니다. 크기는 바꾸지 않습니다.

```bash
godot --headless -s tools/pack_sheet.gd -- <원본.png> <결과.png> hero
```

| 종류 | 격자 | 칸 | 배치 |
| --- | --- | --- | --- |
| `hero` | 4×4 | 320 | 행마다 발 높이를 맞추고 칸 아래에서 10픽셀 위에 세움. 공격 행은 그려진 간격 유지 |
| `enemy` | 4×4 | 336 | 행마다 발 높이를 맞춤 |
| `props` | 3×3 | 384 | 칸 가운데 |

그래서 코드는 시트를 균등하게만 자릅니다. 시트별 칸 경계 보정표는 없앴습니다.

## 파일

| 위치 | 내용 |
| --- | --- |
| `assets/sprites/player/survivors/` | 생존자 6명: guardian, hunter, mage, warden, pilgrim, dancer |
| `assets/sprites/player/survivors/costumes/` | 서리꽃·새벽의 망토·붉은 달 × 6명 |
| `assets/sprites/enemies/` | dusk, midnight, eclipse, abbey, frost, ember. 한 행이 한 종류 |
| `assets/sprites/fx/` | 생존자별 기본 공격 6종(slash 수호자, star 사냥꾼, bolt 마도사, disc 추적자, smash 순례자, fan 무희), 쌍월의 칼날(orbit_blade), 경험치 보석(xp_gem). 생성본을 128~256픽셀로 줄인 것. `*_pale`은 의상 색을 입히기 위한 흑백본. 생존자와 그림의 짝은 `roster.gd`의 `fx` |
| `assets/sprites/fx/` (계속) | 추가 무기(lance, meteor·blast, thorns, wisp), 주문(ring, lightning), 보호막(ward), 바닥 아이템(potion, magnet, bomb, chest), 보스 공격(orb, rune, spikes), 불티(spark). 전부 `scripts/fx_art.gd`에 모여 있고 `Art.stamp()`로 찍음 |
| `assets/backgrounds/` | 바닥 moonlit_forest, cathedral, frost_floor, ember_floor · 장식 grove, relics, frost_props, ember_props · forest_title |

장식 시트의 2행 3열은 불빛을 덧그리는 자리라 네 장 모두 등불이나 화로입니다.

## 새 몬스터

| 전장 | 일반 | 보스 |
| --- | --- | --- |
| 서리 내린 숲 | 서리뿔 토끼, 서리 트롤, 얼음 망령 | 가시숲의 군주, 겨울 사슴왕 |
| 붉은 폐허 | 불씨 임프, 그을린 해골병, 잿불 사냥개 | 종탑의 파수꾼, 잿불 군주 |

두 전장 모두 기존 몬스터 일부를 섞어 씁니다. 순서는 `scripts/stages.gd`에 있습니다.

## 전투 이펙트 규칙

전투 화면에는 선이나 도형을 코드로 그린 이펙트가 없습니다. 무기, 주문, 아이템, 보스 예고와 처치 파티클까지 모두 SpriteCook 그림이며, `tests/battle_fx.gd`가 전투 스크립트에 도형 그리기 호출이 남아 있지 않은지 검사합니다. 남겨 둔 것은 보스 체력 막대, 그림자, 그리고 한눈에 읽혀야 하는 보스 돌진 예고 띠입니다. `ring`, `rune`, `spark`는 흑백이라 쓰는 곳에서 색을 입힙니다.

## 그림을 더할 때

1. 화풍 기준 두 장을 스타일 가이드로 넣어 생성합니다.
2. `tools/pack_sheet.gd`로 묶어 위 폴더에 둡니다.
3. 생존자는 `wardrobe.gd`의 `HEROES`, `roster.gd`, `hero_traits.gd`에, 몬스터는 `forest_bestiary.gd`의 시트·이름·크기·속도에, 전장은 `moonlit_forest.gd`와 `stages.gd`에 등록합니다.
4. `tests/expansion.gd`와 `tests/wardrobe.gd`를 돌립니다.
