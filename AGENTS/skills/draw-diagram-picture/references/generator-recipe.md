# Generator recipe

Write one TypeScript file next to the picture. Data at the top, geometry in the middle, the SVG template at
the bottom, then a render command.

## Skeleton

```ts
import fs from "node:fs"

const PILL = { padX: 9, gap: 7 }
const widthOf = (label: string, fontSize: number) => label.length * fontSize * 0.58

function pillRow(labels: string[], fontSize: number, cx: number, y: number, h: number, dark: boolean) {
  const widths = labels.map((l) => widthOf(l, fontSize) + PILL.padX * 2)
  const total = widths.reduce((a, b) => a + b, 0) + PILL.gap * (labels.length - 1)
  let x = cx - total / 2
  return labels
    .map((label, i) => {
      const w = widths[i]
      const box = `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${h / 2}" fill="${dark ? "rgba(255,255,255,0.15)" : "rgba(255,255,255,0.55)"}"/>`
      const text = `<text x="${x + w / 2}" y="${y + h / 2 + fontSize * 0.35}" text-anchor="middle" font-size="${fontSize}" font-weight="500" fill="${dark ? "#ffffff" : "#12323d"}">${label}</text>`
      x += w + PILL.gap
      return box + text
    })
    .join("\n    ")
}

const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="980" viewBox="0 0 1600 980">…</svg>`
fs.writeFileSync(process.argv[2] ?? "out.svg", svg)
```

Run it with `bun path/to/gen-name.ts path/to/name.svg`.

## What the data holds

- One record per band or card: the label, the note, the badge word, the colour, the coordinates.
- One record per entity list: the labels, the font size, the row split.
- Text that carries a claim, such as a count, kept beside the data it counts, so a mismatch is visible in
  the script.

## Render

`rsvg-convert` is the fastest and keeps text as text:

```bash
rsvg-convert -w 2400 -h 1470 -o name.png name.svg
```

`magick name.svg name.png` works when librsvg is missing, with worse text shaping. Avoid a headless browser
unless the picture needs web fonts or CSS.

## Review loop

1. Read the PNG back with the read tool. It arrives as an image you can inspect.
2. Compare against the plan: zone widths, text inside its shape, arrows clear of labels, legend present.
3. Change the generator, not the SVG, then re-render.
4. Two rounds is normal. Three is a sign the layout was under-planned, so go back to step 3 of the skill.

## Keep it reproducible

- Commit the generator and the SVG beside the PNG.
- Name them as a set: `name.svg`, `name.png`, `gen-name.ts`.
- When the picture states a fact, keep the source path in a comment in the generator.
