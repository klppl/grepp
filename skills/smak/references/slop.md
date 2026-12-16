# Slop catalog

Tells that make a UI read as machine-made. Each has a stable ID. Scan for them after building and before hand-back. A tell is a default rather than a bug: it may stay only if taste.md or the owner asks for it, and the hand-back then says so.

Format: **Looks like** · **Why it's bad** · **Instead**.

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
