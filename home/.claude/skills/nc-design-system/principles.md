# Principles and sources

Where to look, and what the well-known systems say, when an app's design system has no answer. These inform structure, behaviour and wording. They never decide an app's look: that is the app's `docs/DESIGN_SYSTEM.md`. Read the source page itself when a case is not covered here; do not answer from memory.

## Who decides

1. **The user's stated decisions**: the app's `docs/DESIGN_SYSTEM.md`, and the user's standing instructions. They overrule every source.
2. **Shopify Polaris / Shopify app design guidelines.** The only widely used system that specifies the page types of a web administration app: index, details, settings, home, with header, columns, action placement, filtering, empty states and saving. Primary authority for structure.
3. **Apple Human Interface Guidelines.** Authority for restraint and wording: fewer words, fewer settings, fewer alerts. It describes native apps, so its components (tab bars, sheets, toolbars) are not copied; its judgement is.
4. **GOV.UK Design System and content guidance.** The strictest and best-tested rules for forms, errors and plain language. Its one-question-per-page structure applies to guest and sign-in pages; signed-in pages take its label, error and button rules only.
5. **The canon**, for reasoning when the three are silent: Krug, Nielsen, Refactoring UI, Tidwell, Wroblewski, Cooper, Laws of UX.

Not a reference: Material Design.

## Where to read

| Source | Address |
|---|---|
| Shopify app design guidelines | `shopify.dev/docs/apps/design` (layout, navigation, content, user-experience/forms, user-experience/alerts) |
| Shopify page templates | `shopify.dev/docs/api/app-home/latest/patterns/templates` (homepage, details, settings) |
| Polaris, the original guideline site | Retired; redirects to shopify.dev. The richest pages (resource index layout, resource details layout, app settings layout, card layout, actionable language, error messages) are read through `web.archive.org/web/2024/https://polaris.shopify.com/…` |
| Apple HIG | `developer.apple.com/design/human-interface-guidelines/<topic>`: writing, layout, typography, color, lists-and-tables, sidebars, segmented-controls, buttons, toolbars, settings, entering-data, text-fields, alerts, feedback, loading, searching |
| GOV.UK Design System | `design-system.service.gov.uk`: components/text-input, components/button, components/error-message, patterns/validation, patterns/question-pages, patterns/check-answers, patterns/confirmation-pages, styles/layout |
| GOV.UK writing | `guidance.publishing.service.gov.uk/writing-to-gov-uk-standards/writing-guidelines` |
| Nielsen's heuristics | `nngroup.com/articles/ten-usability-heuristics` |
| Empty states | `nngroup.com/articles/empty-state-interface-design` |
| Laws of UX | `lawsofux.com` |

The rules below marked (HIG), (Polaris) and (GOV.UK) were read from those pages in December 2026. Rules marked (book) are paraphrased from the books, not re-read.

## Settled conflicts

Where the sources disagree on behaviour and the user has a standing instruction. Anything about layout or appearance is settled per app, in its own document.

| Question | The sources say | We do |
|---|---|---|
| Placeholder text | HIG: use as a hint. GOV.UK: never | Never as label, hint or example. Only as the name of a search or quick-add field whose label is hidden |
| Hint text | HIG: for format. GOV.UK: only if most people need it. Polaris: only if helpful | None, unless the user asks |
| When to validate | HIG: while typing. Polaris: on leaving the field. GOV.UK: on submit | On submit; summary plus the message under the field |
| Success | HIG: only for significant tasks. Polaris: a toast of three words or fewer. GOV.UK: a confirmation page | A flash of three words or fewer; a full "what happens next" page only for guests |
| Where the main button is | HIG: trailing. GOV.UK: left. Polaris: header top right, or a save bar | Page action top right in the header; a form's submit left, under the fields |
| Row actions | Polaris: icon buttons or one menu in the last cell | None; one menu only when unavoidable (the user's standing instruction) |
| Headings over lists | HIG and Polaris: column headings, titled sections | None when the list speaks for itself: no column headings, no heading that only repeats what the items show ("Upcoming" over upcoming things), no grouping under date headings. Say it with order, an icon and colour on the item (overdue is red with an icon) |
| Tables | HIG and Polaris: tables for comparable data | No tables for records. An item carries its facts itself, as icon and value, a badge or colour, with the label kept for screen readers and as a tooltip |
| Dates | Polaris: month in letters | In lists and facts, the distance ("3 days ago", "in 6 days") with the exact date as tooltip; the exact date only where the date is the record (a meeting, a calendar) |
| Icons on buttons | HIG: icon or label. Polaris: icons sparingly | Consistent within a group: all actions in a page header have an icon, or none do |
| Facts on a record page | Polaris: a side column of cards | In the header under the title; no side column kept only for metadata |

## Composition inside a container

A page, card, panel or row is composed before it is styled. These hold whatever the app looks like, and are checked on every container that is built or changed.

| Term | Rule |
|---|---|
| Visual hierarchy | One element is strongest, and it is the thing the container is about (usually the title). Rank the rest: second what people act on, last what they only consult |
| Anatomy | Name the container's parts and their order before writing markup (context, title, content, facts, actions). The same kind of container has the same anatomy everywhere |
| Proximity | A control sits beside what it controls, a label beside its value. Nothing stands alone in a region: a checkbox with no text next to it is a defect |
| Alignment | Facts form one group on shared lines (rows with a label column, or one line). Loose items that wrap to a second row are not a layout |
| Weight | Quiet for what is consulted (gray, small), strong for what is read first. An action that is not the point of the container does not compete with the title for space or weight |
| Room | The title gets the width. Actions go where they do not shorten it |
| Density | Spacing separates groups, and is tighter within a group than between groups |
| Inset | Every container has one padding, and everything inside keeps it to every edge. Measure a control's distance to the top, bottom and side of its container: they are equal, and never smaller than the gap between siblings. A control that nearly fills its bar (a bordered button in a thin header) is a defect: make the control lighter (icon button, menu) or the container taller. Check this in a screenshot at full zoom before reporting |
| Empty parts | Design the container with its optional parts missing (no description, no date). What remains must still look composed |
| One job per view | A tab or page shows what its name says and nothing that belongs to a sibling. Never fill free space beside a list with the content of the neighbouring tab: it makes the tabs look the same and the person cannot tell where they are. Empty space is not a problem to solve |
| Controls | A native control (checkbox, radio, select, file input) is never left in the browser's default look. The app has one design for each, sized by a token so it can be small in a form and large beside a title, with hover, focus, checked and disabled states. In a row with several lines of text the control sits on the first line, not centred on the block |

## The rules

### Words

- Check that every word earns its place; fewer is better. (HIG, writing)
- Buttons are a verb, or verb and noun; plain beats clever; never "Click here". (HIG; Polaris, actionable language)
- No possessives and no "we": "Documents", not "Your documents"; "Could not save", not "We could not save". (HIG)
- Sentence case everywhere, no full stop in headings and labels. (Polaris, grammar)
- One word for one thing across the app; no synonyms. (Polaris, content; Nielsen 4)
- Use the user's words, not the system's: the name people say, not the name of the database table. (Nielsen 2; GOV.UK)
- Do not repeat the page title in the body. (Polaris)
- Dates name the month in letters; never numbers only. (Polaris)
- An error says what happened and what to do, next to the problem, without blame, "invalid", "sorry" or "oops". (HIG; GOV.UK, error message)
- No permission or a closed link gets a page that explains, not an error message. (GOV.UK)
- An empty screen says why it is empty and offers the next step; it holds nothing the person needs elsewhere. (HIG; Polaris; NN/g)
- Omit instructions and greetings; if a page needs instructions, redesign it. (book: Krug)

### Structure

- A page has one purpose and one primary action, the commonest task. (Polaris, navigation; HIG, buttons)
- A destructive action is never the primary one. (HIG, buttons)
- Whenever a page has a parent, show the way back; nobody should need the browser's back button. (Polaris; GOV.UK)
- The sidebar holds top-level areas only, as short nouns, at most two levels. (HIG, sidebars; Polaris)
- Tabs switch between views of the same kind of content and change only what is below them; they are never the main navigation. (Polaris, tabs; HIG)
- A segmented control is for a few closely related choices that affect one view; noun labels; no introduction. (HIG, segmented controls)
- An action sits next to what it controls. (Polaris, card layout)
- Create uses the same layout as edit, so it is learned once. (Polaris, resource details)
- Most important content first and leading; align so the eye can scan a column. (HIG, layout)
- Options for one screen live on that screen, not in settings; offer as few settings as possible, with good defaults. (HIG, settings)
- People expect the app to work like the others they use; follow the convention. (Laws of UX: Jakob)
- Fewer choices are faster choices. (Laws of UX: Hick)

### Lists

- Text belongs in rows; keep row text short and open the record for the rest. (HIG, lists and tables)
- Rows are separated by dividers, not boxed. (Shopify homepage template)
- No primary buttons in a list; one signal of severity per row. (Polaris, layout)
- Filters shown by default are two or three at most. (Polaris, index filters)

### Forms

- Ask only for what is needed, and know why each field exists. (GOV.UK, form structure)
- Labels are visible, above the field, short. (GOV.UK, text input; book: Wroblewski)
- Mark optional fields; no asterisks for required ones. (GOV.UK, question pages)
- Size a field to its expected answer. (GOV.UK; HIG)
- Offer a choice instead of typing; prefill defaults; accept input in any reasonable format. (HIG, entering data; GOV.UK; Laws of UX: Postel)
- More than five inputs get titled groups. (Polaris, forms)
- Fields that depend on a choice appear when the choice is made. (Polaris, forms)
- Secondary actions are visually lighter and included only when needed. (Wroblewski, lukew.com/ff/entry.asp?571)
- Avoid disabled buttons. (GOV.UK, button)

### Asking and telling

- Confirm only what is uncommon and cannot be undone; the confirmation names the thing and its button is the verb ("Delete"), with Cancel always present. (HIG, alerts; Polaris, details template)
- Do not interrupt for information alone; do not announce routine success loudly. (HIG, alerts, feedback; book: Cooper)
- Show something at once while loading, and never say "none" while still loading. (HIG, loading; NN/g)
- Always show where the person is and what just happened. (Nielsen 1)

### Looks

General reasoning only; an app's own foundations decide.

- Hierarchy comes from weight and colour before size; one family, no light weights. (HIG, typography; book: Refactoring UI)
- De-emphasise what matters less instead of shouting what matters more. (book: Refactoring UI)
- A label is a last resort: let the value, its format or its place say what it is. (book: Refactoring UI)
- Fewer borders: separate with space first. (book: Refactoring UI)
- One colour means one thing; colour is never the only signal. (HIG, color)
- Only one thing on a screen may stand out. (Laws of UX: Von Restorff)
- Group by nearness; things that belong together sit together. (Laws of UX: proximity)
- Targets are large and near: 40px on phones. (Laws of UX: Fitts; HIG says 44pt)
- Every extra element competes with the ones that matter. (Nielsen 8)
- The same spacing rhythm within a page; do not change density halfway. (Polaris, layout)
