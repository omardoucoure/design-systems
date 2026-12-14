# HaHo design rules

How to compose screens from HaHo components. Every rule is measured from the designer's own example screens (298 phone screens, "300 App Screens" page of the HaHo Figma kit, 6,933 text layers, 1,982 buttons). These rules are applied by default on every screen, iOS, macOS and web. They are not discussed per screen and not guessed: if a case is not covered here, stop and ask, then add the rule here.

Components define how one element looks. This file defines how elements combine: which background, which text colour on it, which spacing, which button size.

## 0. Token source of truth (mobile and web)

| Layer | File | Rule |
|---|---|---|
| Figma variables | `tokens/tokens.json` (semantic, 4 modes), `tokens/primitives.json` (hex, 4 brands) | the only source; exported from the Figma file |
| Swift | `Sources/DesignSystem/Theme/Style.swift`, `Theme/Brand.swift` | every semantic colour resolves to the primitive `tokens.json` names, in every brand and mode |
| Web | `design-system-web/tokens.css` and its copy `Sources/DesignSystem/Atlas/tokens.css` | every role (`--surface-*`, `--text-*`) is a `var(--primitive)` equal to the Figma variable; never a raw hex |

Rules:
1. Never map a token by eye or by "one step lighter". Read the Figma variable, then write it. Dark mode is not a mirror of light mode: `surfaceNeutral2` is `neutrals.8.5` in dark, not `neutrals.8`.
2. `FigmaTokenParitySpecTests` checks Swift primitives, Swift semantic tokens and web roles against the Figma export. It must stay green; a red test is a token bug, never a test to relax.
3. When Figma variables change, re-export the two JSON files first, then fix Swift and web until the parity test is green.
4. Before saying a colour matches the design, measure pixels on the device screenshot and on the Figma frame. A match on a hex in code is not a match on screen.

## 1. Surfaces: which background for which use

| Use | Swift | Web | Share in Figma |
|---|---|---|---|
| Screen / page | `surfaceNeutral05` | `--surface-page` | 289 / 298 screens |
| Default card (almost every card) | `surfaceNeutral2` (DSCard default) | `--surface-card` / `.card` | 368 cards |
| Nested tile inside a card or a sheet (`DSCard` + `.cardSurface(.inset)`), chart track on a neutral card | `surfaceNeutral3` | `--surface-inset` / `.card--inset` | 56 |
| Hero card: the one block the screen is about (KPI, featured metric, player, profile header) | `surfacePrimary100` | `--surface-card-strong` / `.card--strong` | 190 |
| Strong hero, selected segment | `surfacePrimary120` | | 32 |
| Brand accent card (rare, promotional) | `surfaceSecondary100` | `--surface-card-accent` / `.card--accent` | 64 |

Rules:
1. At most one accent card (`surfacePrimary*`, `surfaceSecondary*`) per screen. 73% of the designer's screens have 0 or 1.
2. The accent marks a whole block (card, CTA zone, header), never a row, a label or a section of text.
3. `surfaceNeutral1`, `surfaceSecondary10`, `surfaceSecondary40`, `surfacePrimary80`, `surfaceHero*` are not designer surfaces. Do not use them as a background.
4. Never pick a background for looks. A surface not in this table needs a new row here first.

## 2. Text and icon colour: fixed by the surface

The text colour is never chosen per label. It is read from the surface the label sits on.

| Surface | Main text and icons | Supporting text | Dim text (captions, units, stat labels, timestamps) |
|---|---|---|---|
| `surfaceNeutral05`, `surfaceNeutral2`, `surfaceNeutral3` | `textNeutral9` | `textNeutral8` | `textNeutral9` at `textOpacity75` or `textOpacity50` |
| `surfacePrimary100` | `textNeutral05` | `textNeutral05` at `textOpacity75` | `textNeutral05` at `textOpacity75` or `textOpacity50` |
| `surfacePrimary120` | `textNeutral05` | `textNeutral3` | `textNeutral3` |
| `surfaceSecondary100` | `textNeutral9` | `textNeutral9` at `textOpacity75` | `textNeutral9` at `textOpacity75` |
| Button fills | the button's own label colour | | |

Web: `--text-primary` / `--text-secondary` on neutral surfaces, `--text-on-primary` on `--surface-card-strong`, `--text-on-accent` on `--surface-card-accent`; dim text is the same variable with `opacity: .75` or `.5`.

Rules:
1. Dim text = the surface's text colour with lower opacity. Never a different grey. `textNeutral6`, `--text-muted`, `--text-faint` are not designer tokens: do not use them in new code.
2. Never use `textOnHero` for card content: it stays light in dark mode. Use the pairing above; `textNeutral05` and `textNeutral9` flip with the surface, so a pairing correct in light stays correct in dark.
3. Brand-coloured text (`textPrimary100`, `textSecondary100`) is not used for copy.
4. A component placed on an accent card takes the card's foreground: labels, dividers, gauge dots and icons all follow it. A component that hardcodes a neutral text colour is a DS defect, fixed in the DS.

## 3. Typography: one style per role

| Role | Swift style | Size / weight |
|---|---|---|
| Screen title (top app bar) | `h5` | 20 Medium |
| Card title | `h4`, or `largeSemiBold` for compact cards | 24 Medium / 18 SemiBold |
| Hero number (one per screen, stats only) | `display1` / `display2` / `h1` | 56 / 48 / 40 |
| Body copy | `body` | 16 Medium |
| List title, Big/Medium button label | `bodySemiBold` | 16 SemiBold |
| Label, Small button label | `label` | 14 SemiBold |
| Supporting text | `captionRegular` | 14 Regular |
| Caption, comparison line ("vs last week") | `small` | 12 Medium |
| Badge, chart axis, micro label | `tinySemiBold` / `tiny` | 10 |

Rules:
1. 4 to 6 distinct sizes per screen (designer median 5).
2. Workhorse weights are Medium and SemiBold. No Light, no Bold headings.
3. Never change a style's size at the call site.
4. 12pt (`small`) is for captions and comparison lines only, never for body, supporting text, card labels or helper lines. Supporting and helper text is 14 (`captionRegular`); a label above a card's content is 14 (`caption`), sentence case, never uppercase.
5. Body copy is `body` (16 Medium); Regular weight is the exception (378 of 6,933 texts).
6. Never build a text style by hand (`TypographyStyle(size: ...)`, `.font(.system(size:))`, a `*Size: CGFloat` constant in a screen spec). Pick the role from the table above. A hand-built style is how sizes like 12, 13, 15 and 17 slip in and make a screen look smaller than the design.

## 4. Spacing and shape

| Measure | Value | Swift | Web |
|---|---|---|---|
| Screen side margin | 12 | `spacing.sm` | `--space-sm` |
| Gap between cards and sections | 12 | `spacing.sm` | `--space-sm` |
| Card padding | 32 (compact card 24) | `spacing.xl` (`spacing.lg`) | `--space-xl` (`--space-lg`) |
| List rows inside a card | vertical 12 only; no side padding, the card padding is the inset | `spacing.sm` | `--space-sm` |
| Gap between blocks inside a card | 24 (airy 32, tight 16) | `spacing.lg` | `--space-lg` |
| Title to its caption | 4 | `spacing.xxs` | `--space-xxs` |
| Card radius | 32 | `radius.xl` | `--radius-xl` |
| Inner tile radius | 24 | `radius.lg` | `--radius-lg` |
| Button and badge radius | pill | DS default | DS default |

Rules:
1. Cards are full width, or half width in a two-column row with a 12 gap. On regular width (iPad, desktop) the same tokens apply inside a readable column; cards pair into two columns, they do not grow their padding.
2. Columns: compact width (phone) = 1 column. Regular width = 2 columns. Full width on regular width is reserved for the hero card and for lists or content that needs the width (a lesson, a long list). Every other card is half width.
3. Order cards so half-width cards come in pairs. A half-width card left alone in its row stretches to full width and leaves empty space: move it next to another half card instead.
4. Padding is uniform on all four sides unless the component says otherwise.
5. Every value is a token; an off-scale value is a question, not a rounding.

### App container

| Measure | Value | Swift | Web |
|---|---|---|---|
| Side margin, every width (phone, iPad, desktop) | 12 | `spacing.sm` | `--space-sm` |
| Gap between cards and sections | 12 | `spacing.sm` | `--space-sm` |
| Top below the app bar, bottom above the home indicator | 12 | `spacing.sm` | `--space-sm` |

Rules:
1. One container for every width. No per-device padding constants (no 16 for phone, 40 for iPad): wide screens get two columns, never wider margins.
2. Cards bring their own 32 padding; the container never adds to it.

## 5. Buttons

| Size | Height | Padding H / V | Label | Where |
|---|---|---|---|---|
| Big | 56 | 24 / 16 | 16 SemiBold | the screen's primary action, bottom CTA zone, the main action of a card whose job is to start something (a session, a quiz, a sign-up); fills the card width when the buttons do not fit on one row |
| Medium | 40 | 16 / 8 | 16 SemiBold (Neutral: 14) | app bar actions, icon buttons (40 x 40), body actions |
| Small | 32 | 12 / 4 | 14 SemiBold | secondary actions inside cards, chips, segmented pickers |

| Style | When |
|---|---|
| `filledA` (Secondary 100) | the one brand primary action of the screen |
| `filledC` (Primary 120) | primary action on a brand-tinted area, selected segment |
| `filledB` (Primary 100) | primary action on a neutral card when `filledA` is already used |
| `neutral` | default for everything else (51% of buttons), icon buttons |
| `text`, `outlined` | tertiary actions |

The whole capsule of a button is its tap target, label or not, on every style (`DSButton` sets `contentShape(Capsule())`, so a clear background still takes the click).

Rules:
1. One `filledA` primary action per screen, Big, at the bottom of the screen or of the main card.
2. Buttons hug their label (89%). Full width only for the Big bottom CTA on compact width.
3. Never set a custom height, padding or font on a button. If it feels small, the size variant is wrong: the screen's main action is Big.
4. Icon buttons are Medium Neutral 40 x 40.

## 6. Data visuals

| Element | On a neutral card | On a `surfacePrimary100` card |
|---|---|---|
| Series | `dataSeries` (Secondary 100) | `surfaceSecondary100` |
| Track | `surfaceNeutral05` / `dataTrack` | `surfaceNeutral9` |
| Labels | `textNeutral8` | `textNeutral05` at `textOpacity75`, or `textNeutral3` |
| Second series | `surfacePrimary100` | `textNeutral05` |

Stat card anatomy: title `h4` + one semantic tag badge (delta) in a row, caption `small` 4 below ("vs last week"), then the chart; padding 32, gap 24. A gauge always shows its full empty track so 0% still reads as a gauge. Negative values only use semantic red.

## 7. Icons, tags, lists

- Icons 24 by default, 20 in dense rows. Icon colour = the surface's text colour.
- Tags and counters use semantic colours (`infoFocus`, success, warning, error) or neutral; brand-coloured tags are rare.
- Lists use the List component inside a `surfaceNeutral2` container, padding 12, radius 32; title `bodySemiBold`, supporting `captionRegular` in `textNeutral8`.


### Progress across stages

- Progress across a few ordered stages (chapters then an exam) is a headline percentage with its caption on one line, then one `DSProgressBar` per stage (height `spacing.xs`, fill the surface text, track the text at `textOpacity50`) lined up over the stat column of that stage. Never a dotted semicircular gauge for it: at low progress the gauge reads as empty dots.

### Reading then answering

- A form that tests what a page taught never sits under the reading: the reading ends with its own button (named after the next step, e.g. Check yourself) and the form opens alone on the next page, so the answer is recalled, not copied from just above.
- A form with several answers groups each answer in its own inset card titled with what it asks (the same type as the question, never a 14 pt eyebrow), the verdict a `DSTag` on the right of that title, and its feedback and, on demand, its reference answer sit in one `DSBanner` under the field (message only, same 16 pt as the field). Two blocks per answer at most: the field and the banner. Never a loose badge with free text under it: the eye must tie each result to its answer at a glance.
- A graded form has one filled button at a time: the check action until it has run, then the next step; actions already done turn outlined. A reference answer is shown only on demand after checking, never under the fields.
- The status tints (`errorBg`, `warningBg`, `successBg`, `infoBg`) are light in both modes (the Figma export has no dark value), so text on them is dark ink in both modes (`ThemeConfiguration.inkOnStatusTint`: `textNeutral9` in light, `textNeutral05` in dark), for `DSBanner` messages, `DSToastAlert` titles and messages (its green and yellow fills are light in both modes too) and `DSTag` status labels alike. Never the page's text colour and never the status colour itself on its own tint (orange on cream reads at 1.8:1); the tint carries the status.
- A choice the user toggles (single or multi select) is a `DSSelectableCard`: body 16 label, semibold and a checked `DSCheckbox` when selected, plus the 2 pt ring. A selection shown only by a border change is too faint to read, so never hand-roll a capsule that changes only its stroke.

### Text fields

- Typed text has the same letter spacing as any other text of its style: `DSTextArea` applies the `bodyRegular` tracking as kern on the native text view (`TextEditor` alone ignores `.tracking`, so typed text ran 3% wider than a banner at the same 16 pt). The probe that reaches that native view sits in a `.background`, a sibling of the editor, and SwiftUI hosts every native view side by side, so it picks the native text view whose centre on screen is closest to its own; walking up superviews never meets the editor, and the first text view found is always the first field of the form.
- A field is sized to the answer it expects: one word or a short phrase (a fill-in-the-blank, a name) is a one-line `DSTextField`; an explanation is a `DSTextArea`. Never a tall text area for one word.
| Field sits on | Field background | Swift | Web |
|---|---|---|---|
| Page | `surfaceNeutral2` | `DSTextArea` (reads `\.dsSurface`) | `.input--filled` |
| Card | `surfaceNeutral3` (inset) | same, inside `DSCard` | `.input--filled.input--inset` |
| Inset, hero, accent | `surfaceNeutral05` | same | |

A field never takes the colour of the surface below it: an answer box that matches its card is invisible. Typed text is `textNeutral9` at full strength, the placeholder is the surface dim colour, corners are `radius.md` (12).

While recording a spoken answer, `DSVoiceRecorderBar` takes the field's place with the same fill and corners: a live wave of the voice level in `accentOnSurface` (`DSSparkline` with `.barAlignment(.center)`, 32 bars growing from the middle like a voice spectrum, newest on the right, silence still drawn), the elapsed time `m:ss` in `label` with tabular digits, then two small icon buttons, Cancel `outlined` with `xmark` and Done `filledA` with `check`. Recording is never shown by a label change alone.

A close or cancel glyph is always `DSIcon.xmark`. `DSIcon.x` is the X brand logo and never means close.

### Bottom of a screen

- Content scrolls under the system tab bar and home indicator through the native safe area; the screen adds only the `spacing.sm` container gap. A design mock's baked-in tab bar or home indicator height is never copied as padding.

- A pager's buttons (Back, Next, a final action such as Take the quiz) share one row: the outlined one on the left, the filled one on the right; the final action takes Next's place, never a row of its own.

### Width on iPad

- Text screens (quiz, lesson, forms) are one column capped at a reading width of 720 pt, centred, so a line stays near 45 to 75 characters (Apple readable content guide).
- Dashboards use the full width with the `spacing.sm` container and put cards in two columns, so no card grows past a readable line.

### Quiz and answer screens

- One column on every width, iPad included: prompt card, then answer card, then the Big `filledA` submit. Never squeeze two columns into a reading-width frame.
- Starting a quiz opens the first question; no intro or summary page in between.
- A text field inside a labelled card takes no title of its own: the card label already names it.
- Choice keys (confidence 1 to 5 and similar) on a card use the `inset` surface so they read as controls; their label is `caption` 14, never `tiny` (10) or 12.
- A row of keys that does not fit moves under its label instead of overflowing the card.
- A graded answer shows `DSResultMark` at the top of the result: a green (`success`) check when correct, a red (`error`) cross otherwise (partial counts as wrong), popping in with a spring and a matching haptic; static when Reduce Motion is on.
- A question with several parts gets one field per part: each part has its title above its fields (`bodySemiBold`), then a `DSTextArea` for an explanation or N numbered single-line `DSTextField`s for a list of N. Every field, area or single line, takes its fill from the surface below it (on a card: `surfaceNeutral3`).

### Long reading text

- The question a reader thinks about before reading (a lesson's "Think first") is the one featured card of the screen: `hero` surface, text and label from the hero surface; the worked example sits on the `accent` surface (forest `primary100` in dark), text and label from that surface, so it reads apart from the prose; the read and takeaway cards stay on `card`.

- Long reading prose sits in a card with its label, like the example and the takeaway; never bare text on the screen background.

Lesson and article prose (paragraphs a person reads, not short card text) uses `largeRegular` 18; its key line (takeaway) uses `largeSemiBold` 18. `body` 16 stays for short text inside cards and controls.

### Loop diagrams in an app

- Every text inside a lesson part is 18: prose `largeRegular`, prompts, takeaways, questions and field titles `largeSemiBold`, the same roles as diagram text; only the card label and the field text keep their own size.
- A concept that cycles (a lifecycle, a feedback loop, three parties around a gap) is a `DSLoopDiagram`, not an atlas: 3 nodes on a triangle, 4 on a diamond, straight wires with an arrow per edge or an edge label (`largeRegular` 18 on the page colour) in its place. Nodes are `card` surface boxes with the card padding `spacing.xl` and centred text (title `largeSemiBold` 18, detail `largeRegular` 18, radius `xl` 32 like every card); the animation is the atlas one: the running node fills left to right in `accentOnSurface` over 1.8 s with its text switching to `onAccentText` at the fill edge, stays filled once done, then the atlas bubble (glowing head, three fading trail dots) travels to the next node at the atlas speed (100 pt/s, at most 2.2 s a hop); after the last hop the board holds 2.4 s and starts again. Static under Reduce Motion. It sits straight on the screen, like an atlas.

### Atlas diagrams in an app

- A running atlas card switches its text colour exactly at the fill edge: the cut is measured from the text start (card edge plus the card padding), so no text falls dark on the dark card. An embedded atlas shows no arrowheads: the flowing dots and the bubble give the direction, and the bubble never ends its hop on top of an arrow.
- An embedded atlas plays by itself as soon as it is laid out and starts again when it ends, like a loop diagram; it has no Play or Replay button. Static under Reduce Motion.
- Text in a diagram (atlas card, loop node, edge label) uses the lesson body type: titles `largeSemiBold` 18, descriptions `largeRegular` 18 and allowed to wrap, never a smaller `small` or `body` 16. Panels and cards in an embedded atlas take the card padding `spacing.xl` (32) like every app card.

- An embedded atlas has no container background: it sits straight on the screen (transparent board), never on an inset or the white overlay.
- An embedded atlas has no padding or margin of its own: its panels touch the column edges like any card. The engine's fit writes an inline stage margin, so the embed override is `!important`. Cards in a panel fill the panel width in equal columns, so the outer cards touch the panel padding on both sides, with `space-xxxxl` (64) between columns so the wire between two cards stays long enough to read. It stays hidden until the page has laid out (fonts loaded, two frames), then fades in; the app warms the web engine at launch (`DSAtlasWebView.prewarm()`), so the board never flashes half drawn.
- Cards side by side in one panel spread to its two edges (the first at the far left, the last at the far right), never centred as a group.
- Cards side by side in a panel keep the same gap as between panels (`--at-row-space`, `space-xl`), wider than the panel padding.
- Tapping a card opens its detail inside the board, inset `space-sm` on every side, never sliding past the edge.
- A wire joins only cards that are related: cards of different panels are independent, so the walk plays one panel after another with no wire between panels.

### Widgets and Live Activities

A home or Lock Screen widget and a Live Activity are drawn with `DSWidgetTipCard` on the `hero` surface (`surfacePrimary100`, text `textNeutral05`, supporting text at `textOpacity75`); the host paints `DSWidgetTipCard.background(theme:)` with `containerBackground` or `activityBackgroundTint`. Density follows the space: `compact` (headline `bodyBold`, no detail) for small and Lock Screen widgets, `regular` (headline `h5`, detail `body` up to 5 lines) for medium widgets and the Live Activity, `expanded` (headline `h4`, full detail, the example) for large widgets. Eyebrow `caption`, footnote and position `captionRegular`; padding `md`, `lg`, `xl` by density, gap `xs`. Never a raw colour or `Font.system` in a widget.

## 8. Before shipping a screen

| Check | Pass when |
|---|---|
| Page background | `surfaceNeutral05` |
| Accent cards | 0 or 1 |
| Every text colour | read from the section 2 table for its surface |
| Dim text | surface text colour + opacity, no `textNeutral6` |
| Sizes per screen | 4 to 6, all from section 3 roles |
| Card padding / gap | 32 / 24 (compact 24) |
| Primary action | one `filledA`, Big |
| Columns | 1 on phone, 2 on regular width, no lone half card |
| Container | 12 side, 12 gap, 12 top and bottom, on every width |
| Colours on screen | measured on the device screenshot against the Figma frame |
| Token parity | `FigmaTokenParitySpecTests` green |
| Values | all tokens, no literals |
