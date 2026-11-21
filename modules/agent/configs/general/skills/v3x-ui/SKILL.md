---
name: v3x-ui
description: Shared interface and frontend rules for v3xlabs tools and web apps. Use only when referenced or in a v3xlabs/ project.
---

# v3x UI

Apply this skill only when it is referenced or the project lives under `v3xlabs/`.
Pair it with `web-design`, `solid-js` or `solid-js-v2`, `typescript`, `style`, and `theme-round` when the repository uses that palette.
For general interface craft, follow https://github.com/raphaelsalaja/userinterface-wiki.

## Copy and chrome

- Replace text with an icon when the icon carries the meaning on its own.
- Keep persistent chrome to an icon or a one-word label, and put explanations behind tooltips or an info glyph.
- Never add subtitles under headings, helper paragraphs under inputs, or multi-sentence empty states unless asked.
- Add no always-visible buttons, banners, or controls unless requested, and tuck secondary actions into menus, popovers, or dialogs.
- Write UI copy in terse sentence case without exclamation marks, such as `No data`, `Unavailable`, or `Try again`.
- Pair every icon-only button with matching `aria-label` and tooltip text, and mark decorative icons `aria-hidden="true"`.
- Use `aria-disabled="true"` instead of `disabled` when a disabled control needs a tooltip explaining why.

## Visuals and layout

- Define surface, text, border, and status colors as CSS variables in one stylesheet so components never repeat `dark:` color pairs.
- Keep dark backgrounds neutral black or charcoal rather than blue-tinted slate, and apply the stored theme before first paint.
- Reserve color for status and at most one app accent, keeping chrome neutral.
- Use system sans and system mono fonts without bundling webfonts.
- Keep self-hosted tools compact at `14px` body, `12px` metadata, and `18px` page titles, with `tabular-nums` on counts, durations, and timestamps.
- Allow wider headings or a reading serif on public sites when long-form content needs it, while keeping the same terse copy and quiet chrome.
- Match one control height across toolbars, inputs, and buttons: `32px` on desktop and `40px` to `44px` on coarse touch pointers.
- Collapse transitions and animations under `prefers-reduced-motion: reduce`.
- Keep every interaction reachable without hover so touch screens can pin tooltips and reveal controls.

## Interaction and states

- Prefer native `<dialog>` and the Popover API with CSS anchor positioning over extra overlay packages unless the repository already uses `@kobalte/core`.
- Delay loading skeletons and dimmed refetch states by roughly `150ms` so fast loads never flash.
- Swap the submit button label to present tense while pending, and render validation and server errors inline with `role="alert"`.
- Avoid toast stacks unless a failure happens away from the control that triggered it.
- Build forms with native `<form>`, Solid signals, and HTML constraints rather than form frameworks.
- Store UI preferences like theme or sidebar width in `localStorage` under an app-prefixed key.

## Pre-approved libraries

Install these packages in `v3xlabs/` frontends without asking first, and ask before installing any other package.

- `@tanstack/*` core packages and `@tanstack/solid-*` adapters
- `zod` and `ts-pattern`
- `solid-js`, `@solidjs/web`, `@solidjs/router`, `@solidjs/vite-plugin`, and `filesystem-routing`
- `tailwindcss` v4 and `@tailwindcss/vite`
- `solid-icons`
- `openapi-typescript` and `openapi-hooks`
- `clsx` and `tailwind-merge`
- `micromark`, `micromark-extension-gfm`, and `shiki` for markdown or code rendering
- `date-fns`, `vitest`, and `eslint-plugin-v3xlabs`
