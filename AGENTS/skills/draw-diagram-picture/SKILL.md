---
name: draw-diagram-picture
description: Use when a person needs a finished picture of a system, pipeline, or org chart — a PNG to share in chat, a slide, or a document — and exact labels and controlled layout matter more than a quick diagram block.
disable-model-invocation: true
---

# Draw a diagram picture

Make a picture by hand: a small generator script emits SVG, a renderer makes the PNG, and the PNG is read back and corrected. No image model draws it.

## When to use

- The reader is a person who looks at the picture once, then decides or shares it.
- The layout carries meaning: zones, lanes, a pyramid, a funnel, a before-and-after.
- Labels must be exact, such as entity ids, product names, counts, or error codes.
- The picture will be revised, so the source must be data you edit, not pixels.

Use a mermaid block when the diagram lives in a repository document. Use `show-me` when the point is a quick sketch in the conversation. Use this skill when the artifact is the deliverable.

## Steps

1. State the message in one sentence and name the reader. One picture carries one governing idea.
2. List the zones, the boxes, and the arrows before any drawing. Name every label from the source.
3. Plan a fixed grid: canvas size, zone widths, band heights, type sizes. Read `references/layout-and-colour.md`.
4. Write a generator next to the output that emits the SVG from data, with every width computed from its label. Read `references/generator-recipe.md`.
5. Render the PNG at 1.5 times the design size.
6. Read the PNG back as an image and compare it with the plan. Fix, re-render, repeat.
7. Check the result against `references/review-checklist.md` before handing it over.

## Constraints

- Text is SVG text. Never put a label through an image model, because it cannot hold the exact names.
- One colour carries one meaning, held across every picture: green is plain code, blue is one model call, purple is a person.
- State the count, the name, or the id that the source holds, and no other. A caption with no source is removed.
- Keep the generator beside the picture, for example `<dir>/gen-<name>.ts`, so a revision edits data and not coordinates.
- Draw the legend once per picture. A reader who learned the first picture must read the next without a key.
