# Design & UI

## RailsBlocks is the component source

The user supplies a **RailsBlocks component markdown library** (railsblocks.com). It is the source of truth for UI. If it wasn't attached, ask for it once, then say plainly that you're hand-rolling markup against these same rules.

Porting a component:

1. Find the closest RailsBlocks component before writing markup from scratch.
2. Port it to ERB + Tailwind v4 utility classes, using Rails form, tag and path helpers and the `heroicon` helper.
3. Strip anything assuming a JS bundler, npm package, or `<script>` tag.
4. Move interactivity into a Stimulus controller in `app/javascript/controllers/`.
5. Give it a light and a dark variant.

## The shell

navet ships the layout — extend it, don't replace it:

- Fixed 16rem desktop sidebar, hidden below `lg`
- Sticky topbar
- Slide-over mobile drawer driven by a `mobile-menu` Stimulus controller
- `application.html.erb` for authenticated pages, `public.html.erb` for sign-in and landing

## Dark mode

Cookie-driven and system-preference aware, with no flash of unstyled content. The layout `<head>` reads a `theme` cookie and toggles `.dark` on `<html>` before paint; Tailwind picks it up via:

```css
@variant dark (&:where(.dark, .dark *));
```

Every component needs its `dark:` variants. A screen that only looks right in light mode is unfinished.

## Tailwind v4

`app/assets/tailwind/application.css` starts with `@import "tailwindcss"` and declares design tokens in an `@theme` block. Per-section accent colors are a useful pattern when the app has distinct domains:

```css
@theme {
  --color-accent-overview: #0ea5e9;
  --color-accent-projects: #8b5cf6;
  --color-accent-documents: #14b8a6;
}
```

Preflight strips list and heading styling, so rendered Markdown or other user-authored HTML needs an explicit `.rich-text` block — the typography plugin is not enabled.

## Shared partials

Extract to `app/views/shared/_*.html.erb` the moment a pattern appears a third time. The usual set:

`_flash.html.erb` · `_flashes.html.erb` · `_form_errors.html.erb` · `_page_header.html.erb` · `_section_heading.html.erb` · `_sidebar.html.erb` · `_topbar.html.erb` · `_mobile_drawer.html.erb`

## Styling rules

- **No inline styles.** Utility classes only.
- Shared button, card and input classes go in an app helper (`PRIMARY_BUTTON`, `SECONDARY_BUTTON`, `CARD`, `form_input_class`) so styling changes land in one place.
- Icons through `heroicon`, never a pasted SVG.
- **Replace every `<select>` with an autocomplete input** — a Stimulus-driven text field filtering a list. Native selects are unusable on long option lists and inconsistent across platforms.
- Mobile first. Check every screen at a narrow viewport before calling it done.
