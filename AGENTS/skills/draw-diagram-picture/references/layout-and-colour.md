# Layout and colour

## Canvas

- 1600 by 980 is the default. It shares well as a 16:9 image and leaves room for three zones.
- Render at 1.5 times: `2400 x 1470`. Text below 9.5 px in the design reads badly at 1x.
- The paper background is a vertical gradient from `#fdfcf9` to `#f5f3ec`. Ink is `#22323c`, muted text is `#6d7d88` or `#5b7285`.

## Grid

- Side panels: 360 wide, 40 px from the canvas edge.
- Centre zone: the remainder, with an 80 px gap to each panel.
- Panels start at y 96 and end level with the bottom of the centre shape.
- Title at y 48, subtitle at y 72, both centred on the canvas midpoint.
- Card rhythm: 70 tall with an 8 px gap. A card that holds two rows is 84 tall.
- Caption under the centre shape, then the legend, with 34 px between them.

## Type

| Element | Size | Weight |
|---|---|---|
| Title | 22 | 600 |
| Subtitle | 12.5 | 400 |
| Panel header | 14.5 | 700, letter-spacing 1.3 |
| Card title | 13.5 | 600 |
| Card note | 10.5 | 400 |
| Badge | 9 | 700, letter-spacing 0.7 |
| Band label | 9.5 | 700, letter-spacing 2 |
| Entity pill | 9.5 to 11.5 | 500 |
| Caption and legend | 11 to 12 | 400 |

Use one font stack for the whole file: `-apple-system, 'Helvetica Neue', Helvetica, Arial, sans-serif`.

## Measure text before sizing a box

An SVG renderer does not reflow text, so the box must be wider than the label. Estimate the width as
`characters × fontSize × 0.58` for the stack above. Overestimate on purpose: a wide pill reads fine, an
overflowing one does not. When a label list may not fit one row, give the band more height and use two rows.

## Shapes

- Card: rounded rect, radius 10, white fill, hairline stroke in the zone's accent colour.
- Badge: pill of height 18, radius 9, tinted fill, no stroke.
- Entity pill: height 20 to 22, radius half the height, `rgba(255,255,255,0.15)` on dark bands,
  `rgba(255,255,255,0.55)` on light bands.
- Arrow: 2.2 px stroke, arrowhead marker 7 x 7, corner radius 12 through a quadratic curve.
- Annotation box: dashed stroke, `4 3`, tinted fill.

## Colour system

| Meaning | Ink | Fill |
|---|---|---|
| Plain code | `#2f9e5f` | `#e3f5ea` |
| One model call | `#2f6fb0` | `#dfeaf7` |
| A person decides | `#7b4fc0` | `#efe6fa` |
| First pipeline | `#2f6fb0` | `#f4f8fd` panel |
| Second pipeline | `#c06a1e` | `#fdf6ee` panel |

Centre-shape ramp, darkest at the top: `#16455a`, `#1f5a72`, `#2f7589`, `#66a3b4`, `#a7cdd7`. White text
on the first three, `#12323d` on the last two. Never rely on colour alone: the badge states CODE, AI, or
HUMAN as a word.

## Stepped pyramid

Ten lines of arithmetic make a stepped pyramid with labelled bands. Give each band a height and a width,
then centre every band on the same x:

```ts
const CX = 800
const bands = [
  { name: "GLOBAL", y0: 230, height: 120, width: 200, bg: "#16455a", dark: true },
  { name: "DOMAIN", y0: 350, height: 120, width: 320, bg: "#1f5a72", dark: true },
  // ...each band 120 wider than the one above it
]
const rect = (b) => `<rect x="${CX - b.width / 2}" y="${b.y0}" width="${b.width}" height="${b.height}" fill="${b.bg}"/>`
```

A smooth triangle gives the top bands no room for a label. A stepped pyramid keeps every band wide enough
for its name and still reads as a pyramid.
