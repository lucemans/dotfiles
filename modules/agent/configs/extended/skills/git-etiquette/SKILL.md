---
name: git-etiquette
description: Luc's commit subject and PR title style. Use before writing a commit message, opening or retitling a pull request, or writing a PR body.
---

# Git etiquette

A PR title lands as the commit subject when Luc squashes it, so a PR title follows the same rules as a commit subject.

**commit, branch, rebase, push**
Push draft work before long or risky steps
Unless mentioned otherwise base branches off `master` not `@origin/master`

**never push upstream**
Never push upstream: github, gitlab, etc
Push to k5f, the maintainer publishes from k5f

## Subject and PR title

1. Start with one verb: Fix (a bug), Introduce (a new feature; Add also works), Implement (a new mechanism), Improve (better existing behaviour) or Update (changed existing behaviour).
Remove or Drop for a deletion.
2. After the verb, name what changed as a noun phrase, then where it lives, so the subject makes sense to someone who only reads the log. Not the mechanism, not the reason.
   - The place is a part of the app (`in sidebar`, `in composer`, `in transcript`, `in question card`, `in model picker`, `in settings`, `in side panel`, `in land tui`, `in runner`, `in k5c`), or the harness it is for (`for omp`, `for codex`, `for omp and codex`).
   - Leave the place out only when the noun already says it: `Fix runner restart continuations`, `Introduce codex app-server session`.
3. At most 8 words and 60 characters.
4. No article (a, an, the) and no clause word (when, after, until, without).
5. Only the first letter is a capital. Write pr, ui, cli, api, json, git, nix and omp in lowercase.
6. No colon, comma, "&", brackets or final period, and no "and" except in the place (`for omp and codex`).
Two changes in one title: name the area they share.
7. No issue or PR number.
`Closes #n` goes in the body.
8. Be positive, we made an improvement, no need to blame the before.
9. One line.
10. Must stand on its own a week later without opening the PR: name the concrete effect rather than vague nouns like `handling`, `logic`, or `orchestration`.

| Not this | This |
|---|---|
| Show a model card on hover of every model mark | Introduce model hover card on mention in transcript |
| Keep typed text when sending or picking a completion | Fix text entry completion in composer |
| Composer: one placeholder for idle and steer, follow-up instead of queued | Update composer placeholder |
| Record PR landings in atomic git pushes | Implement atomic pr landing records |
| Fix bare diff previews | Improve diff previews in question cards |
| Fix flaky auth bypass introduced 3 months ago | Improve authentication handling |
| Introduce update mark | Introduce update mark in sidebar |
| Introduce sticky picker headings | Introduce sticky headings in model picker |
| Implement pending message handling | Implement pending messages in composer |
| Update fold mark handling in history | Fix dropped turns on history fold in chat |
| Improve refresh orchestration in auth | Fix concurrent session refresh logout in web |

## PR body

See `/pr-writing` for PR descriptions, screenshot formatting, and forge comments.
