# 생존자 의상 제작 기록

> 이 문서의 그림은 2026-12-25에 전부 새 화풍으로 다시 만들었습니다. 지금 게임에 들어 있는 그림은 [아트 리메이크](art-remake.md)를 보세요. 아래는 이전 판의 기록입니다.

황혼의 추적자 네 의상에는 [얼굴과 체형 조정](warden-proportions.md)을 추가로 적용했습니다.

생존자 네 명의 기본 시트를 각각 참조해 내장 이미지 생성 도구로 투명 배경의 전용 의상 시트 12장을 만들었습니다. 한 시트에는 대기, 달리기, 공격, 피격과 쓰러짐이 네 행에 걸쳐 총 16프레임으로 들어 있습니다. 전체 시트의 크기는 1254×1254픽셀입니다.

의상마다 투구, 머리 장식, 견갑, 날개, 망토와 무기의 외곽이 다릅니다. 의상실과 전투 모두 `scripts/wardrobe.gd`의 프레임 경계를 사용합니다. 캐릭터 본체의 충돌 영역과 무기 피해량은 유지합니다.

| 의상 | 검의 수호자 | 별빛 사냥꾼 | 달의 마도사 | 황혼의 추적자 |
| --- | --- | --- | --- | --- |
| 서리꽃 | 얼음 투구와 대검 | 깃털 모자와 눈꽃 지팡이 | 큰 챙과 얼음 결정 | 얼음 견갑과 고리칼 |
| 새벽의 망토 | 날개 투구와 태양 방패 | 월계관과 태양 지팡이 | 광륜과 깃털 날개 | 묶은 머리와 태양 고리칼 |
| 붉은 달 | 굽은 뿔과 흑철 대검 | 깃털 견갑과 붉은 지팡이 | 악마의 뿔과 박쥐 날개 | 찢어진 스카프와 핏빛 고리칼 |

아래는 캐릭터별 원본, 결과물과 최종 생성 요청입니다. 원본은 그대로 보관했습니다.

## 서리꽃 · 검의 수호자

[기본 시트](../assets/sprites/player/survivors/guardian.png) · [frost_guardian.png](../assets/sprites/player/survivors/costumes/frost_guardian.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original swordsman. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new frost costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. The glacier sentinel. Replace his hood with a large angular open-faced ice crown helmet with three sharp pale cyan ice spires. Massive asymmetric glacier-crystal shoulder plates, snowy white fur collar, layered silver cuirass over dark cobalt, split pointed ice pennants instead of his green cape. His sword is a broad angular translucent ice-blue crystal cleaver with a diamond point and frost-white edge. Keep tan face and dark fringe visible.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four sequential sword attack poses, windup, strike, follow through, recovery with small luminous blade arcs, sparse tightly bounded icy cyan effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 서리꽃 · 별빛 사냥꾼

[기본 시트](../assets/sprites/player/survivors/hunter.png) · [frost_hunter.png](../assets/sprites/player/survivors/costumes/frost_hunter.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original silver-haired male spell hunter. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new frost costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. The northern falconer. Windswept short silver hair and blue eyes visible under a broad flat blue winter ranger hat with a strongly swept long white feather on the left. A shaggy white fur mantle, tight navy brigandine, very long twin ice scarf tails, free legs and silver high boots, no long coat. Magic staff crowned by a striking six-point ice star.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four stages aiming the staff and casting a small magical bolt to the right, sparse tightly bounded icy cyan effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 서리꽃 · 달의 마도사

[기본 시트](../assets/sprites/player/survivors/mage.png) · [frost_mage.png](../assets/sprites/player/survivors/costumes/frost_mage.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original female moon mage. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new frost costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. The snow witch. Pale lavender flowing hair and violet eyes, enormous wide brimmed sharply pointed indigo witch hat with an ice flower and tapered icicle ornaments instead of the hood. Small white fur collar, ice-petal layered sky blue bell skirt with icicle hem. She floats a large brilliant cyan faceted diamond crystal above an open palm.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four stages extending the palm forward to cast a small orb to the right, sparse tightly bounded icy cyan effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 서리꽃 · 황혼의 추적자

[기본 시트](../assets/sprites/player/survivors/warden.png) · [frost_warden.png](../assets/sprites/player/survivors/costumes/frost_warden.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original female dark elf disk hunter. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new frost costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. The blizzard lynx. Keep the tall lean dark elf woman with silver hair and medium tan complexion. Replace cloak with splayed sheets of angular icicle armor on her upper back, white lynx pelt cowl with two unmistakable pointed ears and a fur ruff, open face. Dark fitted navy leathers and silver thigh armor. In right hand she holds a hollow throwing ring edged in three chunky icy triangular blades.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four stages of winding up and throwing the ring blade to the right, sparse tightly bounded icy cyan effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 새벽의 망토 · 검의 수호자

[기본 시트](../assets/sprites/player/survivors/guardian.png) · [dawn_guardian.png](../assets/sprites/player/survivors/costumes/dawn_guardian.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original swordsman. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new dawn costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. Sun paladin. Open-faced gold and ivory winged helmet with a pair of sculpted tall upswept feather wings, dark hair and tan face visible. Great layered white feathered pauldrons, ivory enamel plate, short cream banner cape with embroidered gold sun, a golden flared crossguard sunblade with a blazing straight pearl blade, small round sun buckler on the opposite forearm. Majestic and bright.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four sequential sword attack poses, windup, strike, follow through, recovery with small luminous blade arcs, sparse tightly bounded sun-gold effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 새벽의 망토 · 별빛 사냥꾼

[기본 시트](../assets/sprites/player/survivors/hunter.png) · [dawn_hunter.png](../assets/sprites/player/survivors/costumes/dawn_hunter.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original silver-haired male spell hunter. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new dawn costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. Herald of the East. NO hat. Swept silver hair and blue eyes; gold laurel around temples, a high arc of gilded white feathers on ONE shoulder, asymmetrical priestly cream-and-gold stole draping over a fitted dark vest, two long saffron ribbons drifting behind to the left, white riding boots. Short scepter topped by a gold spiked hollow sun wheel around an amber crystal.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four stages aiming the staff and casting a small magical bolt to the right, sparse tightly bounded sun-gold effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 새벽의 망토 · 달의 마도사

[기본 시트](../assets/sprites/player/survivors/mage.png) · [dawn_mage.png](../assets/sprites/player/survivors/costumes/dawn_mage.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original female moon mage. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new dawn costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. Dawn seraph. Open head with flowing lavender hair and a floating thin golden sun halo. Distinct elegant pair of broad white feathered angel wings rising on her back, fanned behind. Sleeveless white flowing ceremonial dress with golden scalloped overskirt, flaring trumpet sleeves, tiny sun symbols. She conjures a radiant honey-gold miniature sun floating above her open hand.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four stages extending the palm forward to cast a small orb to the right, sparse tightly bounded sun-gold effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 새벽의 망토 · 황혼의 추적자

[기본 시트](../assets/sprites/player/survivors/warden.png) · [dawn_warden.png](../assets/sprites/player/survivors/costumes/dawn_warden.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original female dark elf disk hunter. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new dawn costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. Sun Valkyrie. Tall lean dark elf woman with silver hair pulled into a high long flying ponytail secured with gold, medium tan face, pair of long gold feather ear fins. Replace green cloak with compact white falcon wings folded from big gilded shoulder guards, ivory ring mail, short layered gold and white armored skirt and greaves. Large sun wheel with a hollow center and pointed golden rays in right hand.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four stages of winding up and throwing the ring blade to the right, sparse tightly bounded sun-gold effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 붉은 달 · 검의 수호자

[기본 시트](../assets/sprites/player/survivors/guardian.png) · [blood_guardian.png](../assets/sprites/player/survivors/costumes/blood_guardian.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original swordsman. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new blood costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. Black iron dread knight. Open-faced obsidian helmet with two prominent curved ram horns sweeping outwards then up. Tan face framed by dark locks. Jagged spiked shoulder plates, heavy black iron armor, ruby crescent on breastplate, torn wine red cape split into fluttering bat-like points. Wields a heavy slightly curved serrated black greatsword with a bright crimson cutting edge. No green hood.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four sequential sword attack poses, windup, strike, follow through, recovery with small luminous blade arcs, sparse tightly bounded scarlet effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 붉은 달 · 별빛 사냥꾼

[기본 시트](../assets/sprites/player/survivors/hunter.png) · [blood_hunter.png](../assets/sprites/player/survivors/costumes/blood_hunter.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original silver-haired male spell hunter. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new blood costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. Crimson huntsman. Silver spiky hair, asymmetrical short dark horns sweeping backward. Dramatic pointed high vampire collar, ruby clasp, raven feather half-mantle on one shoulder, tailored black leather with slashed crimson tailcoat, tall boots. Wields a hooked black staff ending in a large upward open red crescent enclosing a glowing ruby eye.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four stages aiming the staff and casting a small magical bolt to the right, sparse tightly bounded scarlet effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 붉은 달 · 달의 마도사

[기본 시트](../assets/sprites/player/survivors/mage.png) · [blood_mage.png](../assets/sprites/player/survivors/costumes/blood_mage.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original female moon mage. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new blood costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. Eclipse enchantress. Remove hood, stars and round cape. Pale long lavender hair, two tall smooth black horns in sweeping lyre shape framing a small ruby, dramatic bat wing silhouette extending from her back, long high-necked black and garnet gothic dress with a deeply scalloped tattered trailing hem, a levitating red-black eclipse orb on her palm.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four stages extending the palm forward to cast a small orb to the right, sparse tightly bounded scarlet effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```

## 붉은 달 · 황혼의 추적자

[기본 시트](../assets/sprites/player/survivors/warden.png) · [blood_warden.png](../assets/sprites/player/survivors/costumes/blood_warden.png)

```text
Use case: identity-preserve. Edit target: the attached transparent 4 by 4 game sprite sheet of ONE original female dark elf disk hunter. Make a replacement 16-frame animation atlas of the SAME character wearing an entirely new blood costume. Preserve their face, build, proportions, facing right, pose and placement in each frame. Redesign the outer contour boldly so even a solid black silhouette looks different. The red moon reaver. Tall athletic dark elf woman, swept silver hair tied in a spiky high topknot, visible medium tan face between two long obsidian horns swept backward. Compact spiny black shoulder armor, black fitted coat and thigh guards, brilliant red torn scarf with long forked tails forming bat wings trailing far left instead of her cloak. Right hand wields a sharp crimson ring blade with curved scythe teeth and a hollow center.
All 16 cells must contain the same NEW outfit with consistent weapons and colors throughout. Beautifully hand-pixelled high-end 2D dark fantasy RPG sprites. Match chunky dark pixel outlines, high contrast crisp light, clean pixel clusters and detailed bright highlights of the reference. Transparent square canvas. Exactly FOUR columns by FOUR rows with invisible grid, every equal cell centered, generous CLEAR TRANSPARENT gutters vertically and horizontally. No limb, weapon or effect may touch a neighboring cell, no clipping at edges. Slightly scale down uniformly to fit new silhouette inside each cell. No text, no labels, no frames, no scenery, no ground or shadow, no floor, no checkerboard, no extra figures.
Row 1: four similar idle stances, slight cloth flutter. Row 2: four running strides moving to viewer RIGHT alternating legs, mantle fluttering. Row 3: four stages of winding up and throwing the ring blade to the right, sparse tightly bounded scarlet effect. Row 4: four falling poses exactly as reference, recoiling then kneeling then collapsing then laying flat on their side defeated, no gore. Clean fully transparent background.
```
