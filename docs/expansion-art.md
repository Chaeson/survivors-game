# 확장 아트 제작 의뢰서

> 이 문서의 그림은 2026-12-25에 전부 새 화풍으로 다시 만들었습니다. 지금 게임에 들어 있는 그림은 [아트 리메이크](art-remake.md)를 보세요. 아래는 이전 판의 기록입니다.

새 전장 2곳과 새 생존자 2명에 필요한 그림 8장의 목록과 프롬프트입니다. **아직 한 장도 만들어지지 않았습니다.** 지금 게임에 들어 있는 서리 내린 숲과 붉은 폐허는 기존 그림에 색을 입힌 임시본이며, 아래 그림이 들어오면 교체합니다. 새 생존자는 그림이 없어 게임에 들어 있지 않습니다.

기존 그림([생존자](character-art.md), [숲](forest-art.md), [성당](chapel-art.md))과 같은 도구, 같은 문체의 프롬프트로 만들어야 화풍이 맞습니다.

## 공통 규격

- 정사각형 PNG, 기존 원본과 같은 1254×1254.
- 생존자·몬스터·장식은 투명 배경. 바닥은 가장자리가 이어지는 타일.
- 생존자 시트는 4×4, 행 순서는 대기·달리기·공격·피격과 쓰러짐. 화면 오른쪽을 보는 3/4 시점.
- 몬스터 시트는 4×4, 한 행이 한 종류의 이동 4프레임. 오른쪽을 봄.
- 장식 시트는 3×3, 칸마다 장식 하나. 가운데 칸 위(2행 3열)는 불빛을 덧그리는 등불 자리입니다.

| 파일 | 내용 |
| --- | --- |
| `assets/sprites/player/survivors/pilgrim.png` | 생존자 · 잿빛 순례자 |
| `assets/sprites/player/survivors/dancer.png` | 생존자 · 그믐 무희 |
| `assets/backgrounds/frost_floor.png` | 서리 내린 숲 바닥 |
| `assets/backgrounds/frost_props.png` | 서리 내린 숲 장식 9종 |
| `assets/sprites/enemies/frost.png` | 서리 내린 숲 몬스터 3종과 보스 |
| `assets/backgrounds/ember_floor.png` | 붉은 폐허 바닥 |
| `assets/backgrounds/ember_props.png` | 붉은 폐허 장식 9종 |
| `assets/sprites/enemies/ember.png` | 붉은 폐허 몬스터 3종과 보스 |

의상 3종(서리꽃, 새벽의 망토, 붉은 달)은 생존자마다 시트가 따로 필요합니다. 새 생존자의 의상 시트가 없으면 게임은 기본 시트를 그대로 씁니다. 의상까지 맞추려면 [의상 아트](wardrobe-art.md)의 방식으로 6장이 더 필요합니다.

## 생존자 · 잿빛 순례자

느리고 묵직한 한 방. 특성은 잃은 체력에 비례해 강해지는 "고행".

```text
Use case: stylized-concept. Asset type: production-ready 2D top-down action RPG animated character sprite sheet for Nightfall Survivors. Primary request: A gaunt wandering penitent monk in a tattered ash-grey hooded habit over rusted iron chains, bare forearms wrapped in linen bandages, weathered pale face with a short grey beard and tired resolute eyes, a small smouldering brass censer hanging from the belt, wielding a huge two-handed iron flanged mace with an ember-orange glowing head. Heavy, broad, slightly hunched silhouette, three heads tall, no baby face. Must not resemble a knight: no plate armor, no cape, no sword.
Create ONE perfectly regular 4-column by 4-row sprite atlas on a genuinely TRANSPARENT background, square canvas, exactly 16 separate poses of the SAME character, one per equal-sized cell. No other characters, no titles, no grid lines, no labels, no UI. Every character is identically sized, consistently lit, aligned to the same foot baseline in its own cell, and completely contained inside its cell with generous transparent margins including the weapon. Same 3/4 view facing screen-right throughout; the game mirrors frames for left-facing. Camera slightly above character like a premium pixel-art roguelite.
Row 1: four looping idle/breathing poses, mace resting on the shoulder, slowly swaying censer and robe hem.
Row 2: four distinct heavy trudging run cycle poses, alternating legs and arms, dragging robe. Clearly show different foot positions.
Row 3: four sequential attack poses: overhead windup, crushing downward smash, follow-through, recovery. Visible ember-orange impact arc in frames 2 and 3, restrained sparks.
Row 4: four sequential hurt / defeat poses: recoil, kneel, falling, lying down, same character, no blood.
Style: exquisite handcrafted crisp pixel art, readable clusters and bold dark outline, restrained 20-color palette of ash grey, rust and ember orange, luminous highlights, dimensional 3-tone shading. Each pose has about 48 x 64 logical pixels, enlarged cleanly with hard pixel edges to its source cell. No gradients, no antialiasing, no vector shapes, no 3D render, no photorealism, no blurry miniature illustration. All 16 frames have consistent anatomy, clothing and weapon. No baked shadow or floor.
```

## 생존자 · 그믐 무희

빠른 쌍둥이 투척. 특성은 이동 속도가 빠른 "질풍".

```text
Use case: stylized-concept. Asset type: production-ready 2D top-down action RPG animated character sprite sheet for Nightfall Survivors. Primary request: A lithe masked blade dancer woman with a long black braid tied with a crimson ribbon, a white porcelain half mask painted with a thin crescent, a short midnight-indigo wrap jacket with wide flowing sleeves, loose dark trousers bound at the ankle, bare feet in sandals, a long crimson sash trailing behind, holding one open steel war fan in each hand with pale moon-white edges. Light, low, coiled dancer silhouette, three heads tall, no baby face. Must not resemble a mage or hunter: no staff, no coat, no hat.
Create ONE perfectly regular 4-column by 4-row sprite atlas on a genuinely TRANSPARENT background, square canvas, exactly 16 separate poses of the SAME character, one per equal-sized cell. No other characters, no titles, no grid lines, no labels, no UI. Every character is identically sized, consistently lit, aligned to the same foot baseline in its own cell, and completely contained inside its cell with generous transparent margins including the weapons. Same 3/4 view facing screen-right throughout; the game mirrors frames for left-facing. Camera slightly above character like a premium pixel-art roguelite.
Row 1: four looping idle poses, fans half raised, sash and braid drifting.
Row 2: four distinct fast sprint cycle poses leaning far forward, alternating legs, sash streaming. Clearly show different foot positions.
Row 3: four sequential attack poses: cross-armed windup, both fans thrown forward, spinning follow-through, recovery. Visible twin pale crescent slashes in frames 2 and 3, restrained.
Row 4: four sequential hurt / defeat poses: recoil, crouch, falling, lying down, same character, no blood.
Style: exquisite handcrafted crisp pixel art, readable clusters and bold dark outline, restrained 20-color palette of midnight indigo, bone white and crimson, luminous highlights, dimensional 3-tone shading. Each pose has about 48 x 64 logical pixels, enlarged cleanly with hard pixel edges to its source cell. No gradients, no antialiasing, no vector shapes, no 3D render, no photorealism, no blurry miniature illustration. All 16 frames have consistent anatomy, clothing and weapons. No baked shadow or floor.
```

## 서리 내린 숲 · 바닥

```text
Use case: stylized-concept. ONE seamless perfectly tileable square texture covering a 2D top-down mobile dark-fantasy pixel-art roguelite game arena, the ground of a frozen moonlit forest clearing. Orthographic straight-down GROUND ONLY. Stunning art-directed detailed 16-bit fine crisp pixel art: packed blue-white snow with wind-carved ripples, patches of dark cracked black ice showing frozen leaves underneath, frost-rimmed dead grass tufts, a few half-buried dark stones, scattered pine needles and tiny animal tracks. Cold palette of deep slate blue, pale cyan and muted lavender shadow. Dim and atmospheric, keep the ground dark with low visual contrast so colorful enemies will be legible over it. Exactly edge-to-edge, consistent exposure all edges, no gradient, same snow at all edges. No sky, no horizon, no trees, no characters, no text, no shadows at edges, no HUD, no labels, no objects, no perspective. One continuous game floor, never a sprite sheet.
```

## 서리 내린 숲 · 장식

```text
Use case: stylized-concept. One perfectly regular square transparent 3 columns by 3 rows atlas of NINE separate frozen forest props, original pixel art assets for an atmospheric 2D dark fantasy top-down action RPG. Each object centered at the exact center of its cell. 12% generous transparent padding all sides per cell, none touch each other, no ground plane or tile. Three-quarter elevated front view from slightly above, extremely detailed coherent hand-made 16bit pixel art style, snow-laden dark bark, pale cyan ice and deep slate blue shadow. Row 1 left to right: tall snow-covered pine tree, leafless frost-white birch with icicles, cluster of jagged pale blue ice crystals. Row 2 left to right: snow-capped mossy boulder, frozen fallen log with icicles, small stone wayside shrine lantern with a warm amber flame. Row 3 left to right: frozen thorn bush with red winter berries, broken sledge half buried in snow, tall weathered standing stone carved with a crescent and capped with snow. Readable silhouettes, clean dark ink pixel contour and high quality artisan clusters. 9 independent items in equal cells. No background, no floor. No surrounding glows or floating particles, no border, no text, no labels, no grid lines, no UI.
```

## 서리 내린 숲 · 몬스터와 보스

```text
Create a transparent 4x4 grid sprite atlas of enemies for a beautiful top down 2D pixel action mobile game, frozen forest setting. Square canvas, exactly four equal columns and four equal rows with transparent space around each sprite. Each row contains FOUR sequential movement frames of ONE specific ORIGINAL creature. Each object centered in its own cell, no overlap, constant size within each row. Frame to frame show obvious changes in the limb positions during motion. Every creature faces screen RIGHT in a slight three quarter view. Crisp dark pixel art outlines and subtle cool overhead highlights, rich detail still legible at 64 pixels per sprite, elegant 16-bit hand-pixelled style. ROW 1 four bounding frames of a white snow hare with a single curved ice horn and glowing pale blue eyes. ROW 2 four lumbering frames of a hunched frost troll with icicle beard, mossy blue-grey hide and a frozen wooden club. ROW 3 four gliding frames of a slender ice wraith woman made of translucent pale cyan ice shards with a trailing snow veil. ROW 4 four powerful stalking poses of a large original 'winter stag king' boss, a towering white stag with a crown of branching ice antlers, frost-blue mane and glowing eyes. Full head to toe within each cell. No text, no UI, no strokes between cells, no halos around sprites, no background art, no floor and no ground shadows.
```

## 붉은 폐허 · 바닥

```text
Use case: stylized-concept. ONE seamless perfectly tileable square texture covering a 2D top-down mobile dark-fantasy pixel-art roguelite game arena, the scorched courtyard of a burned-out fortress. Orthographic straight-down GROUND ONLY. Stunning art-directed detailed 16-bit fine crisp pixel art: cracked dark basalt paving slabs, deep fissures with a faint dull ember-red glow far below, drifts of grey ash, scattered charcoal, a few half-melted iron nails and broken roof tiles. Palette of charcoal black, deep maroon and dull ember orange. Dim and atmospheric, keep the ground dark with low visual contrast so colorful enemies will be legible over it. Exactly edge-to-edge, consistent exposure all edges, no gradient, same basalt slabs at all edges. No sky, no horizon, no flames, no characters, no text, no shadows at edges, no HUD, no labels, no objects, no perspective. One continuous game floor, never a sprite sheet.
```

## 붉은 폐허 · 장식

```text
Use case: stylized-concept. One perfectly regular square transparent 3 columns by 3 rows atlas of NINE separate burned fortress ruin props, original pixel art assets for an atmospheric 2D dark fantasy top-down action RPG. Each object centered at the exact center of its cell. 12% generous transparent padding all sides per cell, none touch each other, no ground plane or tile. Three-quarter elevated front view from slightly above, extremely detailed coherent hand-made 16bit pixel art style, soot-black stone, rusted iron and dull ember orange. Row 1 left to right: charred dead tree with glowing ember cracks, collapsed section of fortress wall with a broken arrow slit, toppled rusted iron siege brazier. Row 2 left to right: pile of scorched shields and helmets, burned wooden cart wreck, iron standing brazier with a low orange fire. Row 3 left to right: broken stone statue of a crowned king, heap of rubble with a tattered red war banner, tall cracked obelisk carved with an eclipse sigil. Readable silhouettes, clean dark ink pixel contour and high quality artisan clusters. 9 independent items in equal cells. No background, no floor. No surrounding glows or floating particles, no border, no text, no labels, no grid lines, no UI.
```

## 붉은 폐허 · 몬스터와 보스

```text
Create a transparent 4x4 grid sprite atlas of enemies for a beautiful top down 2D pixel action mobile game, burned fortress ruin setting. Square canvas, exactly four equal columns and four equal rows with transparent space around each sprite. Each row contains FOUR sequential movement frames of ONE specific ORIGINAL creature. Each object centered in its own cell, no overlap, constant size within each row. Frame to frame show obvious changes in the limb positions during motion. Every creature faces screen RIGHT in a slight three quarter view. Crisp dark pixel art outlines and subtle warm rim highlights, rich detail still legible at 64 pixels per sprite, elegant 16-bit hand-pixelled style. ROW 1 four scuttling frames of a small cinder imp with charcoal skin, glowing orange cracks and a smoking tail. ROW 2 four marching frames of a scorched skeleton soldier in half-melted rusted armor carrying a broken halberd. ROW 3 four loping frames of an ash hound, a lean black dog with a mane of smouldering embers and white-hot eyes. ROW 4 four powerful striding poses of a large original 'cinder warlord' boss, a towering armored figure in blackened plate with a molten crack across the chest, a horned helm and a massive burning greatsword. Full head to toe including all weapons within each cell. No text, no UI, no strokes between cells, no halos around sprites, no background art, no floor and no ground shadows.
```

## 그림이 들어온 뒤 할 일

1. 파일을 위 경로에 넣습니다.
2. `scripts/moonlit_forest.gd`의 `GROUNDS`와 `PROPS`에 새 바닥과 장식을 등록하고, `scripts/stages.gd`에서 두 전장의 `ground`, `props`를 바꾸고 `tint`를 흰색으로 되돌립니다.
3. `scripts/forest_bestiary.gd`의 `SHEETS`에 새 몬스터 시트를 추가하고(시트당 번호 4개), 두 전장의 `waves`와 `bosses`에 새 번호를 넣고 이름을 붙입니다.
4. `scripts/wardrobe.gd`의 `HEROES`와 `scripts/roster.gd`, `scripts/hero_traits.gd`에 새 생존자를 추가합니다. 포즈가 칸을 넘으면 `COLUMN_CUTS`에 경계를 적습니다.
5. `tests/wardrobe.gd`, `tests/expansion.gd`, 화면 캡처로 확인합니다.
