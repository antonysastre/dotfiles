---
name: nc-design-system
description: North Collective's design workflow for every app we build, whatever the app looks like. Use before writing or changing any view, template, component, style, form, list, mail template or UI text; when asked to design, redesign, review, critique or "define" a page (even when only a page name or URL is given); and whenever the user states a design preference. It does not prescribe a look. It recognises what kind of page or piece is being changed, weighs the change against the app's whole design system, makes it at the shared layer, carries it to everything of the same kind, and records it, so the app stays coherent.
---

# North Collective design workflow

This skill is a way of working, not a style. Each app has its own design, and that design is right for that app. The skill's job is to keep every app coherent with itself: one decision, made once, visible everywhere it applies.

It replaces `frontend-design`, `ux-copy`, `design-critique`, `accessibility-review`, `design-taste-frontend` and `taste-copywriting` when working on an existing app. Do not bring a new visual direction to an app that has one, and do not redesign what was not asked about.

## Two rules

**1. No change is local.** A design instruction about one page, component or word is a statement about the system. Before acting on it, find everything of the same kind, and decide the change for all of it.

**2. The app's design system document is the design.** `docs/DESIGN_SYSTEM.md` in the app's repo says what the app looks like and how it behaves. Code follows the document, and the document is changed in the same commit as the code. This skill adds no look of its own on top of it.

## The layers

Every app's interface is built in layers. A change belongs to exactly one, the highest one where it is true:

| Layer | What it is | Examples |
|---|---|---|
| 1. Foundations | Tokens | Colours and what each means, type scale, spacing, radius, shadow, breakpoints, motion |
| 2. Primitives | The smallest shared pieces | Button styles, input, label, link, badge, icon, divider |
| 3. Components | Assembled pieces with one job | Page header, row list, card, tabs, form field with error, empty state, confirmation, flash |
| 4. Patterns | How a type of page is put together | Index, record, form, settings, home, flow, sign-in, guest page (`page-types.md`) |
| 5. Pages | One screen | Uses the layers above and adds nothing of its own |
| Across all | Voice | Names for things, button wording, messages, dates and numbers |

A page that needs something the layers above do not offer is a request to change a layer, not permission to style the page.

## Procedure

Do the steps in order. No markup or styling before step 5.

### 1. Read the system

Read the app's `docs/DESIGN_SYSTEM.md`. If the app has none, stop and write it first: see "Describing an existing app" below.

### 2. Classify what is being changed

Name the layer. If it is a page, name its type from `page-types.md` and list its siblings (every other page of that type). If it is a component or primitive, list where it is used. If the user gave only a page ("define this one"), the brief is: say what type it is, compare it with the app's pattern for that type and with its siblings, and report what differs.

State this in one line before going on: "Record page. Siblings: project, todo, document, meeting, submission."

### 3. Weigh it against the whole

Answer these before deciding anything:

- Does the system already cover this? Then apply it; there is nothing to design.
- Does the request contradict a recorded decision? Say so and ask which stands; do not quietly keep both.
- What else uses this piece, and what else is of this kind? That is the scope of the change.
- Is the reason for the request particular to this page, or would it hold for its siblings too? If it holds for them, they change as well. If it is particular, write down why the page is an exception.
- Does it shift a layer above the one asked about? A page that wants a new button style is a change to the primitives.
- What does it cost elsewhere: other shells, mail templates, guest pages, small screens, dark mode, tests?

### 4. Research when the system is silent

If the system has no answer, find out how the job is normally solved before proposing one. `principles.md` lists the sources and how they rank. Read the source instead of relying on memory, and look at how one or two well-known products handle the same job. Then choose the solution that fits this app's existing design; the sources inform structure and behaviour, never the app's look.

### 5. State the rule

Write the change as a rule that can be read without knowing which page prompted it: "Record pages show facts as label and value rows beside the content", not "the document page gets a list on the right". Name the layer it belongs to. If it cannot be phrased as a rule, it is a one-off; question it.

Before any markup for a container (page, card, panel, row), write its anatomy and hierarchy in a line or two, following "Composition inside a container" in `principles.md`: what is strongest, what sits beside what, how the facts align, and what it looks like with its optional parts missing.

For anything larger than applying an existing rule, tell the user the rule and its scope (which pages and components it reaches) before building.

### 6. Change the shared piece

Make the change in the layer it belongs to: the token, the shared style or helper, the shared component. Something written by hand in two places is a missing shared piece; extract it. Extend what exists before adding.

### 7. Carry it through

Change everything in the scope from step 3 in the same pass, and the tests that assert the old markup. If that is too much for one change, do the part asked for and its nearest siblings, and list every piece left behind under "Open deviations" in the system document. A deviation that is not written down is a defect.

### 8. Record it

In `docs/DESIGN_SYSTEM.md`: add or correct the decision with its date, update the layer it touched, remove deviations that are now fixed. Correct a rule in place; never append a contradiction.

### 9. Check and report

- Look at the change in the browser on a small and a large screen, and in each theme the app has: the piece asked for and at least one sibling.
- Zoom in on every container that was built or changed and check its spacing against "Composition inside a container": equal inset to every edge, nothing crowding a border, groups separated by more space than their parts.
- Run the quality floor below.
- Report: what kind of thing was changed, the rule, what it was carried to, what was deferred, and what was not looked at.

## Quality floor

These are about use, not about look, and hold in every app:

- Every control has a name (a visible or visually hidden label). Focus is visible. Tab order follows reading order.
- Colour is never the only signal.
- Touch targets are large enough on phones (about 40px).
- Empty, long, many, and not-permitted are designed: an empty list, a very long title, hundreds of rows, a person who may look but not change.
- What a person may see or do comes from the app's authorization layer, never from the view.
- The page works on a phone and on a desktop.
- The same thing has the same name and the same wording everywhere.
- The user's own standing instructions (the project's and the global instructions and memory) are part of every app's system. Follow them without being asked again.

## Describing an existing app

When an app has no `docs/DESIGN_SYSTEM.md`, write one that describes the app as it is. This is documentation, not redesign: change no view while doing it.

Inventory first (delegate the sweep to a subagent if the app is large), then write, layer by layer:

1. **Decisions.** A dated table of what the user has decided for this app, from the project's instructions and memory.
2. **Foundations.** The tokens that exist and what each is for.
3. **Primitives and components.** Every shared style, helper, component and partial, with one line on when to use it.
4. **Patterns.** For each page type in `page-types.md`, the answers this app gives to that type's questions, taken from the pages that do it best.
5. **Voice.** Language, naming, button and message wording, date and number formats.
6. **Which page is which.** Every page of the app under its type.
7. **Open deviations.** Where pages of one type, or uses of one component, differ from each other. Do not fix them now; list them with the file. Where two ways of doing the same thing coexist and it is not obvious which is intended, ask the user which is the system.

Keep it a reference of tables and short rules. `docs/DESIGN_SYSTEM.md` in the Styrbox repo is an example of the shape.
