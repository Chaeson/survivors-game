# 생존자 캐릭터 아트

> 이 문서의 그림은 2026-12-25에 전부 새 화풍으로 다시 만들었습니다. 지금 게임에 들어 있는 그림은 [아트 리메이크](art-remake.md)를 보세요. 아래는 이전 판의 기록입니다.

2026-12-18에 내장 `image_gen` 도구로 생성한 이 프로젝트용 원본 이미지입니다. 각 파일은 투명 배경의 4×4 프레임 시트입니다. 행 순서는 대기, 달리기, 공격, 피격·쓰러짐이며, `survivor_sprite.gd`에서 프레임으로 분리합니다.

## guardian

최종 파일: `assets/sprites/player/survivors/guardian.png`

사용 프롬프트:

```
Use case: stylized-concept. Asset type: production-ready 2D top-down action RPG animated character sprite sheet, to replace a crude placeholder in Nightfall Survivors. Primary request: A moon knight in beautifully detailed silver plate armor, dark emerald cape and hood, warm tan face with determined eyes, gold trim, a long silver sword. Heroic, elegant proportions, three heads tall, no baby face.
Create ONE perfectly regular 4-column by 4-row sprite atlas on a genuinely TRANSPARENT background, square canvas, exactly 16 separate poses of the SAME character, one per equal-sized cell. No other characters, no titles, no grid lines, no labels, no UI. Every character is identically sized, consistently lit, aligned to the same foot baseline in its own cell, and completely contained inside its cell with generous transparent margins including the weapon. Same 3/4 view facing screen-right throughout; the game mirrors frames for left-facing. Camera slightly above character like a premium pixel-art roguelite.
Row 1: four looping idle/breathing poses, subtly moving cloak and shoulders.
Row 2: four distinct running cycle poses, alternating legs and arms, flying cloak. Clearly show different foot positions.
Row 3: four sequential attack poses: windup, strong attack, follow-through, recovery. Visible sweeping sword slash in frames 2 and 3, with a restrained pale silver trail.
Row 4: four sequential hurt / defeat poses: recoil, crouch, falling, lying down, same character, no blood.
Style: exquisite handcrafted crisp pixel art, readable clusters and bold dark outline, restrained 20-color palette, luminous highlights, dimensional 3-tone shading. Each pose has about 48 x 64 logical pixels, enlarged cleanly with hard pixel edges to its source cell. No gradients, no antialiasing, no vector shapes, no 3D render, no photorealism, no blurry miniature illustration. This must look substantially better than a generic flat vector human. All 16 frames have consistent anatomy, clothing and weapon. No baked shadow or floor.
```

## hunter

최종 파일: `assets/sprites/player/survivors/hunter.png`

사용 프롬프트:

```
Use case: stylized-concept. Asset type: production-ready 2D top-down action RPG animated character sprite sheet, to replace a crude placeholder in Nightfall Survivors. Primary request: A silver-haired spell hunter in a dark teal leather long coat, brass buckles, shoulder mantle, brown boots, carrying a short silver magic staff with a luminous ice-blue crystal. Agile lean silhouette, expressive confident face, three heads tall.
Create ONE perfectly regular 4-column by 4-row sprite atlas on a genuinely TRANSPARENT background, square canvas, exactly 16 separate poses of the SAME character, one per equal-sized cell. No other characters, no titles, no grid lines, no labels, no UI. Every character is identically sized, consistently lit, aligned to the same foot baseline in its own cell, and completely contained inside its cell with generous transparent margins including the weapon. Same 3/4 view facing screen-right throughout; the game mirrors frames for left-facing. Camera slightly above character like a premium pixel-art roguelite.
Row 1: four looping idle/breathing poses, subtly moving cloak and shoulders.
Row 2: four distinct running cycle poses, alternating legs and arms, flying cloak. Clearly show different foot positions.
Row 3: four sequential attack poses: windup, strong attack, follow-through, recovery. Visible small cyan magical cast in frames 2 and 3, with a restrained arcane sparkle.
Row 4: four sequential hurt / defeat poses: recoil, crouch, falling, lying down, same character, no blood.
Style: exquisite handcrafted crisp pixel art, readable clusters and bold dark outline, restrained 20-color palette, luminous highlights, dimensional 3-tone shading. Each pose has about 48 x 64 logical pixels, enlarged cleanly with hard pixel edges to its source cell. No gradients, no antialiasing, no vector shapes, no 3D render, no photorealism, no blurry miniature illustration. This must look substantially better than a generic flat vector human. All 16 frames have consistent anatomy, clothing and weapon. No baked shadow or floor.
```

## mage

최종 파일: `assets/sprites/player/survivors/mage.png`

사용 프롬프트:

```
Use case: stylized-concept. Asset type: production-ready 2D top-down action RPG animated character sprite sheet, to replace a crude placeholder in Nightfall Survivors. Primary request: A mysterious young moon sorceress in a rich midnight-plum hooded robe, silver moon clasps, layered blue-purple cloth, pale expressive face and white hair, conjuring a small luminous cyan orb in one hand. Elegant, three heads tall, no oversized wizard hat.
Create ONE perfectly regular 4-column by 4-row sprite atlas on a genuinely TRANSPARENT background, square canvas, exactly 16 separate poses of the SAME character, one per equal-sized cell. No other characters, no titles, no grid lines, no labels, no UI. Every character is identically sized, consistently lit, aligned to the same foot baseline in its own cell, and completely contained inside its cell with generous transparent margins including the weapon. Same 3/4 view facing screen-right throughout; the game mirrors frames for left-facing. Camera slightly above character like a premium pixel-art roguelite.
Row 1: four looping idle/breathing poses, subtly moving cloak and shoulders.
Row 2: four distinct running cycle poses, alternating legs and arms, flying cloak. Clearly show different foot positions.
Row 3: four sequential attack poses: windup, strong attack, follow-through, recovery. Visible small cyan magical cast in frames 2 and 3, with a restrained arcane sparkle.
Row 4: four sequential hurt / defeat poses: recoil, crouch, falling, lying down, same character, no blood.
Style: exquisite handcrafted crisp pixel art, readable clusters and bold dark outline, restrained 20-color palette, luminous highlights, dimensional 3-tone shading. Each pose has about 48 x 64 logical pixels, enlarged cleanly with hard pixel edges to its source cell. No gradients, no antialiasing, no vector shapes, no 3D render, no photorealism, no blurry miniature illustration. This must look substantially better than a generic flat vector human. All 16 frames have consistent anatomy, clothing and weapon. No baked shadow or floor.
```
