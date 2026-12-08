---
name: graphic
description: Generate and iterate on dark-mode technical social graphics (HTML/CSS rendered to 2x PNG) using the house design system. Use when the user runs /graphic or asks to turn a concept, diagram, tree, or comparison into a shareable graphic.
argument-hint: "[brief or path]"
---

# Graphic

Turn a discussed concept, code structure, diagram, or comparison into a crisp dark-mode graphic (HTML + 2x PNG) using the house design system. Never reinvent the stylesheet, palette, or layout from scratch.

## Output location

- Default output: `<main checkout>/.plans/graphics/<slug>.html` and `<slug>.png`.
- `<main checkout>` is `dirname "$(git rev-parse --path-format=absolute --git-common-dir)"` (or current working directory if not in a git repo).
- Never commit files under `.plans/`. If the user gives an explicit path, write there instead.

## Workflow

1. **Lock the content.** Use the angle, copy, and structure agreed in the conversation (or from the arguments after `/graphic`). If the brief is too thin to fill the graphic cleanly, tighten the copy yourself or ask one concrete question.
2. **Build from the template.** Read `assets/template.html` beside this skill and copy its `<style>` block intact. Change only the `<body data-width="..." data-height="...">` dimensions (if not 4:5) and the markup inside `<main class="card">`.
3. **Render to 2x PNG.** Run the bundled renderer:
   ```sh
   node <skill-dir>/scripts/render.mjs <path-to-html>
   ```
   It reads `data-width` and `data-height` from the HTML and writes `<slug>.png` beside it at 2x scale (`1600x2000` for 4:5).
4. **Inspect the PNG.** Open the rendered `.png` with your file-reading tool before replying. Check for:
   - Text clipping, overflow, or awkward single-word orphans.
   - Unbalanced vertical whitespace (too cramped or huge empty voids inside the hero panel).
   - Contrast and alignment of annotations, connectors, and summary cards.
   Fix any defect in the HTML and re-render until clean.
5. **Iterate in place.** On follow-up edits ("make the headline shorter", "swap to 2 cards", "try 16:9"), edit the existing `.html`, re-run `render.mjs`, and re-inspect the `.png`.

## Design rules

- **No chrome.** Never add a top pill/badge/date bar or a bottom tagline/CTA footer. The thin 5px top coral bar is the only frame element.
- **Canvas sizes:**
  - `4:5` (default, portrait social): `data-width="800" data-height="1000"` -> `1600x2000` PNG.
  - `1:1` (square): `data-width="880" data-height="880"` -> `1760x1760` PNG.
  - `16:9` (landscape / blog / slides): `data-width="1200" data-height="675"` -> `2400x1350` PNG.
- **Hierarchy (top to bottom):**
  1. **Headline:** 1–2 short lines (2–6 words total). Bold display sans, bright white, ends with a period only when it's a statement.
  2. **Subhead (optional):** Max 2 lines. Line 1 sets up the claim in white; line 2 delivers the punchline in coral (`<span class="accent">`).
  3. **Hero panel (`flex: 1`):** The main visual proof. Pick the pattern from `assets/template.html` that fits the idea:
     - **Annotated tree / code (`.tree`):** Monospace paths or lines on the left, column-aligned coral annotations on the right.
     - **Two-column compare (`.compare`):** Before vs after, or old way vs new way.
     - **Flow / architecture (`.flow`):** Clean inline `<svg>` boxes and arrows using the exact CSS token colors (`#121215`, `#1a1b20`, `#2a2c35`, `#f5f5f7`, `#eb5e34`, `#8e919e`).
     - **Compact table (`.kv-table`):** Scannable rows with monospace keys and concise values.
  4. **Summary row (optional):** 2-up or 3-up cards (`.summary-grid`). Put the payoff or hero takeaway in the final card with `.summary-card.is-accent`. Omit the summary row when the hero panel needs the full vertical height.
- **Copy discipline:** Short declarative lines. Use the Oxford comma. No marketing fluff, no emoji, no exclamation marks.

## Report

Reply with:
- Clickable links to both the `.png` and `.html` files.
- One line noting any layout or copy trade-off made (or "Ready for tweaks.").
