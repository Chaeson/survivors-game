# 폐허의 성당과 황혼의 추적자

> 이 문서의 그림은 2026-12-25에 전부 새 화풍으로 다시 만들었습니다. 지금 게임에 들어 있는 그림은 [아트 리메이크](art-remake.md)를 보세요. 아래는 이전 판의 기록입니다.

내장 이미지 생성 도구로 새로 제작한 원본과 생성 요청을 기록했습니다. 캐릭터와 몬스터는 4열 시트로 사용하며, 적의 행별 프레임 영역과 표시 크기는 `scripts/forest_bestiary.gd`에서 조절합니다. 성당 장식은 이동을 막지 않습니다.

## 황혼의 추적자

아래는 첫 제작 요청입니다. 현재 게임의 기본 시트에는 [추적자 비율 조정](warden-proportions.md)이 반영되어 있습니다.

[assets/sprites/player/survivors/warden.png](../assets/sprites/player/survivors/warden.png)

```text
Use case: stylized-concept. Create an original 2D action roguelite game character sprite sheet. A single new adult dark elf bounty hunter woman, short windswept silver hair, deep teal half cloak with high fur collar, dark leather boots, bronze lamellar chest armor, teal scarf, with a large circular bronze bladed throwing disc edged in luminous cyan in right hand. No bow. Strong action silhouette, high quality carefully hand-pixelled 16-bit JRPG pixel art, dark forest night dungeon style, warm pale face, readable eyes, 3-head-tall adult proportions, full body, slightly turned to viewer's RIGHT in every cell. Black pixel contour. ONE perfectly square transparent PNG game atlas, exactly 4 evenly spaced columns by 4 evenly spaced rows of animation frames. Each cell is precisely the same size, fully transparent empty padding, no grid lines, no labels or text. Each sprite centered fully in its own cell with at least 10% padding at every side, constant size, consistent design and feet baseline. ROW ONE: four similar idle breathing poses. ROW TWO: four distinct sequential running poses rightward in place, left foot forward then both feet close then right foot forward then both feet close, cape trails behind. ROW THREE: four sequential right-handed spinning throwing attack poses wind-up, sweeping the circular disc up, throwing it forward, follow through. ROW FOUR: hurt recoil, losing balance, falling to knees, lying dead on the ground curled on her side. No ground, no scenery, no shadows, no text, absolutely no other characters. 16 discrete full body poses.
```

## 성당 바닥

[assets/backgrounds/cathedral.png](../assets/backgrounds/cathedral.png)

```text
Use case: stylized-concept. ONE seamless perfectly tileable square texture covering a 2D top-down mobile dark-fantasy pixel-art roguelite game arena, the floor of a ruined moonlit gothic cathedral. Orthographic straight-down FLOOR ONLY. Stunning art-directed detailed 16-bit dark navy indigo blue-violet stone mosaic in fine crisp pixel art, slightly chipped uneven large offset rectangular flagstones, occasional scattered chipped slate and creeping fine hairline cracks, subtle seams, faint desaturated lilac reflected moonlight, very sparse dried burgundy rose petals. In center of canvas one large ancient engraved 12-point compass rose mosaic with two thin concentric gold-inlaid worn rings, subtle intricate gothic quatrefoil ornamentation, muted dark gold, flat into the stone, 43 percent of canvas width, weathered and faded very low contrast. Dim and atmospheric, keep floor dark with low visual contrast so colorful enemies will be legible over it. Art inspired by classic handcrafted pixel RPG battlefields. Exactly edge-to-edge, consistent exposure all edges, no gradient, same dark navy flagstones at all edges. No sky, no horizon, no characters, no banners, no text, no shadows at edges, no HUD, no labels, no objects, no leaping perspective. One continuous game floor, never a sprite sheet.
```

## 성당 장식

[assets/backgrounds/relics.png](../assets/backgrounds/relics.png)

```text
Use case: stylized-concept. One perfectly regular square transparent 3 columns by 3 rows atlas of NINE separate gothic cathedral props, original pixel art assets for an atmospheric 2D dark fantasy top-down action RPG. Each object centered at the exact center of its cell. 12% generous transparent padding all sides per cell, none touch each other, no ground plane or tile. Three-quarter elevated front view from slightly above, extremely detailed coherent hand-made 16bit pixel art style, slate indigo gothic stone, stained glass in muted violet, tarnished brass and warm amber candlelight. Row 1 left to right: shattered tall gothic lancet stained glass window in carved stone tracery with broken edge, broken ornamental marble column with rubble, toppled dark stone grave slab with carved sun emblem. Row 2 left to right: small cluster of burning wax offering candles, ruined gothic stone altar with burgundy altar cloth, lit antique brass candelabra. Row 3 left to right: diagonally lying fallen marble column, cluster of purple shattered stained-glass debris, imposing weathered hooded angel statue on pedestal with broken wings. Readable silhouettes, clean dark ink pixel contour and high quality artisan clusters. 9 independent items in equal cells. No background, no floor. No surrounding glows or floating particles, no border, no text, no labels, no grid lines, no UI.
```

## 성당 몬스터와 보스

[assets/sprites/enemies/abbey.png](../assets/sprites/enemies/abbey.png)

```text
Create a transparent 4x4 grid sprite atlas of enemies for a beautiful top down 2D pixel action mobile game, haunted cathedral setting. Square canvas, exactly four equal columns and four equal rows with transparent space around each sprite. Each row contains FOUR sequential movement frames of ONE specific ORIGINAL creature. Each object centered in its own cell, no overlap, constant size within each row. Frame to frame show obvious changes in the wing, arm and foot positions during motion. Every creature faces screen RIGHT in a slight three quarter view. Crisp dark pixel art outlines and subtle cool overhead highlights, with jewel accents, rich detail still legible at 64 pixels per sprite, elegant gothic 16-bit hand-pixelled style. ROW 1 four running frames of a scampering stone gargoyle with small black bat wings and luminous lilac eyes. ROW 2 four floating frames of a ghost nun, slender torn pale veils, dark hollow face, clutching glowing yellow candlestick. ROW 3 four stalking poses of a tall intimidating dark bronze hooded executioner knight carrying an enormous heavy brass bell and chains. ROW 4 four powerful different wing flap poses of a large original 'fallen archangel' boss with torn black wings, golden shattered halo, hollow golden face plate, long burgundy brocade robes and a radiant long spear. Full head to toe including all weapons and wings within each cell. No text, no UI, no strokes between cells, no halos around sprites apart from boss head, no background art, no floor and no ground shadows.
```
