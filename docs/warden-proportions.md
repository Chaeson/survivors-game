# 황혼의 추적자 비율 조정

## 두 번째 조정

첫 조정에서 옆머리가 넓어져 같은 크기로 표시한 별빛 사냥꾼보다 머리가 커 보였습니다. 두 번째 조정에서는 얼굴과 옆머리를 줄이고 다리 길이를 조금 늘렸습니다. 의상실과 전투 화면은 같은 시트를 사용합니다.

기본 의상 첫 대기 자세를 191×191 칸에 놓고 비교했습니다. 알파값이 0.5를 넘는 부분을 기준으로 키를 재고, 위쪽 20% 구간에서 머리카락을 포함한 최대 가로 범위를 구했습니다. 표의 픽셀 수는 반올림한 값입니다.

| 비교 대상 | 머리 폭 | 키 | 키 대비 머리 폭 |
| --- | ---: | ---: | ---: |
| 초기 추적자 | 48 px | 164 px | 29% |
| 첫 조정 | 77 px | 176 px | 44% |
| 두 번째 조정 | 59 px | 168 px | 35% |
| 별빛 사냥꾼 | 63 px | 176 px | 36% |

장식이 있는 의상은 묶은 머리와 뿔의 길이가 서로 달라 기본 의상과 얼굴, 턱선, 어깨의 위치를 나란히 비교합니다.

### 두 번째 조정에 사용한 요청

이전 시트 네 장은 이 Mac의 `build/warden-options/`에 보관했습니다. 기본 의상을 수정한 뒤 그 결과물을 나머지 세 의상의 공통 원본으로 사용했습니다. 의상별로 망토, 갑옷, 무기와 머리 장식을 따로 지정했습니다.

#### 기본 의상

```text
Edit this transparent 4 by 4 sprite atlas, keeping the same sixteen complete poses and exactly the same art direction. Make ONE anatomy correction across every pose. This adult female elf currently has a slightly oversized wide head. Draw the head, face and hair 17% NARROWER and 12% SHORTER. Trim excess volume from the side locks. Target the crown-to-chin height of one quarter of her standing height, about 3.9 heads tall. Keep her total standing height and the bottom foot anchors, giving the saved height to her legs. Retain an athletic compact fantasy RPG silhouette, turquoise eyes and her recognizable confident adult features. Keep the short swept-back silver hair with small pointed ear, cream fur collar, dark teal scarf and cloak, bronze armor, leather boots, and gold throwing ring with a turquoise blade.
Preserve the rich, detailed pixel art, dark fine outlines, crisp pixel clusters, and original colors. Keep a square PNG with true alpha transparency and the exact same aligned four columns and four rows, NO opaque background. Leave clear transparent gutters between sprites. No grid lines, floor, shadows, halo, background, guide marks or text. Row 1 four idle positions facing right, row 2 four alternating running strides, row 3 the four phases of a ring throw to the right, row 4 recoil, stagger, kneel then lie on the ground. Keep each of these in its original position within the cell. All weapons and the entire body and cape must fit inside each individual cell.
```

#### 서리꽃, 새벽의 망토, 붉은 달

아래 공통 요청의 `COSTUME` 위치에 각 의상의 문장을 넣었습니다.

```text
Edit this 4x4 transparent sprite sheet of an adult elven warrior. Exactly match her body, head width, face size, proportions, hairline, sideways pointed ears, expression and all sixteen poses. Only change her outfit, giving it a distinct silhouette. COSTUME
Retain her exact adult features, turquoise eyes and elegant silver hair. Keep every sprite at its original size and place in its own cell, four columns, four rows, with transparent gutters between all sixteen full sprites. Match this crisp pixel fantasy RPG art style and dark fine outlines. Row one idle x4, row two running right x4, row three throwing the ring to the right in four phases, row four staggering then kneeling and lying on the ground. Transparent background with zero alpha. No floor, background, shadows, grid, text, extra objects, or cropping.
```

- **서리꽃** Frost Blossom outfit. Replace the teal cape with a magnificent mantle of large angular and overlapping blue ice feathers outlined in icy silver, a white fur collar, silver and gunmetal plated armor, steel armored boots. Her swept-back silver hair has small spiked dark icy tips. Her throwing ring is a silver wheel with three small cyan ice blades.
- **새벽의 망토** Dawn outfit. Gather her hair into a high flowing silver ponytail with a gold tie. Golden wing-shaped pauldrons, an ivory feathered cape with teal underlining, fitted gold breastplate, ivory skirt armor with gold trim over dark leggings and golden armored boots. A golden sun disc with short pointed rays is her throwing ring.
- **붉은 달** Blood Moon outfit. A pair of slim swept-back black horns above her elven ears, a high dark red scarf, a torn billowing crimson cape with pointed tails, dark spiked steel armor with red accents and black boots. Her throwing ring is a scarlet crescent-edged chakram with silver blades.

## 첫 조정 기록

2026년 12월 22일에 내장 이미지 생성 도구로 기존 의상 시트 네 장을 각각 수정했습니다. 별빛 사냥꾼과 비슷한 비율이 되도록 얼굴과 머리를 키우고 팔다리 길이를 조정했습니다. 각 시트에서 대기, 달리기, 투척, 피격과 쓰러짐 동작을 합쳐 16개 프레임을 사용합니다. 히트박스와 전투 수치는 유지했습니다.

| 적용 시트 | 사용한 요청 |
| --- | --- |
| [기본 의상](../assets/sprites/player/survivors/warden.png) | 기본 의상 |
| [서리꽃](../assets/sprites/player/survivors/costumes/frost_warden.png) | 장식이 있는 의상 |
| [새벽의 망토](../assets/sprites/player/survivors/costumes/dawn_warden.png) | 장식이 있는 의상 |
| [붉은 달](../assets/sprites/player/survivors/costumes/blood_warden.png) | 장식이 있는 의상 |

각 요청에는 편집할 의상의 기존 투명 시트 한 장을 첨부했습니다. 의상별 장식과 무기는 해당 시트의 디자인을 따릅니다. 편집 전 시트는 이 Mac의 `build/warden-v1/`에 보관했습니다.

### 기본 의상

```text
Edit this transparent 4x4 sprite atlas. Keep the exact same character, hairstyle, face, costume, colors, weapons, attack poses, and the clear empty TRANSPARENT background. Only change her body proportions in all sixteen cells. She is a grown female fantasy elf ranger with turquoise eyes, medium tan face, swept back short white hair and pointed ear, wearing a deep teal cloak and cream fur collar, bronze cuirass and boots, equipped with the round gold and cyan throwing ring. She must look like the same woman with an adult, confident face.
The head is currently too small. Redraw her with the proportions of a premium Japanese pixel action RPG hero, about 3.5 heads tall. Make the head and recognizable face 35 percent bigger, including her eyes, and shorten the legs and torso slightly to compensate. Aim for the entire head (top of hair to bottom of chin) occupying 28 to 30 percent of her height in the standing poses. Total standing height must remain the same. Keep graceful grown-up proportions and distinct detailed boots. Crisp, clean pixel clusters and strong dark contours. Match original detail, consistent readable features and contrast at small size.
Keep the exact 4 column x 4 row layout with each of the original poses centered in its original cell, constant size and feet baseline. Exactly 16 complete full body sprites. First row four idle poses with fluttering cape, second row four alternating running steps to the right, third row four sequential throwing ring attacks to the right, bottom row recoil, stagger, kneel, lying down. Transparent PNG with ZERO alpha on background. Clear transparent gutters between poses. No white or gray halo, no ground, backgrounds, shadows, grid, text, or extra effects.
```

### 장식이 있는 의상

```text
Edit this transparent 4x4 sprite atlas. Keep the exact same character, hairstyle, face, costume, colors, weapons, attack poses, and the clear empty TRANSPARENT background. Only change her body proportions in all sixteen cells. She is a grown female fantasy elf ranger with turquoise eyes, medium tan face, swept back short white hair and pointed ear, wearing a deep teal cloak and cream fur collar, bronze cuirass and boots, equipped with the round gold and cyan throwing ring. She must look like the same woman with an adult, confident face.
The head is currently too small. Redraw her with the proportions of a premium Japanese pixel action RPG hero, about 3.5 heads tall. Make the head and recognizable face 35 percent bigger, including her eyes, and shorten the legs and torso slightly to compensate. Aim for the entire head (top of skull to bottom of chin, excluding horns, ponytail, ornaments and animal ears) occupying 28 to 30 percent of her height in the standing poses. Total standing height must remain the same. Keep graceful grown-up proportions and distinct detailed boots. Crisp, clean pixel clusters and strong dark contours. Match original detail, consistent readable features and contrast at small size.
Keep the exact 4 column x 4 row layout with each of the original poses centered in its original cell, constant size and feet baseline. Exactly 16 complete full body sprites. First row four idle poses with fluttering cape, second row four alternating running steps to the right, third row four sequential throwing ring attacks to the right, bottom row recoil, stagger, kneel, lying down. Transparent PNG with ZERO alpha on background. Clear transparent gutters between poses. No white or gray halo, no ground, backgrounds, shadows, grid, text, or extra effects.
```
