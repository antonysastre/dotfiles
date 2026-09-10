# Code checklist — Astro components, TypeScript, client scripts, React islands

## 1. Astro praxis (primary focus)

Static-first is the architecture, not a preference. The default unit is a `.astro` component that renders to plain HTML with zero client JS. Hunt for:

- **Unnecessary JavaScript** — client scripts or framework islands doing what HTML/CSS already does: accordions that should be `<details>`, smooth scrolling that should be `scroll-behavior`, carousels that should be scroll-snap, tabs that could be links to sections. Every kilobyte of JS needs an interaction that earns it.
- **Framework islands for static content** — a `.tsx` component that takes props and renders markup with no state, effects, or handlers is a `.astro` component wearing a costume. Flag it; the island tax (runtime + hydration) buys nothing.
- **Hardcoded copy in components** — visible strings, nav links, phone numbers, addresses, and social URLs belong in `src/data/site.ts`. Components read from it. This is what makes the next site cheap and lets copy change without touching markup.
- **Props contracts** — components take typed props (`interface Props`) with sensible defaults; they don't reach into globals or import page-specific data. A component importable by any page is reusable; one that knows which page it's on is not.
- **Repeated markup** — the same structure appearing twice or more belongs in a component; repeated component calls over data belong in a `.map()` over an array from `site.ts` or a content collection.
- **Raw `<img>` for local assets** — local images go through `astro:assets` `<Image>` (dimensions, formats, lazy loading come free). Flag missing `widths`/`sizes` on `<Image>` — without `sizes` the browser downloads the largest candidate.
- **Content collections** — repeating structured content (posts, projects, services beyond a handful) belongs in a content collection with a schema, not in ever-growing arrays or copy-pasted pages.
- **Config drift** — `site` in `astro.config.mjs` must be the real production URL; `trailingSlash` and canonical logic must agree; sitemap filter must exclude noindexed routes.
- **`set:html`** — anything user-influenced or externally sourced rendered via `set:html` is the finding that matters most; trace where the value comes from.

## 2. JS/TS quality

Pragmatic programming applies to a 30-line `<script>` tag the same as to an application. Smells:

- **Naming** — functions named for what they do in domain terms (`revealOnScroll`, `submitInquiry`), not `handleClick2`, `doStuff`, `data`, `temp`. Names consistent with the codebase's existing patterns.
- **Single responsibility** — a script that queries the DOM, manages state, formats strings, *and* talks to an API needs splitting. One `<script>` per concern beats one mega-script per page.
- **DRY** — the same DOM-wiring pattern duplicated across components belongs in a shared module under `src/scripts/` (or equivalent). But don't abstract on look-alike code — extract only when the duplication has the same reason to change.
- **Dead code** — unused exports, commented-out blocks, event listeners for elements that no longer exist, feature flags that never flip.
- **Progressive enhancement** — the page must work when JS fails or hasn't loaded yet: forms submit natively (JS enhances, not enables), content is never hidden behind a script that reveals it (a reveal-on-scroll that leaves content invisible without JS is a real failure), navigation never requires JS.
- **Listener and observer hygiene** — `IntersectionObserver`s disconnected when done, listeners added once (guard against double-init when scripts re-run under view transitions), no listeners on `window`/`document` doing per-frame work without throttle/debounce or passive flags.
- **Error paths** — a `fetch` to a form endpoint needs a visible failure state, not just `.then` for success. Silent failure on a contact form loses the lead *and* the visitor's trust.
- **TypeScript** — no `any` to silence errors, no `@ts-ignore` without a reason that couldn't be fixed instead; `astro check` must pass, but passing it is the floor.
- **Narrative comments** — flag every explanatory/inline "why" comment and doc block for removal; names and structure carry intent. Keep only directives (`// @ts-expect-error` with cause, `/* eslint-disable */`), shebangs, and license headers the repo requires.

## 3. React islands (when `.tsx`/`.jsx` files are in scope)

The stack may grow React islands. When it does, the island is a scoped exception to static-first, and its cost must be justified and contained:

- **Justified hydration** — the island exists because of genuine client state or interaction (configurator, calculator, live search/filter). If the component could be `.astro` + a small script, flag it with the estimated bundle cost.
- **Right directive** — `client:load` only for above-the-fold interactivity needed immediately. `client:visible` for below-the-fold, `client:idle` for non-urgent. `client:only` needs a stated reason it can't server-render. Flag `client:load` where a lazier directive would do.
- **Small islands** — hydrate the interactive leaf, not the section around it. A whole hero hydrated for one toggle button is a finding; static parts stay in `.astro` and pass through as children/slots.
- **State stays in the island** — cross-island or island-to-page state uses a store (nano stores pattern), not prop-drilling through `.astro` files or window globals.
- **No duplicate ecosystems** — an island doesn't pull in a CSS-in-JS library, its own icon set, or a second animation library; it uses the site's Tailwind tokens and existing assets.
- **Accessibility parity** — islands meet the same checklist as static markup (focus management, keyboard operability, announced state changes); interactivity is where a11y usually regresses.
- **Dependency weight** — every new dependency in an island is a finding candidate: name the cost. A date picker pulling in 200 kB for one field is the classic case.
