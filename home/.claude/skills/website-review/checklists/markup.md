# Markup checklist — Astro templates, layouts, HTML

Target: WCAG 2.2 level AA. Every violation here is a merge blocker, not a suggestion. Automated tools catch roughly a third of real issues — review the markup as a keyboard user and a screen-reader user would experience it.

## 1. Semantics

- Semantic elements over div soup: `nav`, `main`, `header`, `footer`, `section`, `article`, `aside`, `figure` where the content warrants it. One `<main id="main">` per page — landmarks are how screen-reader users actually navigate.
- Multiple `<nav>` elements each need a distinguishing `aria-label`.
- Section headings are real headings, sequential with the section above: `h1` → `h2` → `h3`, one `h1` per page, never skipped to get a smaller size (that's a class), never faked with a styled `<p>`.
- `button` for actions, `a href` for navigation — never a clickable `<div>`, never a link whose handler mutates state.
- `ul`/`ol` for anything list-shaped — card grids are lists. `table` only for tabular data. Quotes are `<blockquote>` with `<cite>`; dates are `<time datetime>`.
- Valid nesting: no block elements inside `p`, no interactive elements inside interactive elements.
- ARIA only where native semantics run out — flag redundant roles (`role="button"` on a `button`) and ARIA used to patch what an element choice would fix.
- `lang` on `<html>` matches the content; inline foreign-language passages get their own `lang`.

## 2. Keyboard and focus

- Everything interactive is reachable and operable with Tab, Enter, and Space, in an order that follows the visual layout.
- Never `outline: none` without a stronger replacement; the focus indicator must clear 3:1 contrast against its background.
- Skip link is the first focusable element and becomes visible on focus.
- Disclosure widgets (mobile menu, accordion, FAQ) close on Escape and return focus to their trigger. Modals and drawers trap focus while open and restore it on close — and question whether the thing needs to be a modal at all.
- No positive `tabindex`. Ever.
- WCAG 2.2 additions: focused elements must not be hidden behind sticky headers (2.4.11); drag interactions need a click alternative (2.5.7).

## 3. Contrast, images, and motion

- Contrast is measured, not eyeballed: body text ≥ 4.5:1; large text (≥24px, or ≥19px bold) ≥ 3:1; UI components, borders, and focus indicators ≥ 3:1. Text over a photograph needs a scrim, checked against the *lightest* pixel behind the text.
- Color is never the only carrier of meaning — pair it with text, icon, or shape.
- Meaningful images have `alt` conveying what the image says in context; decorative images have `alt=""` — never a missing attribute. Text baked into an image needs the same text in the `alt`, and preferably shouldn't be an image.
- Icon-only controls need an accessible name; icons beside a text label take `aria-hidden="true"`.
- Every animation sits inside `@media (prefers-reduced-motion: no-preference)` — including `scroll-behavior: smooth` and reveal-on-scroll. Content must not depend on an animation to become visible.
- Auto-playing carousels, marquees, and loops over 5 seconds need a visible pause control. Parallax and scroll-jacking must fully disable under reduced motion. Nothing flashes more than three times per second.
- Link text makes sense out of context — "Läs mer"/"Read more" repeated down a page is a real failure; append context visibly or with a screen-reader-only span.

## 4. Mobile compatibility

Every review checks the template on a small touchscreen, not just desktop:

- **Responsive layout** — fixed pixel widths, wide tables, or multi-column grids without responsive variants that overflow or cramp a ~375px viewport; content must reflow at 320px with no horizontal scroll and stay usable at 200% zoom. Wide content (tables, code) gets an `overflow-x-auto` wrapper, not a broken page.
- **Touch targets** — ≥24×24 CSS px is the WCAG 2.2 floor (2.5.8); aim for 44×44. Flag targets packed too tightly to hit with a finger, and hover-only affordances (hover reveals, tooltips as sole information source) with no touch equivalent.
- **Viewport-relative sizing** — `100vh` ignores mobile browser chrome; prefer `dvh`/`svh` or min-height. Fixed/sticky elements must not cover content or the on-screen keyboard, and fixed bars need `env(safe-area-inset-*)` padding to survive notches.
- **Zoom** — never `maximum-scale=1` or `user-scalable=no` in the viewport meta. Input font size below 16px triggers iOS Safari auto-zoom — flag it.
- **Media** — images responsive (`max-width: 100%` or utility equivalent), `loading="lazy"` below the fold, heavy assets not served unconditionally to mobile.

## 5. Forms

- Every input has an associated `<label>`; `aria-label` is the fallback, not the default. Placeholder text is not a label and rarely passes contrast.
- Required fields are marked in the label text (not by color alone) and use the `required` attribute.
- Correct `type`, `inputmode`, and `autocomplete` per field so mobile keyboards match (`type="tel"`, `type="email"`, `inputmode="numeric"`) — this is WCAG 2.2's 3.3.7 and 1.3.5, and it's also conversion: every keyboard mismatch is friction.
- Errors describe what is wrong and how to fix it, in text, next to the field: `aria-describedby` linking the message, `aria-invalid="true"`, focus moved to the first error on submit.
- Error and success regions use `role="status"`/`aria-live="polite"` so they are announced.
- Submit buttons state their action ("Skicka förfrågan"), never "Submit" or "Klicka här".
- Forms work without JS (native submit; JS enhances) and never silently swallow a failed submission.
