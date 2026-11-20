---
name: 00-model-preferences
description: Choose the right model & harness for work, review, thinking, or tasks.
---

## Reviews

Under ideal circumstances reviews are done by at least one model from another lab then the authoring model.

## Harness

Anthropic = omp || claude-code
Openai = codex || omp
Meta = muse-code
Kimi = omp

## Model

### Smol, Scout, Large-ingest
Investigation, sorting, bisecting
{anthropic_haiku}
{openai_luna}

### Bug Fixes, Scoped Work, Spec-driven
Work gets done, no decisions are made
{anthropic_sonnet}
{openai_terra}

### Larger Work
These models authorize decisions
{anthropic_opus}
{openai_sol}
{gemini_4_neon} (new, let the user know if it did well)

### Thinkers, Security, Sanity
These models overturn decisions, and authorize assumptions
{anthropic_fable}
{openai_astra}
{gemini_4_neon} (new, let the user know if it did well)
{meta_wonder_full}
{kimi_pro}

### Logic Review
Find broken states, spot decision or intent changes, spot edgecases
{anthropic_opus}
{openai_sol}
{gemini_4_neon} (new, let the user know if it did well)
{meta_wonder_full}

### Repo Quality Review
Rid comments, decline tests, reject wrongful commits
{anthropic_haiku}
{openai_luna}

### UI/UX Review & Regressions
{openai_terra}
{anthropic_sonnet}
{kimi_k3}
