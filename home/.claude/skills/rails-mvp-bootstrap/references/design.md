# Design & UI

The rules are under "Views and style" in the app's `CLAUDE.md`. This file covers how to work with them.

## Rails Blocks is the component source

Components come from the `rails-blocks` CLI. If it isn't logged in, ask the user to run `rails-blocks login`.

1. Find the closest component before writing markup: `rails-blocks list`, `rails-blocks docs NAME`.
2. Install it with `rails-blocks install NAME --as partial`, and pin any npm import with `bin/importmap pin`.
3. Keep it as shipped. App behaviour goes in a separate Stimulus controller beside it.

Select, dropdown, modal, tabs, clipboard and tooltip are already installed. Forms use `form.combobox`, never a native `<select>`.

## The shell

navet ships the layout. Extend it, don't replace it:

- Fixed 16rem desktop sidebar, hidden below `lg`
- Sticky topbar
- Slide-over mobile drawer driven by the `mobile-menu` Stimulus controller
- Layouts: `application` for signed-in pages, `public` for sign-in and landing, `tool` for public pages in the tool shape

## Colour and dark mode

The layout reads a `theme` cookie and toggles `.dark` on `<html>` before paint. Views use the semantic tokens in `app/assets/tailwind/application.css` (`surface`, `ink`, `accent` and so on), which carry a light and a dark value, so they never write `dark:` variants or raw palette colours. Add a token when a role is missing.

Preflight strips list and heading styling, so rendered Markdown or other user-authored HTML needs a style block of its own. The typography plugin is not enabled.

Check every screen in light and dark mode and at phone width before calling it done.
