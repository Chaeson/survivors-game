# 밤의 숲 그래픽

> 이 문서의 그림은 2026-12-25에 전부 새 화풍으로 다시 만들었습니다. 지금 게임에 들어 있는 그림은 [아트 리메이크](art-remake.md)를 보세요. 아래는 이전 판의 기록입니다.

2026-12-21에 내장 `image_gen` 도구의 새 이미지 생성 모드로 제작했습니다. 다음은 게임에 사용하는 원본 파일과 각각의 최종 프롬프트입니다.

## 게임 적용 방식

일반 몬스터의 외형은 30초마다 오르는 적 레벨에 따라 정해집니다. 이미 등장한 몬스터는 이전 모습을 유지합니다. 각 시트의 한 행은 한 종류의 이동 모션이며, 왼쪽부터 4프레임 순서로 재생합니다. 전투 중 웨이브 옆에 지금 출현하는 적의 이름이 표시됩니다.

| 웨이브 | 시작 시간 | 몬스터 |
| --- | --- | --- |
| 1 | 00:00 | 가시나무 정령 |
| 2 | 00:30 | 잿빛 늑대 |
| 3 | 01:00 | 안개 망령 |
| 4 | 01:30 | 독버섯 거인 |
| 5 | 02:00 | 그믐 박쥐 |
| 6 | 02:30 | 해골 약탈자 |
| 7 | 03:00 | 비취 거미 |
| 8 | 03:30 | 빈 갑옷 기사 |
| 9 | 04:00 | 붉은 송곳니 |
| 10 | 04:30 | 달의 사제 |

가시숲의 군주는 00:45, 01:45, 02:45에, 월식의 군주는 03:45, 04:45에 등장합니다. 전투 중에는 후반 웨이브와 보스가 나타날 공간을 미리 확보합니다. 자리가 부족하면 화면 밖에 남아 있는 이전 웨이브의 일반 몬스터부터 정리합니다.

바닥은 카메라가 이동할 때 같은 좌표에서 이어집니다. 숲의 나무와 유적은 3×3 시트의 9개 장식으로 구성했고, 이동이나 공격을 막지 않습니다. 불빛과 반딧불은 게임에서 따로 그립니다.

## 1~4단계 · 숲의 생물

[assets/sprites/enemies/dusk.png](../assets/sprites/enemies/dusk.png)

```text
Use case: stylized-concept. A production-ready 2D ACTION RPG ENEMY SPRITE ATLAS for an original moonlit dark forest roguelite. Square image, genuine alpha transparent background. Exactly FOUR rows by FOUR columns. Exactly 16 fully separate complete sprites, NOT a poster. Each ROW represents a different creature species. The FOUR columns of each row depict four consecutive distinct frames of that SAME creature's cycling movement animation, matching features and scale. Three-quarter view facing to the RIGHT, seen slightly from above. CLEARLY change leg positions, silhouette and gait between columns. No other actions or variations. All species are enemies in the same game, coherent finely crafted 16-bit pixel art in the style of detailed gothic fantasy JRPGs. Make the designs stylish, fierce, distinctive, charismatic. Crisp dark 1px outline, bold connected pixel clusters, moonlit cool rim highlight, luminous eyes, deliberate four-tone color ramps, richly shaded but graphic, clear at 50 pixels high. Readable and LIGHT against a dark green field. Small pixel details, not gradients or illustration.
Row 1 from the top: a mischievous thornwood imp with a twisting pointed stump head, twig antlers, green leaf collar, ochre carved face with a glowing tangerine grin and root claws, striding on two short legs.
Row 2 from the top: a feral ash wolf, running on four legs, shaggy moonlit white and blue grey fur, amber eyes, charcoal mane swept back, sharp ivory fangs, crouched, threatening.
Row 3 from the top: a ragged lilac ghost, levitating, hooded shroud curling into a wispy spectral tail, a pitch black face with two intense mint turquoise eyes, clawed hands, gently billowing.
Row 4 from the top: an angry, bulky, squat red-capped mushroom brute, red-orange domed toadstool cap with pale speckles and little leaves, buff cream stem with a grimacing face, woody fists, stomping forward.
ESSENTIAL REGISTRATION: a strict invisible uniform 4x4 square grid. Center each silhouette at the centers 12.5%, 37.5%, 62.5%, 87.5% in X and Y. Same total bounding box size in every row. Every individual pose must fit in the middle 78% of its own square cell with empty alpha gutters on all FOUR sides, never touching another cell. Equal space between rows. Same size in each frame within its row. Keep the entire creature including all horns wings paws and tail in frame. No numbers, icons, text, grid lines, shadows, glow outside the sprite, floor, background, props or vignette. No blur, no perspective scene, no rotations.
```

## 5~8단계 · 어둠의 무리

[assets/sprites/enemies/midnight.png](../assets/sprites/enemies/midnight.png)

```text
Use case: stylized-concept. A production-ready 2D ACTION RPG ENEMY SPRITE ATLAS for an original moonlit dark forest roguelite. Square image, genuine alpha transparent background. Exactly FOUR rows by FOUR columns. Exactly 16 fully separate complete sprites, NOT a poster. Each ROW represents a different creature species. The FOUR columns of each row depict four consecutive distinct frames of that SAME creature's cycling movement animation, matching features and scale. Three-quarter view facing to the RIGHT, seen slightly from above. CLEARLY change leg positions, silhouette and gait between columns. No other actions or variations. All species are enemies in the same game, coherent finely crafted 16-bit pixel art in the style of detailed gothic fantasy JRPGs. Make the designs stylish, fierce, distinctive, charismatic. Crisp dark 1px outline, bold connected pixel clusters, moonlit cool rim highlight, luminous eyes, deliberate four-tone color ramps, richly shaded but graphic, clear at 50 pixels high. Readable and LIGHT against a dark green field. Small pixel details, not gradients or illustration.
Row 1 from the top: a dark amethyst flying vampire bat with large violet scalloped wings, furry head, luminous crimson eyes and two fangs, full wingbeat cycle from high to low to high.
Row 2 from the top: a skeletal woodland raider with an ivory skull, ragged rusty red scarf and tarnished steel helmet, running on two legs carrying a chipped short iron axe.
Row 3 from the top: a large low emerald spider, venomous mandibles, celadon carapace with a bright yellow pear-shaped pattern and eight jointed legs, scuttling on the ground.
Row 4 from the top: a living standing suit of ancient midnight steel plate with an empty helmet, glowing cyan T-shaped visor, torn petrol-blue tabard, broad spiked shoulder plates, heavy mace, striding menacingly.
ESSENTIAL REGISTRATION: a strict invisible uniform 4x4 square grid. Center each silhouette at the centers 12.5%, 37.5%, 62.5%, 87.5% in X and Y. Same total bounding box size in every row. Every individual pose must fit in the middle 78% of its own square cell with empty alpha gutters on all FOUR sides, never touching another cell. Equal space between rows. Same size in each frame within its row. Keep the entire creature including all horns wings paws and tail in frame. No numbers, icons, text, grid lines, shadows, glow outside the sprite, floor, background, props or vignette. No blur, no perspective scene, no rotations.
```

## 9~10단계와 두 보스

[assets/sprites/enemies/eclipse.png](../assets/sprites/enemies/eclipse.png)

```text
Use case: stylized-concept. A production-ready 2D ACTION RPG ENEMY SPRITE ATLAS for an original moonlit dark forest roguelite. Square image, genuine alpha transparent background. Exactly FOUR rows by FOUR columns. Exactly 16 fully separate complete sprites, NOT a poster. Each ROW represents a different creature species. The FOUR columns of each row depict four consecutive distinct frames of that SAME creature's cycling movement animation, matching features and scale. Three-quarter view facing to the RIGHT, seen slightly from above. CLEARLY change leg positions, silhouette and gait between columns. No other actions or variations. All species are enemies in the same game, coherent finely crafted 16-bit pixel art in the style of detailed gothic fantasy JRPGs. Make the designs stylish, fierce, distinctive, charismatic. Crisp dark 1px outline, bold connected pixel clusters, moonlit cool rim highlight, luminous eyes, deliberate four-tone color ramps, richly shaded but graphic, clear at 50 pixels high. Readable and LIGHT against a dark green field. Small pixel details, not gradients or illustration.
Row 1 from the top: a savage muscular blood-red horned wereboar with a shaggy russet mane, ivory tusks, arm bracers and heavy fists, charging upright on two cloven feet.
Row 2 from the top: a ghostly floating funerary oracle in flowing pale blue spectral robes with a tall ivory pointed mask, a golden crescent headpiece and wispy trailing sleeves. A legless levitating body, masks and cloth moving in the wind.
Row 3 from the top: first boss, ancient hulking forest lord, jagged gnarled broad tree shoulders of brown and gold bark covered with moss and green leaves, glowing hot amber eyes in a carved wooden mask and towering split thorn antlers, taking a heavy threatening step, clawlike roots for hands.
Row 4 from the top: final boss, a fearsome imposing sovereign of the eclipse. A stag skull face with crimson fire eyes, elaborate branching ivory antler crown, huge blackened silver pauldrons, ornate gold chestplate with a vivid ruby centerpiece, dark wine-red shredded cape, taking a heavy threatening step, no weapon.
ESSENTIAL REGISTRATION: a strict invisible uniform 4x4 square grid. Center each silhouette at the centers 12.5%, 37.5%, 62.5%, 87.5% in X and Y. Same total bounding box size in every row. Every individual pose must fit in the middle 78% of its own square cell with empty alpha gutters on all FOUR sides, never touching another cell. Equal space between rows. Same size in each frame within its row. Keep the entire creature including all horns wings paws and tail in frame. No numbers, icons, text, grid lines, shadows, glow outside the sprite, floor, background, props or vignette. No blur, no perspective scene, no rotations.
```

## 달빛 숲 바닥

[assets/backgrounds/moonlit_forest.png](../assets/backgrounds/moonlit_forest.png)

```text
Use case: stylized-concept. One SQUARE SEAMLESS TILEABLE edge-to-edge terrain texture for a beautifully crafted top-down 2D pixel art dark fantasy survival RPG, an ancient moonlit forest clearing. View looking vertically down at the ground, orthographic. Absolutely NO sky, horizon, scene perspective or characters. The entire image is a walkable floor in a forest, like an exquisite hand-authored SNES RPG environment. Wide open playfield of dusky blue-green moss, grass and soft patches of cool charcoal teal earth. A broken, winding, sparsely paved old stone trail of worn irregular flat flagstones, half buried in moss and crossed by roots, disappears then reappears. Sparse little clusters of elegant ferns, occasional violet flowers and tiny warm mushrooms, scattered copper leaves, softly shadowed gnarled tree roots only in a few patches. Mottled cool silvery turquoise moonlight filters through an unseen canopy onto the stones in soft irregular pools of light and shade. No large props or obstacles. Calm, subtle, dusky, lush, evocative. Carefully grouped organic shapes, generous dark unadorned ground between details for gameplay, clearly defined tile clusters and visible square PIXELS, no noisy dithering, no gradients, no photographic texture. No hard borders, no edge darkening. Even lighting everywhere, the central 50% is as representative as the rest. Truly seamless opposite edges with mossy grass, no boundary frame. Palette: midnight teal, deep emerald, muted jade, cool slate blue, occasional lavender. Limited saturation and mid-low brightness to ensure heroes stand out, NOT black. Scale: view is about 18 small sprite-heights across, detailed pixel clusters on an approximately 512x512 logical grid. No labels or compass, no interface, no symbols or creatures, no buildings, no sky, no water, no tree trunks standing upright.
```

## 숲의 나무와 유적

[assets/backgrounds/grove.png](../assets/backgrounds/grove.png)

```text
Use case: stylized-concept. Make ONE transparent pixel-art game environmental sprite atlas, a strict regular square 3-by-3 grid of NINE isolated forest scenery objects for a premium dark fantasy top-down RPG. One complete object per cell with generous empty transparent padding. Uniform square canvas, center each object at x/y 1/6, 3/6, 5/6. Each item contained fully in its own cell, 78 percent size, separated on all sides, no overlap. No grid lines or text. Deep moonlit forest theme with muted cool blue-green hues, rich teal canopy highlights and silvery blue edges, restrained moonlight. Chunky crisp pixel clusters at about 64x64 logical pixels per sprite. A three-quarter view from above in a 2D 16-bit pixel art RPG. Elegant, consistent and hand-crafted. Every object is rooted at the bottom and seen from slightly above, with small foot vegetation. No big ground patches or bases.
TOP ROW left to right: a crooked old oak with a full dark jade leafy canopy and a knot of exposed roots, a tall evergreen with layered blue teal branches, a broken hollow tree stump wrapped in pale turquoise mushrooms.
MIDDLE ROW left to right: leaning mossy standing stone with a tiny cyan crescent carved into it, mossy broken ancient stone arch fragment draped in ivy, old ruined stone lantern with a small warm amber flame like a tiny shrine in the woods.
BOTTOM ROW left to right: a fallen decaying trunk with moss and toadstools, a mound of slate boulders with bright green ferns, an old twisted nearly bare dead tree with a few orange leaves and hanging vines.
All NINE items clearly readable. Genuine TRANSPARENT background, NO backdrop, no human, no animal, no labels, no frame or UI, no extra sprites, no floating particles.
```

## 생존자 선택 화면

[assets/backgrounds/forest_title.png](../assets/backgrounds/forest_title.png)

```text
Use case: stylized-concept. One gorgeous vertical 9:19 full-bleed pixel-art title BACKDROP ONLY for an original dark fantasy mobile RPG called Nightfall Survivors. No writing whatsoever. A moonlit Gothic forest seen from ground level at midnight. Framing silhouette of two old enormous trunks covered in twisted roots, midnight blue firs and ivy, small ferns and clusters of tiny golden fireflies. A path of old mossy steps disappearing towards a distant forgotten ruined stone arch and distant blue mist. A large luminous pale ivory full moon in the UPPER RIGHT of the scene at 72 percent across and 25 percent down, partly veiled by delicate cloud wisps and a few bat silhouettes. Moonlight on distant layers of teal conifers. The RIGHT side and center are the focal point. Keep the upper LEFT quarter in cool dark foliage shadow with minimal detail, since white game title type will be overlaid there in-engine. Lower third fades into very dark shadow interrupted by subtle roots, deep green ferns, tiny gold points of light. Handcrafted painterly 16-bit game pixel art, delightful clearly visible square pixel clusters with purposeful stepping and crisp edges, refined palette of deep evergreen, indigo night shadows, peacock blue and cool mint light with very sparse warm gold. Atmospheric, beautiful, haunting, not kitsch. Full-bleed illustration with NO frames, NO logo, NO UI, NO text, NO symbols, NO characters, NO giant objects or wildlife, NO blurry textures and no gradients.
```
