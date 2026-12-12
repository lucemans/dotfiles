---
name: plan-env
description: Build an HTML page and host it on `plan.env.md` for a human to open. Use for a plan, spec, review, status update, findings, explainer, architecture overview, comparison, or research write-up. Also use to read a plan.env.md link the user pastes.
---

# Plan Env

You write one HTML file, push it, and give the user the URL. A human reads it in a
browser. It is not product code.

**Visual first. A page must not be text dense.**
The reader skims and does not read.
Each section leads with a visual that carries its point, and the prose under it is the caption.
From the visual alone, the reader knows which part of the codebase a section is about, what changes, or what to decide.
Prose outside headings, labels, visuals, tables and `details.more` stays under 50 words before the first visual, 100 per section and 500 per page.
Past a limit, move the detail: a `code.cite` for a `path:line`, `details.more` for method and evidence.

| The section is about | Lead with |
| --- | --- |
| where in the codebase, over 3 files | a `.tree`, per `tree.md` |
| a UI change | a `.wire` |
| a sequence: a request, a lifecycle | an `ol.flow`, `.play` to animate the order |
| structure: components, calls, states | an `svg` in `figure.fig` |
| a choice | a `.split`, one visual of the same kind per option |
| quantities | `.counts`, a `.pbar` column, or a chart |
| areas, kinds or parts | a `ul.flow` icon row |

Markup: `reference/interactive.md`.

**Push.** `plan_env_plan_push` with `files`: `index.html` plus its assets at relative
paths, under 512 KB. The slug is project-prefixed, `[a-z0-9-]{1,64}`:
`myproject-auth-refactor`, not `auth-refactor`. Slugs are one global namespace, and
reusing one adds a revision at the same URL. Build under `.tmp/docs/<slug>/`, and give
the user the returned URL.

**A revision declares the whole question set.** A push that omits a question clears it,
and its answer. Re-declaring the key brings the answer back. Carry every question forward
unless you mean to drop it. This has cost real answers: one document ran to 14 of 14
answered and now sits at 5 of 8. In a follow-up, an answered question goes forward with
its `anchor` inside `details.earlier`. It keeps its answer and leaves the first screen,
and the ledger at the top shows the answer.

**Do not open the page yourself.** No local server, no headless browser, no screenshot. A
push that returns a URL succeeded, and that is the whole check.

Call `plan_env_plan_projects` first and pass `project`, so the document joins an existing
project instead of a near duplicate. Pass `tags`, a `title`, and `questions` for each
decision the reader owes you.

**`anchor`** is an element `id`, and the answer card becomes its next sibling. Anchor a
question where its case has been made, usually the closing paragraph of the section that
sets the decision up. Never a block of questions at the end, and never a question the
reader cannot answer yet.

**A marker** tints the words a question is about. Give every open question one. Wrap the
words in `<span data-planenv-q="KEY">` with that question's `key`. The viewer tints,
numbers and links the span, and a click jumps to the answer card. Mark the phrase that
names the decision, never a sentence or a heading, once per question. A span whose key
this revision does not ask stays prose.

```html
<p>I put them in the <span data-planenv-q="S2">supported language map</span> between
<code>nix</code> and <code>bash</code>.</p>
<p id="S2-case">Ordering is by priority, read top to bottom.</p>
```

No class, no superscript, no styling: the viewer draws every mark it owns.

**Read.** `plan_env_plan_read` takes a URL or slug and returns `html`, `text`, `outline`
or `a11y`. `.../rev/2` pins a revision, and `plan_env_plan_info` returns the index.

**When not to.** A short answer belongs in the terminal. Build a page when the content is
long, structured, visual, or read more than once.

## Revisions

A push to an existing slug is a revision. Before you write it, name its kind, the same
way you name the shape. Read `plan_env_plan_answers` and the last revision first.

| Kind | When | The top of the page | The earlier revision |
| --- | --- | --- | --- |
| **fix** | A correction. The reader has nothing new to do | Unchanged | Edited in place |
| **follow-up** | Answers came in or the work moved, and one to three decisions are new | Status, open decisions, ledger | Folded |
| **settled** | The reader picked one of several options | The pick, written as the page | Folded: the comparison and every option not picked |
| **rewrite** | The plan changed, or the top needs more than its budget | A new document of its shape | Dropped. The revision list keeps it |

**The top** of a follow-up is everything above the fold, with no heading of its own.
In this order it holds the `h1`, a `p.rev` line under it such as "Revision 4, follow-up", one status sentence, each open decision as a `section.open` with its case, then the ledger.
It may sit on the canvas or in a `.block`.
It keeps the limits of Visual first, and at most three open decisions.

**The ledger** is a `ul.ledger`, one `li` per decision: a `.ref` ID and the decision in a
few words, the answer, and the status as a `.dot` and a word, such as applied or not
applied. No header row, no question key, no full prompt. It replaces the answered cards
on the first screen.

**The fold** is one `details.earlier` after the top, closed. Its summary names the
revision it holds, `<summary><span class="sum"><b>Revision 1</b><span>one line on what is
inside</span></span></summary>`. It holds that revision shortened to what still matters,
and corrected where the work changed a fact. The revision list keeps the full text. The
rail lists the top's sections first with no group
label, then a `.history` group labelled with the same revision name. This script lets a
rail link open the fold. Keep `type="module"`: the viewer's answer card script shares the
page's top-level scope, so a classic script that declares `reveal` stops the answer cards.

```html
<script type="module">
const reveal = () => {
  const target = location.hash && document.getElementById(decodeURIComponent(location.hash.slice(1)));
  const fold = target && target.closest("details");
  if (fold && !fold.open) { fold.open = true; target.scrollIntoView(); }
};
addEventListener("hashchange", reveal);
reveal();
</script>
```

## 1. Pick the shape first

The shape decides the spine.

| The ask sounds like | Shape | Reader's job | Spine | Skip |
| --- | --- | --- | --- | --- |
| "plan this", "how should we build X" | **plan** | accept or reject each | proposals in execution order | fake findings |
| "review this", "what is wrong with X" | **review** | fix or dismiss each | findings, worst first | unasked proposals |
| "what next", "catch me up" | **status** | pick the next move | state, then next actions | IDs, index, counts |
| "explain X", "how does X work" | **explainer** | build a model | the system's structure | task-list language |
| "A or B", "which approach" | **comparison** | choose one | one wide table, then the pick | a section per option |

1. **Write the reader's job in one sentence to yourself before any markup.** Every layout choice answers to it.
2. **If the job is to choose, the choice is countable on the first screen.**
3. **One spine per page.** Mixed asks get one dominant shape. A session changelog is a status document, not a section of a review. "Review this and tell me what to do next" is a review that closes with next actions, and a second spine that is real work becomes its own document. A page that ran six spines ran to 10,021 words.

## 2. Scale the machinery to the content

Below a threshold these are noise, and a model that adds them anyway invents items to
justify them.

| Content size | Turn on |
| --- | --- |
| under ~6 items, under 2 screens | headings and visuals. No IDs, index or rail |
| **over 2 screens** | **`nav.toc` in the rail. Mandatory, not a judgment call** |
| 6 or more items | a short ID per item, its anchor `id` and cross-reference |
| 12 or more items | an index table at the top: ID, kind, one line |
| **over ~20 items** | **split the document, or triage it down** |
| any file tree | file type icons, one per row, from `icons.svg` per `icons.md` |
| the reader owes a decision | `questions`, anchored to an `id` |

Past roughly 20 items a page either splits into two documents or triages: the items the reader must act on stay items, and the rest becomes counted rows in one table.

4. **IDs are free-form.** One letter per kind plus a number: `P1` proposal, `D2` decision, `F1` finding. Name each kind where it appears, and keep it stable across revisions.
5. **Classify an item by what the reader must do with it**, not by which file it touches. An error to fix, a contradiction to resolve and an observation needing no action are three jobs. An explainer has no kinds.
6. **Order for reading.** Execution order when the work is sequenced, worst first when the reader triages, the system's own structure for an explainer. Link dependent items.

## 3. Stylesheet and components

Upload `reference/document.css` verbatim beside `index.html` and link it. It carries the
tokens, the layout and every component below. Do not retype it or invent parallel class
names. Page rules go in a `style` block after the link, and the skeleton is
`body > div.page > (nav.toc + main)`, without `nav.toc` under two screens.

**Surfaces.** The page is a slate canvas.
Content sits on the canvas, or in a `.block`, a white surface that groups related sections.
Never a block per section, and never one block for everything.
Inside a block nothing is a surface: sections split by space and a hairline, and tables, code, trees, counts and visuals sit on the raised token.
An open decision is the only tinted thing on the page.

**Type.** Three sizes, from tokens: `--fs-title`, 18px, for the `h1`. `--fs-body`, 14px,
for body, headings, tables, the rail and code. `--fs-small`, 12px, for labels, meta and
captions. Never set another size, and nothing is smaller than 12px.

**Themes.** Five palettes, one per document:

- `round`, the default: a slate canvas, white blocks and theme-round's status hues. It needs no attribute.
- `black`, true black and white, the look before round.
- `neutral` for a long read.
- `native` for a status or a walkthrough.

`round` lives in `document.css`. The other four live in `reference/themes.css`, which
redeclares only the tokens. Opt in with `data-theme` on `html`,
`<html lang="en" data-theme="round">`, and upload `themes.css` linked third.

**The viewer's chrome** floats over the top of the page and publishes `--planenv-chrome-h`, `--planenv-tools-w` and `--planenv-brand-w`.
`document.css` already offsets the page by `--planenv-chrome-h`, and hands its palette to the chrome and the answer card through `--planenv-chrome-*` and `--planenv-q-*`.
A page with its own top bar reserves the space with `<span data-planenv-slot="tools"></span>`, or `"brand"` for the left end.
Never style the chrome or the card directly.

| Class | Use |
| --- | --- |
| `.page` | The grid. One full-width column; above 70rem with a `nav.toc`, the rail at the left edge plus content |
| `.block` | A white surface on the canvas that groups related sections |
| `section.open`, `.open-head` | An open decision. Tinted; `.open-head` holds its `.chip`, `h2` and a `.tag` reading open |
| `nav.toc` | Contents rail. One unlabelled `div` for the current content, a `.history` `div` with a `strong` name for a folded revision. Each `a` holds an `em` ID or a `.dot`, a `.rl` label, and a trailing `.r-tag` or `.r-n` |
| `.meter` | Rail status. One `.track` of hue `span`s sized by `flex`, then one `p` line |
| `.rev` | The revision line under the `h1` |
| `.chip`, `.ref` | An ID in its hue, and the same ID as an inline link to its item |
| `.badge`, `.dot` | An inline status tag, and a status dot beside a word |
| `ul.ledger` | Decisions taken, one row each. See Revisions |
| `.counts` | Counts strip. `b` the number, `span` the label |
| `.tablewrap` > `table` | Any table. The wrapper owns the scroll |
| `td.id`, `td.sz`, `td.num`, `tr:target` | Index columns, a small number, and the jumped-to row |
| `.pbar` > `i` | A proportion bar in a table cell, `i` sized by `width` |
| `.list` > `article` | Many items, hairline separated, with `id` and `:target` |
| `.panel` | One unit the reader accepts or rejects, on the canvas |
| `.split` | Options side by side, one column each |
| `svg.gl` | An interface glyph beside its label. See `icons.md` |
| `code.cite` | A `path:line` beside its claim, the full path in `title` |
| `details.more` | The detail fold under a visual: method, evidence, full lists |
| `.tree`, `.tree.gutter` | Which files a change touches. See `tree.md` |
| `.legend` | Names a hue binding |
| `ul.sources` | A citations list. No bullet, a label per entry |
| `figure.shot` | A screenshot. Full width image, `figcaption` in `.meta` |
| `details.earlier` | The fold. See Revisions |
| `.lede`, `.meta`, `.where`, `.soft`, `.ok`, `.bad` | Standfirst, metadata, a `path:line`, muted prose, pass, fail |

7. **Use the components, or the page comes out flat.** Reach for the class before writing a `div`.

## 4. Color

8. **Every hue you assign means one thing, and keeps it page-wide.** `document.css` names six: `--accent` change, proposal and modified; `--pos` added or passing; `--neg` removed or failing; `--warn` open, and nothing else; `--note` context; `--move` renamed. A modified file is never amber or red. Each `.hue-*` class also sets `--h-500` for dots and bars. Six hues for six kinds of item is fine, six because the page felt flat is not. Syntax highlighting is outside this.
9. **Name the binding where the reader first meets it.** A `.legend`, a chip, or a sentence. An unexplained color is decoration.
10. **Signal a thing once.** An item with a colored chip needs no colored edge and tinted fill as well.
11. **Both themes AA or better.** Check dark before delivering.

## 5. Document design

12. **No em-dash and no middle dot anywhere.** Not in headings, body, tables, code or the title, and not `&mdash;` or `&middot;`. Comma, colon, full stop, or rewrite the sentence. Quoted file content keeps its own characters.
13. **Short sentences, one idea each.** Simplified Technical English, no metaphor. No "The change:" or "Cost:" opener, no sentence that announces the next table, no header row over rows that already say what they are. No fact told twice. Keep the number, drop the narration around it and the quoted code that only decorates.
14. **Not a landing page.** No hero or emoji, and never a metric, score or badge the work did not produce.
15. **Every path, symbol, flag and command in `code`**, and metadata in its component: `.meta` a standfirst, `.where` a `path:line`, `th` a column head.
16. **A surface never contains a surface.** See Surfaces in section 3. A `.panel` never sits inside a block or another panel. Many small items go in `.list`.
17. **Table for repeated fields, a visual for structure, prose as the caption.** A one-column table is a list, every table sits in `.tablewrap`, and one large numeral only in `.counts`.
18. **Specific element before `div`.** `<del>` and `<ins>` diff lines, `<samp>` output, `<kbd>` keys, `<code>` paths, `<dl>` label and value pairs, `<article>` an item the reader acts on.
19. **Style `:target`, keep heading levels in order, and keep the current content visible.** Two folds only: `details.earlier` for a revision, per Revisions, and `details.more` for detail under a visual. The point of a section never sits in a fold.
20. **A wireframe is a `.wire`, a diagram an `ol.flow` or an `svg` in `figure.fig`, and a real image a `figure.shot`.** Never a `div` drawing that imitates a real screenshot.

## 6. Content fidelity

21. **Quote the source exactly.** Never paraphrase a line and present it as a quotation.
22. **Cite `path:line` in a `code.cite`, once per claim, and name the real symbol.** Not "the auth middleware" but `requireSession()`. Not "It says the file is inlined" but "`code.js:1-5` tells the reader to inline the file".
23. **Give the complete content.** No "and so on", no "for brevity", no `// ...`. Complete is not first screen: detail goes in a table, a `code.cite` title or `details.more`. Untouched siblings in a `.tree` get a counted `.row.rest` line, a fact rather than an ellipsis. A revision fold is not truncation either.
24. **State what is not done, not verified or not applied**, in the page, not only in chat. On a page carrying faults and fixes, every fault says whether it is still true.
25. **Show a proposed file change as a diff.** `figure.snippet.is-diff` per `snippets.md`, headed with the path, the line range, and whether it adds, replaces or deletes. Quote removed lines exactly from the file, or say you have not read it.
26. **A cross reference says what is at the other end.** Not "which S3 ends" but "for `is-diff`, see the change I propose in S3". Write the ID itself as a link in its hue, `<a class="ref hue-plan" href="#P3">P3</a>`.
27. **Say what you checked, in your own voice.** One line, "I loaded both grammars in a probe page", not "Both grammars load"; the method goes in `details.more`.

## 7. Per-shape notes

**plan.** Proposals in execution order: the visual shows what changes, then one line each for why and cost.
Mark what you are not proposing.
Open with the decision the reader owes you.

**review.** Findings worst first, severity bound to a hue per rule 8, placed on a `.tree` or an `ol.flow` by chip.
Each finding: a `code.cite`, what breaks, the concrete failure.
Separate "must fix" from "worth considering".
Mark each one fixed or still live, and say what you did not review.

**status.** An `ol.flow` from what landed to what blocks, not a narrative.
End with next actions, each one startable today.
No IDs, index or counts.

**explainer.** The system's own structure.
Lead with its shape as a diagram, then the parts.
Name every identifier as `code`, and skip task language.

**comparison.** A `.split` with one visual per option, then one wide table, options as columns, criteria as rows ordered by weight.
Fill every cell, then name the criterion that decided.
After the reader picks, the next revision is settled: the pick is the page, and the table moves into the fold.

A full screen mockup is the `plan-env-design` skill's job.

## 8. Reference files

Do not reinvent their contents per document.

- **Always:** `document.css`, verbatim and linked. Tokens, layout, every component in section 3.
- **A non-default theme:** `themes.css`, linked third.
- **Code, diffs, terminals:** `snippets.md`, with `code.css` and `code.js` uploaded and `code.css` linked second.
- **File trees:** `tree.md`. Its CSS is in `document.css`.
- **Icons:** `icons.md`, with `icons.svg` for the file type symbols.
- **Flows, wireframes, diagrams, charts, animation, scripts:** `interactive.md`.

Upload every stylesheet, script and image as a sibling, so the revision pins it.
Icon `symbol` elements are the exception and go in a hidden `svg` in the body, per `icons.md`.
Page CSS and a small script stay inline too.

No web font, and no script or stylesheet from another host. External requests are pinned
`https://esm.sh/` imports only, because revisions are permanent.

## Before you deliver

- [ ] Shape named, and one spine
- [ ] Every section leads with a visual. Prose outside headings, labels, visuals, tables and folds: under 50 words before the first visual, 100 per section, 500 per page
- [ ] `document.css` uploaded verbatim, linked, and its classes used
- [ ] No page CSS adds a third radius, a fourth type size, text under 12px, a centred column, a gradient or glass, an outline around a surface, or motion other than `ol.flow.play`
- [ ] Past two screens: `nav.toc` in `.page`, in document order
- [ ] Items carry a `.chip` in their hue, an `id`, and a visible `:target` state. Every mention of an ID elsewhere is a `.ref`
- [ ] No em-dash or middle dot anywhere in the file, outside quoted file content
- [ ] No paragraph leans on `It` or `This` for its subject
- [ ] `color-scheme: light dark`, both schemes readable, and `data-theme` absent for round or one of `black`, `neutral`, `ink`, `native` with `themes.css` linked third
- [ ] Every hue means one thing, it is named, and nothing is signalled twice
- [ ] No surface inside a `.block` or `.panel`, no block per section, and no single block around everything
- [ ] Machinery matches the size, and over ~20 items the page split or triaged
- [ ] Every file claim cites `path:line` in a `code.cite`; changes are diffs with exact removed lines
- [ ] Any tree: folders above files, a `.row` class per status, a `.legend`, a counted `.row.rest`, the gutter
- [ ] Every `use href` resolves to a `symbol` here; every snippet names its language in `data-lang`
- [ ] Nothing truncated or placeholdered, no emoji, no marketing voice, no invented metric
- [ ] Assets uploaded as siblings; external requests are pinned esm.sh imports only
- [ ] `questions` cover every decision, the last set is carried forward or dropped on purpose, and in a follow-up the answered ones are anchored in the fold
- [ ] Revision kind named. In a follow-up, the top has no heading of its own, a `.rev` line under the `h1`, and fits its budget. The fold and its rail group carry the revision's name
- [ ] Every open question has one marker: a `span` carrying only `data-planenv-q`, around a phrase
- [ ] No browser, server or screenshot was used on this page
- [ ] The user has the plan.env.md URL
