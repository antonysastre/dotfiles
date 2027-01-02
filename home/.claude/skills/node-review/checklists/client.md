# Client checklist — React, server components, templates, CSS

## 1. Components and state

- Repeated markup that belongs in a component, or a new component duplicating an existing primitive.
- Components doing fetching, business rules and layout at once; long files with several distinct sections.
- State that can be derived from props or other state; effects that only sync state.
- Effects with missing dependencies or cleanup; out-of-order responses overwriting newer ones.
- Data fetching that bypasses the repo's approach (TanStack Query, server components); mutations that don't invalidate or refresh.
- Failed requests ignored: every mutation handles error and pending, and can't be double-submitted.
- Unstable or index keys on reorderable lists.
- In Next: `"use client"` higher than needed; server-only modules or secrets imported into client code; server actions without their own auth and validation.

## 2. Performance

- Request waterfalls; refetching what is already cached.
- Heavy computation or new object/function identities causing visible re-render cost.
- Large dependencies or whole-library imports added for a small job; heavy images without size or lazy loading.

## 3. Semantics and accessibility

- `button` for actions, `a` for navigation; no clickable `div`.
- Every input has a bound label; icon-only controls have an accessible name.
- One `h1` per page, no skipped levels; landmarks; lists and tables used for lists and tables.
- Keyboard reachable and operable, visible focus, focus managed in dialogs and menus.
- Status and errors announced; color not the only signal; reduced motion respected.
- `dangerouslySetInnerHTML` or `innerHTML` with anything user- or model-influenced; `target="_blank"` without `rel="noopener"`.

## 4. Mobile and PWA

- Overflow at ~375px; wide content without a scroll wrapper.
- Touch targets under ~44px; hover-only affordances.
- Wrong `type`/`inputmode`/`autocomplete`; input text under 16px (iOS zoom).
- `100vh` instead of `dvh`/`svh`; fixed bars without safe-area insets.

## 5. Design system and copy

- Read the repo's design system doc first; follow its tokens, primitives, patterns and decisions, and treat its listed open deviations as known.
- Raw colors, sizes or ad-hoc classes where a token or primitive exists.
- A design-system change without the doc updated in the same commit, when the repo requires it.
- UI text in the repo's language and voice; no unrequested hint text, subtitles or tooltips; labels of one or two words.
