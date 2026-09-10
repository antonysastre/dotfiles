# Experience checklist — design system, UX & conversion, SEO, performance

## 1. Design-token discipline

Design decisions live in the `@theme` block in `src/styles/global.css` and nowhere else. Read that block first; everything below is judged against it.

- **No raw values in components** — a hex color, ad-hoc font stack, or one-off radius inside a component is a finding; if the value is needed, it becomes a token. Tailwind utilities must derive from the site's tokens (`bg-accent`, `font-display`), not from arbitrary values (`bg-[#e84729]`).
- **Accent stays an accent** — the accent color on large areas, or a second accent without a stated reason, dilutes the one visual signal that should mean "act here".
- **Type discipline** — at most two type families; the display face for headings, the text face for body, applied consistently. Flag headings set in the body face (or vice versa) and font sizes outside the site's scale.
- **Spacing rhythm** — sections follow the site's established padding rhythm; one section with arbitrary spacing breaks the vertical beat. Radius, border treatment, and shadow style consistent with the site's chosen personality — a soft-rounded card on a sharp editorial site is a finding.
- **Consistency across states** — hover, focus, and active states styled from the same tokens; dark surfaces reuse the defined surface/card tokens, not new near-blacks.
- **Anti-patterns** — more than six-ish neutrals, gradients/glass/glow applied by default rather than decision, centred body copy in long-form sections.

## 2. Hierarchy, CTA, and trust

Judge against the site's stated purpose and primary conversion goal from Phase 1 — every finding here names the visitor behavior it costs.

- **One primary action per view** — each page/section has one visually dominant CTA; two equally-weighted buttons split attention and depress both. Secondary actions exist but look secondary (ghost/text style).
- **CTA above the fold** — on landing pages the primary CTA is visible without scrolling, and recurs after each major persuasion block (services, proof, pricing) so the visitor never has to scroll back up to act. Long pages end with a full-width CTA section — the bottom of the page is a decision point.
- **CTA copy** — verb + value ("Boka kostnadsfri konsultation", "Få offert inom 24h"), never "Submit", "Klicka här", or bare "Kontakt". The button answers "what happens when I press this?".
- **The five-second test** — from the hero alone: what is this, who is it for, what do I do next? A hero with a vague tagline and no CTA fails it. Headline states the value in the visitor's terms, not the company's self-description.
- **Trust signals near the ask** — testimonials with real names/companies, client logos, concrete numbers ("120+ projekt sedan 2015"), certifications, org-nummer and physical address for Swedish SMB sites. Proof placed *next to* the CTA or form, not on a separate about-page the visitor never reaches. Flag unsubstantiated superlatives ("bäst i branschen") — specifics convert, claims don't.
- **Friction at the conversion point** — every form field must earn its place; name + contact + message is usually enough for a lead form. Offer the low-friction alternatives (visible phone number, mailto) beside the form. No required dropdowns or "how did you hear about us" before the relationship exists. State what happens after submit ("Vi återkommer inom en arbetsdag").
- **Direction and momentum** — visual flow leads to the CTA (imagery gaze direction, whitespace isolating the button, contrast stepping toward it). Dead ends — sections that neither persuade nor point anywhere — are findings.

## 3. Copy and scannability

Visitors scan; the markup must reward it.

- Front-loaded sentences and headings — the distinctive word first, qualifier after.
- Meaningful subheadings that carry the argument on their own: reading only the `h2`s should summarize the page.
- Short paragraphs (2–4 sentences) in long-form sections; lists for anything enumerable; bold sparingly for the scannable spine, not decoration.
- Benefit before feature — "Slipp vattenskador" before "Vi använder fuktspärr av typ X". Features support, benefits sell.
- Jargon matched to the audience — a B2C local-services site written like an engineering spec is a finding; so is a developer-tool site written like a lifestyle brand.
- Consistent tone and terminology with the rest of the site (same product names, same voice, same language — no English strings leaking into a Swedish site).

## 4. SEO

- **Per-page metadata** — every page passes its own `title` (50–60 chars, distinctive word front-loaded, ` · <site>` suffix) and `description` (150–160 chars, written for a human deciding whether to click). A page inheriting the site default is a bug.
- **Canonical hygiene** — canonical derives from the real production `site` URL and agrees with the `trailingSlash` setting; a canonical pointing at a redirect is worse than none.
- **Structured data** — JSON-LD matched to the page (`LocalBusiness`/`Organization` on home, `Service` per offering, `FAQPage` for FAQ sections, `Article` with dates and author); only marks up visible content; one script per page.
- **`noindex`** on 404, thank-you/confirmation pages, and anything gated or duplicated — and those routes excluded from the sitemap filter.
- **Headings as SEO surface** — one `h1` per page, not identical to the `<title>`; heading text contains the terms the page should rank for, naturally.
- **Internal links** — relative, none broken, descriptive anchor text (not "här").
- **Multi-language** (when applicable) — `hreflang` alternates including `x-default`, translated metadata and JSON-LD, `lang` matching the route, language switcher linking to the current page's counterpart.

## 5. Performance

Performance is SEO's other half and conversion's precondition — every second of load costs visitors.

- **LCP strategy** — the LCP image (usually the hero) gets `loading="eager"` and `fetchpriority="high"`; everything below the fold stays lazy. Getting this backwards is the most common Lighthouse loss on a marketing site.
- **Image sizing** — `widths` and `sizes` set on every `<Image>`; without `sizes` the browser downloads the largest candidate. Explicit dimensions everywhere so nothing shifts layout.
- **JS payload** — a marketing page ships well under 50 kB of JS; flag anything trending past that and name the source (island, dependency, third-party script).
- **Fonts** — self-hosted via `@fontsource-variable/*`, never a Google Fonts `<link>` (third-party request + CLS). At most two families, variable builds.
- **Third-party scripts** — analytics, chat widgets, and maps each cost measurable LCP; they load deferred or not at all. Maps and video embeds are click-to-load facades, not live iframes on page load.
- **Layout stability** — no CLS from late-loading fonts (fallback metrics), images without dimensions, or injected banners.
- **Animation cost** — animate `transform`/`opacity` only; flag animated `box-shadow`, `filter`, layout properties, and scroll handlers doing per-frame style writes.
