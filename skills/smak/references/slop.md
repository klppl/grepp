# Slop catalog

Tells that make a UI read as machine-made. Each has a stable ID. Scan for them after building and before hand-back. A tell is a default rather than a bug: it may stay only if taste.md or the owner asks for it, and the hand-back then says so.

Format: **Looks like** · **Why it's bad** · **Instead**.

## How to judge

- **Count the stack, not the hit.** One tell on its own is a nit. Several different tells on one page (five or more) means the page is a template; fix the composition, not just the items.
- **Watch the escape.** Removing the obvious tells (purple, Inter, three cards) tends to land on the next default: the "tasteful" looks in S-26 to S-30. Ask: would I have ended up here for any similar page? If yes, it is still a default. Go back to the direction in [ux](ux.md#direction).
- **Removing is half the job.** A page stripped of slop and given nothing in its place looks empty and generic. What fills the gap comes from the direction (its world, moment and signature), not from the next pattern on hand.

## Web: layout and structure

### S-01 Eyebrow over every heading
- **Looks like:** a small label ("FEATURES", "How it works") above each section heading.
- **Why it's bad:** it says the same thing twice and makes every section look like a template slot.
- **Instead:** let the heading do the work. If the label is clearer than the heading, make the label the heading.

### S-02 Tracked uppercase micro-labels
- **Looks like:** `text-transform: uppercase; letter-spacing: .1em; font-size: 12px` on labels, tags, nav, table heads.
- **Why it's bad:** it's the most common machine default; harder to read, and in Swedish it shouts.
- **Instead:** body face, sentence case, a step smaller or a different weight.

### S-03 Three feature cards in a row
- **Looks like:** icon + title + two lines, three times, equal width.
- **Why it's bad:** it fills space without making a point; every product looks like this.
- **Instead:** show the one thing that matters at a real size, or write a short list. Let the content decide the count.

### S-04 Everything centred
- **Looks like:** headings, paragraphs, buttons and lists all `text-align: center`.
- **Why it's bad:** centred paragraphs are slow to read and the page loses an edge to hang from.
- **Instead:** left-align by default (R-07); centre only a single short element.

### S-05 Cards inside cards
- **Looks like:** a bordered, rounded, shadowed box inside another one.
- **Why it's bad:** nested containers add noise and no hierarchy.
- **Instead:** one surface level; separate inner items with space, a rule or a background step.

### S-06 Same section rhythm all the way down
- **Looks like:** heading, sub-line, grid, repeat, each section the same height and padding.
- **Why it's bad:** nothing stands out, so nothing is important.
- **Instead:** vary scale; give the one important section most of the room.

### S-07 Bento grid for its own sake
- **Looks like:** a mosaic of differently sized tiles with mixed content.
- **Why it's bad:** it's a style reached for when there's no content to arrange.
- **Instead:** a grid only when items really are peers; otherwise a sequence.

### S-08 Newsletter box on every page
- **Looks like:** "Stay in the loop" plus an email field at the bottom of everything.
- **Why it's bad:** an ask nobody wanted, often with no newsletter behind it.
- **Instead:** only when a real newsletter exists and the owner asks for it.

### S-09 The stats strip
- **Looks like:** "10k+ users · 99.9% uptime · 24/7 support" in big numbers.
- **Why it's bad:** almost always invented (F-01), and even real numbers mean little without context.
- **Instead:** one real number with context, or nothing.

## Web: colour and surface

### S-10 Purple-to-blue gradient
- **Looks like:** violet-to-indigo backgrounds, buttons or text, often on dark.
- **Why it's bad:** the default colour of AI tools; it signals "template" instantly.
- **Instead:** one accent colour (R-02), solid.

### S-11 Glassmorphism with no purpose
- **Looks like:** `backdrop-filter: blur()` panels over gradient blobs.
- **Why it's bad:** it lowers contrast and costs performance for no gain.
- **Instead:** solid surfaces. Blur only where content really scrolls under a bar.

### S-12 Glows, blobs and orbs
- **Looks like:** blurred coloured circles behind the hero, neon glows on cards.
- **Why it's bad:** decoration that stands in for content.
- **Instead:** whitespace and type.

### S-13 Rounded corners and shadows on everything
- **Looks like:** `border-radius: 16px; box-shadow: …` on every element.
- **Why it's bad:** when everything is raised, nothing is.
- **Instead:** R-14: radius and shadow mean something.

### S-14 Framework default palette
- **Looks like:** Tailwind's indigo-500, slate-900 and friends, or Bootstrap blue.
- **Why it's bad:** it shows nobody chose a colour.
- **Instead:** pick the accent from taste.md or the brand, tint the neutrals towards it.

### S-15 Pure black on pure white, or grey on grey
- **Looks like:** `#000` on `#fff`, or `#888` body text on `#f5f5f5`.
- **Why it's bad:** the first is harsh, the second fails contrast (F-02).
- **Instead:** a near-black ink and an off-white paper, both tinted; check contrast.

## Web: type and copy

### S-16 One coloured word in the headline
- **Looks like:** "Build *faster* with X" with one word in the accent or a gradient.
- **Why it's bad:** the most recognisable AI hero tell.
- **Instead:** the whole headline in one colour and weight.

### S-17 Inter by default
- **Looks like:** Inter (or Roboto, Poppins) imported for everything.
- **Why it's bad:** a font import nobody chose, adding weight for no character.
- **Instead:** a system font stack (taste.md), or a font chosen for a reason.

### S-18 "Supercharge your X" heroes
- **Looks like:** "Supercharge / Unlock / Elevate / Revolutionize your workflow", "Seamless", "Effortless", "Next-generation".
- **Why it's bad:** says nothing and sounds like an ad. In Swedish it's worse: "Lyft ditt arbetsflöde till nästa nivå".
- **Instead:** say what it does in plain words. "8 grader och molnigt", not "Väderupplevelsen du förtjänar".

### S-19 Emoji as icons
- **Looks like:** 🚀 ⚡ ✨ in front of headings or bullets.
- **Why it's bad:** they render differently everywhere, read aloud oddly, and look unfinished.
- **Instead:** no icon, or one icon family (R-18).

### S-20 Middot meta strings and arrow links
- **Looks like:** "Design · Code · Ship", "Learn more →".
- **Why it's bad:** filler punctuation that signals template.
- **Instead:** a real sentence or a plain link text.

### S-21 Generic CTA pairs
- **Looks like:** "Get started" + "Learn more" side by side.
- **Why it's bad:** two vague actions where one specific one would do.
- **Instead:** one verb for the actual action ("Boka bord", "Ladda ner appen").

## Web: proof and trust

### S-22 Wall of fake logos
- **Looks like:** "Trusted by" with greyed-out company logos.
- **Why it's bad:** invented social proof (F-01).
- **Instead:** only logos the owner provides and is allowed to use.

### S-23 Fake testimonials
- **Looks like:** a quote, a stock face, "Sarah K., Product Manager".
- **Why it's bad:** fabricated (F-01) and everyone can tell.
- **Instead:** real quotes with a real name, or none.

### S-24 Fake UI chrome and mockups
- **Looks like:** a hand-drawn browser window with three dots, a fake dashboard with random charts.
- **Why it's bad:** it pretends to show a product that isn't there.
- **Instead:** a real screenshot, or the real component itself.

### S-25 Pricing table with a "Most popular" badge
- **Looks like:** three tiers, the middle one raised and badged.
- **Why it's bad:** invented when there's no real pricing; a nudge pattern when there is.
- **Instead:** real prices only; badge only if it's true and the owner wants it.

## Web: the tasteful escape

The looks agents reach for once they know to avoid the purple gradient. Each is fine when the product's direction calls for it; none is fine as the safe choice.

### S-26 Cream paper with a clay accent
- **Looks like:** a warm cream or sand background, a high-contrast serif for headings and a terracotta, rust or clay accent.
- **Why it's bad:** it has become the default "designed by someone with taste" look, so it now reads as generated.
- **Instead:** tint the paper and pick the accent from the product's world (T-08), not from what looks tasteful in general.

### S-27 Near-black with one acid accent
- **Looks like:** a near-black page, grey text, one lime, acid-green or vermilion accent, small monospace labels.
- **Why it's bad:** the default "technical and serious" look; it fits every developer tool equally, so it says nothing about this one.
- **Instead:** decide light or dark from how and where the product is used, and the accent from its world.

### S-28 Newspaper cosplay
- **Looks like:** hairline rules everywhere, zero radius, dense multi-column text, a masthead, dates and section numbers on a site with no news.
- **Why it's bad:** borrowed editorial chrome with no editorial content behind it.
- **Instead:** editorial structure only for editorial content. Otherwise let the content's own shape decide the layout.

### S-29 Italic serif word in a sans headline
- **Looks like:** "Plan your week, *beautifully*" with one word in an italic serif.
- **Why it's bad:** the tasteful version of S-16; just as recognisable.
- **Instead:** one family and style per headline.

### S-30 Decorative numbering
- **Looks like:** `01`, `02`, `03` (or `No. 1`) in front of sections, features or steps that have no order.
- **Why it's bad:** it fakes structure. Numbers promise a sequence.
- **Instead:** number only real sequences (steps a person follows, a ranked list). Otherwise headings alone.

## Web: components and motion

### S-31 Coloured stripe on cards
- **Looks like:** a thick coloured left or top border on cards, callouts or table rows, as decoration.
- **Why it's bad:** a component-kit default that adds colour without meaning.
- **Instead:** no stripe, or a stripe that means one thing (a status) and is paired with text (F-08).

### S-32 Icon in a tinted tile
- **Looks like:** every icon sitting in a rounded square or circle filled with a pale version of the accent; check marks in tinted circles.
- **Why it's bad:** it makes icons look important without making them useful.
- **Instead:** the plain icon at text size, or no icon (R-18).

### S-33 Pill badge above the headline
- **Looks like:** a small rounded pill over the hero headline: "✨ New: version 2.0", "AI-powered", a dot and a thin border.
- **Why it's bad:** a template slot that usually repeats the headline or announces nothing.
- **Instead:** remove it. Real news gets a plain text link.

### S-34 Every card lifts on hover
- **Looks like:** `transform: translateY(-4px)` and a bigger shadow on every card, button and tile.
- **Why it's bad:** motion with no meaning; it suggests everything is clickable, including what isn't.
- **Instead:** hover feedback only on things that are clickable: a colour or surface step (R-13).

### S-35 Fake liveness
- **Looks like:** numbers that count up on load, a pulsing "live" dot, a headline that types itself out, a looping logo strip.
- **Why it's bad:** it pretends something is happening. A pulsing dot on static data is a small lie.
- **Instead:** show numbers at their value. A live indicator only for data that really updates (T-14).

### S-36 Slogan shapes
- **Looks like:** "Not a tool. A teammate.", "Fast. Simple. Yours.", lists of three adjectives, "X, reimagined".
- **Why it's bad:** sentence shapes models default to. They sound like an ad and say nothing specific (T-12).
- **Instead:** one plain sentence with the product's own nouns. Swap the name for a competitor's: if it still fits, rewrite it.

## Web: inside the app

The product behind the landing page converges too.

### S-37 "Something went wrong"
- **Looks like:** one generic error message ("Något gick fel", "Oops!") for every failure.
- **Why it's bad:** the person can't tell what happened or what to do.
- **Instead:** say what failed, whether their input is safe, and what to do next: "Kunde inte spara. Ingen anslutning. Dina ändringar finns kvar; försök igen."

### S-38 Stock empty state
- **Looks like:** a friendly illustration, "Nothing here yet!" and "Create your first project".
- **Why it's bad:** the same screen in every app, and it explains nothing about this one.
- **Instead:** say what will appear here and how it gets here, in the product's words. An illustration only if the product already has one.

### S-39 A card for every metric
- **Looks like:** a row of four KPI cards, each with a number, an icon, a percentage and a sparkline; then a dashboard with every widget a dashboard could have.
- **Why it's bad:** nothing leads, and most of it nobody asked for.
- **Instead:** decide the one number or chart the person came for and give it the room. Other numbers small and plain; drop modules with no job.

### S-40 Changes with no reference
- **Looks like:** "+12%", "↑ 3", a green arrow, with nothing saying compared to what.
- **Why it's bad:** a number that can't be read is decoration; often it's also invented (F-01).
- **Instead:** state the baseline: "+12 % mot förra månaden". One number format per screen, tabular figures (X-02).

### S-41 Rainbow charts
- **Looks like:** every bar or series in a different colour, or in five shades of the accent; gradient or glowing bars.
- **Why it's bad:** colour stops carrying meaning, so nothing stands out.
- **Instead:** neutrals for context, the accent only on the series that matters, a legend or direct labels (F-08).

### S-42 Leftovers
- **Looks like:** `<!-- Hero section -->` comments, a generator `<meta>` tag, the framework's starter favicon or README, `lorem ipsum`, `example.com`, "John Doe", `[Company]`.
- **Why it's bad:** it shows nobody finished the page.
- **Instead:** remove them. Missing content is an obvious placeholder listed in the hand-back (F-01), not template filler.

### S-43 Drift between pages
- **Looks like:** different button styles, radii, greys or heading sizes from one page or screen to the next.
- **Why it's bad:** each page was generated on its own; together they don't look like one product.
- **Instead:** tokens declared once and used everywhere (R-05, R-06). Check a second page against the first before hand-back.

## SwiftUI

### SW-01 Gratuitous gradients
- **Looks like:** `LinearGradient` backgrounds on screens, buttons and cards.
- **Why it's bad:** it fights the system look and dark mode, and lowers contrast.
- **Instead:** system backgrounds (`Color(.systemGroupedBackground)`), one tint.

### SW-02 Custom controls replacing native ones
- **Looks like:** a hand-built toggle, segmented control, tab bar or navigation bar.
- **Why it's bad:** loses accessibility, Dynamic Type and platform behaviour for free.
- **Instead:** `Toggle`, `Picker(.segmented)`, `TabView`, `NavigationStack`, styled lightly (R-15).

### SW-03 Hardcoded font sizes
- **Looks like:** `.font(.system(size: 17))`.
- **Why it's bad:** breaks Dynamic Type (F-16).
- **Instead:** text styles (`.font(.body)`, `.headline`), or `@ScaledMetric` for custom sizes.

### SW-04 Ignoring safe areas
- **Looks like:** `.ignoresSafeArea()` on content, or fixed top padding to clear the notch.
- **Why it's bad:** content collides with system UI on some device (F-19).
- **Instead:** ignore safe areas only for backgrounds; use `.safeAreaInset` for bars.

### SW-05 Cards on cards in a ScrollView
- **Looks like:** a `ScrollView` of rounded, shadowed `VStack`s that imitate a list.
- **Why it's bad:** loses swipe actions, separators, selection and accessibility.
- **Instead:** `List` with `.insetGrouped` or sections.

### SW-06 Hardcoded colours
- **Looks like:** `Color(red:green:blue:)` or `.white`/`.black` for text and backgrounds.
- **Why it's bad:** breaks dark mode and increased contrast (F-20).
- **Instead:** semantic colours (`.primary`, `.secondary`, `Color(.label)`) and asset colours with dark variants.

### SW-07 SF Symbol soup
- **Looks like:** a symbol next to every row and label, in several rendering modes and colours.
- **Why it's bad:** visual noise; icons stop meaning anything.
- **Instead:** symbols where they help recognition, one rendering mode per screen.
