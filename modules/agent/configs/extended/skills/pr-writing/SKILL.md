---
name: pr-writing
description: Write clear, self-contained PR descriptions and forge comments without walls of text. Use before opening or updating a pull request.
---

# PR writing

A PR description is read cold by a busy maintainer who has no prior chat context.
In 20 seconds of scanning, the reader should know what behaved differently before, what happens now, what changed and why, what effect it has, and how it was checked.

## Structure

Aim for 8 to 15 lines for a normal PR.
Use this shape and drop any section that is empty:

1. **Before:** 1 to 2 sentences on how the system behaved before, or what was broken or missing.
2. **After:** 1 to 2 sentences on how it behaves now and the user-visible or architectural effect.
3. **Screenshots** (only for visible UI/UX changes): before and after images right below After.
4. **Why & scope** (optional, 2 to 5 short bullets): the key design choice, tradeoff, or scope boundary. Group by concept, never file by file.
5. **Risks / follow-ups** (only if non-empty): migrations, conflicts, known gaps, or deferred work.
6. **Checked:** exact commands run with results, plus anything you did not verify.
7. `Closes #<n>` on its own line if the PR resolves an issue.

Use the repo's real vocabulary and symbol names so the description stands on its own.
Expand unfamiliar shorthand on first use.

## What to cut

- **No walls of text or corporate templates.** Never write `## Summary`, `## Motivation`, `## Implementation Details`, `## Files Changed`, `## Blast Radius`, `## Testing Strategy`.
- **No file-by-file changelogs.** The diff already lists every edited file; explain the shape of the change, not each hunk.
- **No empty sections.** If there are no risks or deferred items, omit the section instead of writing "None".
- **No issue restating or debugging diaries.** Do not copy the issue body or narrate dead ends you tried along the way.

## Example

**Avoid:**
```markdown
## Summary
This PR refactors session refresh orchestration to ensure robust concurrency handling across the auth layer.

## Implementation Details
- Updated `src/auth/client.ts` to add `inFlightRefresh`
- Updated `src/hooks/useSession.ts` to remove manual retry wrapper
- Updated `src/api/fetch.ts` to delegate 401 handling

## Impact & Blast Radius
Affects all authenticated requests in the web app.

## Deferred Work
None.
```

**Write:**
```markdown
**Before:** When an access token expired with several requests in flight, each component triggered its own refresh call in `useSession`, invalidating the earlier refresh token and logging the user out.

**After:** `apiFetch` handles 401s centrally and `AuthClient.refresh()` shares one in-flight refresh promise across concurrent callers, so the session refreshes once and replays waiting requests.

**Why & scope:**
- Removed the retry loop from `useSession` so refresh logic lives in one place (`AuthClient`).
- Tradeoff: raw `fetch()` calls outside `apiFetch` do not auto-refresh (none exist today).

**Checked:** `pnpm test auth` (14 passed), `pnpm typecheck`.
Closes #412
```

## Screenshots on Kettle Forge

For any change that affects UI or UX, include before and after screenshots of the same view in light, dark, and phone width when relevant.
Take the before shots on the base branch, never from memory.
The forge groups screenshots automatically, so do not put them in a table:

- Write each image as its own paragraph, one after another, with no text between images of the same view.
- Name files `<view>-<before|after>-<light|dark>.png`, and `<view>-<before|after>-mobile.png` for phone width.
- Files whose names differ only by those tokens become one view (before/after split and light/dark toggle).
- A line of text between images starts a new group, so use one to label the next view.

## Review replies and forge comments

Start with the answer or revision (`Revision 2 fixes ...`, `Kept ... because ...`).
Reply point by point, cite the new commit or `path:line` when relevant, and skip pleasantries.
