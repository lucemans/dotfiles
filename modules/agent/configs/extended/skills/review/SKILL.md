---
name: review
description: Checklists for performing different reviews
---

# Review Guide

Rate the whole head out of 10.
Check the caps first, then score five dimensions of 2 points each, in half points.
Pick the checklist for the kind of review that you were asked for; a full review uses all of them.
Fail-fast; too many tests -> reject; loose function -> reject; unecessary comment -> reject;

## The bar

5.5 = it works: no open fault. Not enough to land.
8 = it may land.

A head passes when all three hold:
- [ ] No cap applies
- [ ] The total is 8 or more
- [ ] No dimension is below 1.5

Approve only a head that passes; below that, request changes.
A point that stays open on a passing head is listed, and the author fixes it or the maintainer waives it.

## Caps

A cap limits the total, whatever the dimensions say.

- [ ] At most 4: a fault that loses, misplaces or exposes data, or a broken state that a person can reach
- [ ] At most 5: any other open fault, or a decision or intent that changed without being stated
- [ ] At most 6: a description, a before/after or a claimed check that does not match what the head does
- [ ] At most 7: a change outside its stated scope, a wrongful commit, or an edit to a README that nobody asked for
- [ ] At most 8: a breach of the comment rules below

## Logic Review

Find broken states, spot decision or intent changes, spot edgecases.

Logic, 2 points:
- [ ] Every state is handled
- [ ] Impossible states cannot be built
- [ ] Edge cases are named and decided: empty, repeated, late, out of order, refused, cut in the middle
- [ ] "Not told" is never read as "none"

Shape, 2 points:
- [ ] Behaviour lives on the struct or enum that owns the data, as methods and trait impls
- [ ] No loose top-level helper functions, no `utils`, no `types.rs`
- [ ] One place decides each rule
- [ ] A caller cannot use it wrongly

Forward path, 2 points:
- [ ] The next known step needs no rewrite of this one
- [ ] No option, flag or layer for a need that nobody stated
- [ ] The smallest design that still has that path, not the quickest patch

## Repo Quality Review

Rid comments; Veto README edits; Decline tests; Reject wrongful commits.

Cleanliness, 2 points:
- [ ] No dead code, no leftovers
- [ ] No workaround that needs explaining
- [ ] Names say what a thing is
- [ ] The diff holds only what the change needs
- [ ] Commits and title follow the house style

Comments, on every comment line that the diff adds or changes:
- [ ] A sentence is one line: no manual wrap inside a sentence, a new line after each full stop
- [ ] A comment only covers an external constraint we cannot reshape (dependency, OS, vendor, or protocol quirk) or a public API contract; an invariant or surprise in our own code belongs in better types, names, or structure instead
- [ ] No comment says what the code does, and none tells the history of a fix
- [ ] No comment is longer than 3 lines; a longer one means the code is wrong, so ask for clearer code or names
- [ ] A doc comment of a module or a function is one line, unless it is output or a `# Panics`, `# Errors` or `# Safety` section

Proof, 2 points:
- [ ] Few tests, each on behaviour that a person or a client can see
- [ ] Each test fails when the behaviour is broken: remove the fix and see it fail
- [ ] No tests of wiring, wording or internals
- [ ] The PR description is self-contained (clear before, after, why, and effect without prior context), short, and true

Evidence that cannot be produced here, such as a real account or a real device, is named under Proof.
It costs at most half a point, and the maintainer weighs it.

## UI/UX Review & Regressions

Spot the change; Verify the posted before/afters are accurate; Flag redundant text, verbose prose & misimplemented behaviour.
Would raphaelsalaja be proud? Refer to https://github.com/raphaelsalaja/userinterface-wiki skills or https://userinterface.wiki

These count under Proof:
- [ ] The change is easy to spot
- [ ] Before and after are accurate
- [ ] No redundant text, no verbose prose
- [ ] It behaves as designed at both widths and in all themes

## Scoring a dimension

| Score | Meaning |
| ---: | --- |
| 2 | Nothing to name |
| 1.5 | One small point |
| 1 | Real points, but sound |
| 0.5 | Weak |
| 0 | Wrong approach |

## What a review writes

```
Rating: 8.5/10
Logic 2 - Shape 1.5 - Forward path 2 - Cleanliness 1.5 - Proof 1.5
Cap: none
To raise the rating:
1. Shape, src/x.rs:120: `parse_frame` is a free function; it belongs on `Frame`.
2. Cleanliness, src/y.rs:44: the comment restates the line below it.
3. Proof, tests/z.rs:610: the test waits on a task count, not on the worker.
```

- Every lost half point has one line with file and line
- A half point without a line is not taken
- The rating is for the whole head as it stands, not only for the last commit
- Say what you did not check

## Independent Review Board / Council

An council of 3 members, from atleast 2 labs.
Each member reviews alone, either as a subagent, or seperate subchat, it does not read others output before posting.
Each scores the full rubric.

**Seat 0** Anthropic: Opus or Fable
**Seat 1** OpenAI: Sol or Astra
**Seat 2** Gemini, Muse, Kimi, or others see /00-model-preferences

**Seat 1**`'s findings should be taken with skepticism and always vibe-checked by **Seat 0** for 'do we really care enough, or is this improbable/out-of-scope?'

A council reviews instead of one reviewer when any of these holds:
- [ ] The change decides who receives data, or who may read it
- [ ] It touches authentication, cryptography or key material
- [ ] It changes or deletes stored data, or adds a migration
- [ ] It changes over 1000 lines, introduces tests, any and all comments, generated files and lock files, and it cannot be split
- [ ] The maintainer or the author asks for it

Over 1000 lines, first ask for a split.
Comments in code explaining what code does or stating 'hidden assumption' must be deleted, the code must be refactored to make more sense.

When it passes:
- The head passes only when every member passes it
- The council's rating is the lowest member's rating, never the mean
- A cap that one member sets applies to the head
- After fixes, the member that found a fault confirms its fix, and one other member looks at the whole head again
