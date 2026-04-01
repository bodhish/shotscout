# Design System — ShotScout

## Product Context
- **What this is:** Location-indexed community library of AI-generated shoot plans for video creators
- **Who it's for:** Young Indian creators (20-30) shooting on phones and mirrorless cameras at real locations
- **Space/industry:** Creator tools, video planning, location scouting
- **Project type:** Mobile-first web app (Rails 8 + Hotwire + Tailwind)

## Aesthetic Direction
- **Direction:** Warm Documentary
- **Decoration level:** Intentional (subtle paper-like warmth in backgrounds, no grain overlays or blobs)
- **Mood:** A well-worn Moleskine journal meets a film location scout's notebook. Warm, grounded, tactile. Professional but alive. The tool you reach for before you press record.
- **Key insight:** Every other creator tool goes dark because they process media. ShotScout is pre-capture. Users are outdoors in daylight at beautiful places. The interface should reflect that energy, not an editing room.

## Typography
- **Display/Hero:** Instrument Serif — editorial gravitas, cinematic warmth. Used for plan titles, location names, shot names in shoot mode, hook quotes.
- **Body:** Instrument Sans — clean, readable, pairs perfectly with Instrument Serif. Used for descriptions, metadata, form labels, body text.
- **UI/Labels:** Instrument Sans (weight 600, uppercase, tracked 0.08em) — section labels, counters, badges.
- **Data/Tables:** Instrument Sans (tabular-nums) — ratings, shot counts, durations.
- **Code:** JetBrains Mono (if needed).
- **Loading:** Google Fonts `family=Instrument+Sans:ital,wght@0,400;0,500;0,600;0,700;1,400&family=Instrument+Serif:ital@0;1`
- **Scale:**
  - Display XL: 48px (location hero, only on large screens)
  - Display: 32px (plan titles, location names)
  - Display SM: 24px (section headings)
  - Title: 20px (plan card titles)
  - Body LG: 18px (hook quotes, tagline)
  - Body: 16px (default body text)
  - Body SM: 14px (metadata, secondary text)
  - Caption: 13px (plan card meta)
  - Label: 12px (form labels, section counters)
  - Micro: 11px (tags, badges, type tags)

## Color
- **Approach:** Restrained warm palette. Terracotta accent on aged paper.
- **Background:** #FAF7F2 — warm off-white, like aged paper
- **Background subtle:** #F5F0E8 — slightly darker for sections, tag backgrounds
- **Surface:** #FFFFFF — cards, modals, inputs
- **Text primary:** #1C1917 — warm near-black
- **Text secondary:** #78716C — warm gray for metadata
- **Text tertiary:** #A8A29E — labels, placeholders
- **Accent:** #C2410C — terracotta/burnt orange. The signature color. Buttons, ratings, active states, progress bars.
- **Accent hover:** #9A3412 — darker terracotta for hover/active
- **Accent light:** #FFF7ED — accent tint for selected pills, highlights
- **Accent border:** #FDBA74 — amber border for type tags, badges
- **Border:** #E7E5E4 — card borders, dividers
- **Border hover:** #D6D3D1 — hover state borders
- **Semantic:**
  - Success: #166534 on #F0FDF4 with #BBF7D0 border
  - Warning: #B45309 on #FFFBEB with #FDE68A border
  - Error: #B91C1C on #FEF2F2 with #FECACA border
- **Shoot mode (exception):** Pure black #000000 background, white #FFFFFF text, terracotta accent for progress and duration. This is the ONE dark screen, designed for outdoor high-contrast use.

## Spacing
- **Base unit:** 4px
- **Density:** Comfortable
- **Scale:** 2xs(2px) xs(4px) sm(8px) md(16px) lg(24px) xl(32px) 2xl(48px) 3xl(64px)
- **Touch targets:** 48px minimum height for all interactive elements (buttons, pills, inputs, list items). Non-negotiable for outdoor one-handed use.

## Layout
- **Approach:** Grid-disciplined, single column mobile
- **Max content width:** 480px on mobile, phone-framed on desktop (intentional, not broken)
- **Border radius:** sm(6px) md(10px) lg(16px) pill(100px)
- **Shadows:**
  - sm: 0 1px 2px rgba(28,25,23,0.04)
  - md: 0 2px 8px rgba(28,25,23,0.06), 0 1px 2px rgba(28,25,23,0.04)
  - lg: 0 4px 16px rgba(28,25,23,0.08)
- **Sticky CTA bars:** All primary actions (Generate, Start Shooting) use a sticky bottom bar with gradient fade from background color. Never let the primary action scroll out of view.

## Motion
- **Approach:** Minimal-functional
- **Easing:** enter(ease-out) exit(ease-in) move(ease-in-out)
- **Duration:** micro(100ms) short(150ms) medium(250ms)
- **Specific animations:**
  - Pill selection: border + background transition 150ms
  - Screen transitions: Turbo Drive with View Transitions API
  - Generation progress: multi-step text animation with opacity fade between steps ("Studying Fort Kochi..." → "Designing 8 shots...")
  - Shoot mode shot transition: content opacity 0 → translateY(4px) → fade in 150ms
  - Completion check: scale 0 → 1 with cubic-bezier(0.16, 1, 0.3, 1) 500ms
  - No decorative animations. Every animation serves comprehension or feedback.

## Component Patterns
- **Plan cards:** White surface, 1px border, lg radius, sm shadow. Hover: md shadow + border-hover. Serif title, sans metadata.
- **Type tags:** Accent light background, accent border, accent text. Micro size, uppercase, pill radius.
- **Plan tags:** bg-subtle background, secondary text. Micro size, pill radius.
- **Pills (form):** Surface background, 1px border, pill radius. Selected: accent-light bg, accent border, accent text.
- **Search box:** Surface background, 1px border, md radius, 52px height. Focus: accent border + 3px accent glow ring.
- **Rating display:** Accent color, body weight 600, tabular-nums.
- **Hook quotes:** Instrument Serif italic, secondary color, 2px accent left border, 16px left padding.
- **Section labels:** Instrument Sans, 12px, weight 600, uppercase, tracked 0.08em, tertiary color.
- **Location icons:** Text-based initials (FK, MT, MD) or category abbreviation in a bordered square. No emoji.

## Decisions Log
| Date | Decision | Rationale |
|------|----------|-----------|
| 2026-03-30 | Initial design system created | Created by /design-consultation. Warm Documentary aesthetic chosen to differentiate from dark-UI competitor tools. |
| 2026-03-30 | Instrument Serif + Sans chosen | Editorial gravitas without stuffiness. Perfect serif/sans pairing from the same family. |
| 2026-03-30 | Terracotta #C2410C as accent | Earthy, cinematic, connected to physical locations. No competitor uses this color. |
| 2026-03-30 | Light theme (not dark) | ShotScout is pre-capture, used outdoors in daylight. Light theme is more readable in sunlight and differentiates from editing tools. |
| 2026-03-30 | Shoot mode is the ONE dark screen | High contrast black for outdoor filming use. The transition from light to dark marks "stepping behind the camera." |
