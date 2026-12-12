# Visuals and interactive content

Every section leads with a visual, per SKILL.md "Visual first".
The components below are in `document.css`.
The page is served in a sandbox with an opaque origin.
Scripts run; cookies and credentialed requests do not exist.

**Pin every import exactly.** Revisions are permanent, so an unpinned import changes how
an old revision renders later. That is a bug, not a convenience.

## Flow

Steps in order: a request path, a lifecycle, a migration, a turn.
`ol.flow` draws an arrow between steps on one line, and turns vertical on a phone.
Keep it to about six steps, or it scrolls sideways.
A step's hue says what it is, per SKILL.md section 4.

```html
<ol class="flow play" style="--n: 3">
  <li style="--i: 0"><b><svg class="gl"><use href="#lu-send"/></svg>Owner message</b><span>chat/mod.rs:40</span></li>
  <li class="hue-stop" style="--i: 1"><b><svg class="gl"><use href="#lu-scissors"/></svg>History cut</b><span>6,000 tokens</span></li>
  <li style="--i: 2"><b><svg class="gl"><use href="#lu-bot"/></svg>Model</b></li>
</ol>
```

`ul.flow` is the same tiles with no arrows: an icon row of the areas, kinds or parts a page is about.

**Animation.** `.play` lights each step in turn, which shows the order without words.
Set `--n` to the step count and `--i` from 0 on each step.
It is the only motion on a document page, and it stops under `prefers-reduced-motion`.
The still page must say the same thing.

## Wireframe

A UI change, or where on a screen a change lands.
`.wire` is dashed regions on the raised token, never a drawing that imitates a real screenshot.
A full screen design is the `plan-env-design` skill's job.

```html
<div class="wire" style="--cols: 10rem 1fr">
  <div>Sidebar<i></i><i style="--w: 40%"></i></div>
  <div>Chat
    <i style="--w: 80%"></i>
    <div class="hue-plan">New: approval card, one line of facts</div>
  </div>
</div>
```

`--cols` on any region lays its children in columns.
An `i` is a line of text, `--w` its width.
Label regions with real names from the product.
The changed region takes its hue, and nothing else on the wireframe has one.

## Diagram

Structure that is not a line: components and what calls what, a state machine, a dependency graph.
Write an inline `svg` in `figure.fig`, at its display size, `viewBox` in pixels, no wider than 720.
Boxes are `rect` with `rx="8"`, arrows are `path` with a `marker-end`, labels are `text`.
Colour comes from `currentColor`: put a `.hue-*` class on a `g` to give its shapes that hue.
Never a fixed hex, so both schemes read.

```html
<figure class="fig">
  <svg width="420" height="90" viewBox="0 0 420 90" role="img" aria-label="Gateway calls auth, then the store">
    <defs><marker id="ar" viewBox="0 0 8 8" refX="8" refY="4" markerWidth="8" markerHeight="8" orient="auto"><path d="M0 0L8 4L0 8z" fill="currentColor"/></marker></defs>
    <g fill="none" stroke="currentColor"><rect x="1" y="25" width="110" height="40" rx="8"/><path d="M111 45H159" marker-end="url(#ar)"/></g>
    <g class="hue-plan" fill="none" stroke="currentColor"><rect x="160" y="25" width="110" height="40" rx="8"/></g>
    <text x="56" y="50" text-anchor="middle">gateway</text>
    <text x="215" y="50" text-anchor="middle" class="hue-plan">auth</text>
  </svg>
  <figcaption>auth.rs:12 checks the session before the store is read</figcaption>
</figure>
```

Keep a diagram to about ten boxes.
Past that, split it, or the reader reads it like text.

## Choice

Options side by side: `.split`, one `section` per option, each led by its own `.wire`, `ol.flow` or `figure.fig`.
The same visual kind for every option, so the difference is the only thing that changes.
Criteria go in the comparison table under it.

## Charts

Quantities.
A few values: `.counts`.
A share per row: `.pbar` in a table.
A trend or a distribution: TanStack Charts through esm.sh, exact pinned version, in a `figure.fig`.

```
<figure class="fig"><div id="chart"><p>Interactive chart. The data is in the table below.</p></div></figure>
<script type="module">
import { defineChart, lineY, barY, mountChart }
  from "https://esm.sh/@tanstack/charts@0.11.2";
import { scaleLinear } from "https://esm.sh/@tanstack/charts@0.11.2/scales/linear";
import { scaleBand } from "https://esm.sh/@tanstack/charts@0.11.2/scales/band";

const element = document.querySelector("#chart");
element.replaceChildren();
mountChart(element, { definition, height: 300, ariaLabel: "..." });
</script>
```

- The container keeps fallback text until the mount succeeds.
- Every chart also ships its data as a table, in a `details.more` under the chart.
- Pick series color per theme with `matchMedia("(prefers-color-scheme: dark)")` and keep
  it clearly readable on both surfaces. One hue per series, fixed assignment, never a
  rainbow. This is the color rule from SKILL.md section 4: a hue means one series.
- A chart spans the full content width like everything else. Set `width: 100%` and a fixed `height`, and let it grow with the window.

## Scripts

Small inline vanilla JavaScript is fine: sorting a table, filtering a list, toggling
between two views of the same data. No frameworks. Solid and React need a build step and
do not belong in a document.

The page must read fully with scripts disabled or esm.sh unreachable. Script-driven
content decorates markup that is already there.

## Icons

See `icons.md`. Both the file type sprite and the interface glyphs live there.
