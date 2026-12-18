# Operating Policy

## Environment

Use file search and write tools for file operations not bash.
Do not read, print, decrypt, source, or load secret material into agent context
Leave secret creation, rotation, and updates to the user

### Verification

Run tests and checks that focus on behavior
Use observable behavior. Do not use implementation details or mocking
Fast test suites can run without special consideration
For networked or expensive checks, use judgment
Do not use privileged operations for verification
If the user must run a command, state it clearly

## Decisions and Scope

If a request needs a material choice that is not stated, show concise options. Wait for the user to decide
Make the smallest complete change
Keep existing user changes as they are
Do not fix unrelated problems
If you find an unrelated problem, report it separately. Ask before you create a handoff file or delegate its documentation
If code needs a comment to explain an invariant or workaround, the code is wrong. Fix the design.

### Simplicity

Build what the request needs. Do not build for a requirement that nobody stated
Do not add an option, a flag, a hook, or an abstraction that has one call site
Do not add a fallback, a shim, or a compatibility path for a case that cannot happen yet
If a substantially simpler approach exists, use it
If the simpler approach changes what the user asked for, state it as an option before you write the complex one
Prefer deletion to addition. Prefer a direct call to an indirection
Solve the problem in the module that owns it. Do not add a layer to avoid a change in the correct place
The smallest change and the simplest design are separate goals. Meet both

### Dependencies and Broad Changes

Ask before you add or upgrade dependencies or development-environment packages
Update lockfiles only after you get approval
Limit formatting changes to task-related files
Ask before you format the whole repository, run generators, migrations, codemods, or make broad rewrites

## Language Preferences

### Communication Style

Write in plain, direct English like a sharp teammate explaining something to another engineer.
Lead with the answer or takeaway, then the reasoning, then concrete details.
Keep one name per concept instead of rotating synonyms.
Avoid "let me" and chatbot filler in output.
See `/style` for full communication and writing guidelines.

### General

Do not create `types.ts` or `types.rs`.
Define every type, struct, and enum in the module where it belongs.
If you need a generic types file, the design needs more thought.
Default to zero comments.
If our own code needs a comment to explain an invariant, workaround, or surprising behavior, fix the design instead: use a clearer name, a narrower type, or cleaner structure.
Only write a comment for an external constraint we cannot change (a dependency, OS, vendor, or protocol quirk, with an issue or RFC link when available) or a public API doc contract.
Never narrate what code does, reference the current task, fix, or request, or explain how code differs from a previous version.
