---
name: foo
description: Flow of Operation, use for every task, describes the process and how we work, must use.
---

## Flow of Operation

Every task goes through the following process;
For some not all steps apply, hotfixes bypass

**brainstorm the idea** what we building? what best way to build?
Clearly communicate how user request can be fulfilled most logical way possible

**plan it out** how work? how feel? what change?
Architectural or UI / UX changes need a plan, where does the data go, what does it look like?
what are we trying to achieve and how do we work towards that?

**adjust assertions** how this change product? track the change.
We track assertions as english prose, simple & plain.
"Users can update their profile picture via settings" to "User can update their profile picture via settings or on their profile page" ex

**acquire approval** maintainer reviews your plan/proposal, is it worth building?
Only when greenlit do we build, scope now clearly defined, user approved, and definition of done set.

**build** time to shine.
Make it happen. Make it good.
Write it maintainable.

**verify** check your work.
"Write 1 test, clean up or remove 3" (not literal advice).
Be mindful of the test suite, improve existing tests over introducing new ones.

**self-review** be ahead of the peer-reviewer.
Review your own work, use /review catch reasons for instant-rejection (comments, rule breaks, etc) early & work them out at this stage.

**record** write a clear, self-contained PR description using `/pr-writing` (before, after, why, effect, checks, and before/after screenshots for UI changes).
Only note risks, blast-radius, or deferred work when there actually are any.

**checkpoint**

**rebase** observe other open prs, where does this slot in?
Rebase a-top of related or overlapping work, merge trains, or trunks.
Staying up-to-date strategically is crucial and reduces unecessary "rebase again please".

**review** a peer agent reviews your work.
Handle feedback, make appropriate changes, stay in scope.

**return to checkpoint** if the last revision has not been re-reviewed, or the branch has gone stale.

**maintainer review** maintainer reviews completed work
If all looks good, diff is as expected, and conditions are met work is merged.
