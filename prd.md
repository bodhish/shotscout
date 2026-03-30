# ShotScout — Product Requirements Document v2

**Version:** 2.0
**Date:** March 30, 2026
**Status:** Draft for Review

---

## 1. Product Vision

ShotScout is an AI video director that understands your location and tells you exactly what to shoot. Pick a real place — a beach, a market, a fort — and instantly see shoot plans other creators have used there, or generate a new one. Every plan generated becomes part of a growing location library that helps the next creator who shows up.

**One-line pitch:** Pick a place. Get the shot list. Shoot a great reel.

**Core model:** Location-indexed community library of AI-generated shoot plans. Every generation is public by default. The product gets smarter and more useful with every user.

**What ShotScout is not:** It is not another AI script generator. It is not a video editor. It is a location-aware shoot planner with a community library that compounds over time.

---

## 2. The Core Loop

This is the fundamental product loop that makes ShotScout a network-effect product, not just an AI wrapper:

```
User arrives at a location
        ↓
Searches or detects the place
        ↓
Sees existing plans from other creators  ←──┐
        ↓                                    │
Uses one OR generates a new plan             │
        ↓                                    │
New plan is saved to that location ──────────┘
        ↓
Shoots using guided mode
        ↓
Location gets richer for the next user
```

Every generation is a contribution. The busiest locations accumulate the most plans — cinematic, documentary, food, event — giving future users a menu of approaches. This is the moat: no competitor can replicate a location library built by thousands of real creators at real places.

---

## 3. Target Users

### Primary — Indian creators who want better reels from real places without formal film knowledge

| Segment | Need | Frequency |
|---|---|---|
| Beginner creators | Don't know what shots to take or in what order | Weekly |
| Travel creators | Need fast shot plans at new locations | Per trip |
| Instagram reel makers | Want polished-looking content without production knowledge | 3–5x/week |
| Students learning videography | Need structured practice with real feedback | Daily |
| Small business owners | Want professional-looking reels of their shop, food, or service | Monthly |
| Church/event shooters | Need a shot checklist for ceremonies and gatherings | Per event |
| YouTube short creators | Need efficient shooting workflows for short-form content | Weekly |
| Photographers exploring video | Understand framing but not sequencing or movement | Weekly |

### User Persona — "Riya"

Riya is a 24-year-old in Kochi who posts travel reels on Instagram. She has 2,400 followers and shoots on her iPhone. She visits interesting places on weekends but her reels feel "random." She wants someone to just tell her: "stand here, shoot this, then this, then this." When she searches "Fort Kochi" on ShotScout, she sees 14 plans other creators have already generated — a sunset cinematic walk, a food street vlog, a heritage architecture reel. She picks one, adapts it, and shoots. Next time she visits Alleppey, she generates her own plan — and it's there for the next creator.

---

## 4. Core User Promise

**"Open the app, pick where you are, and get a shot list to create a polished 1-minute video."**

Five guarantees:

1. You will see what other creators have shot at this exact location
2. You will know exactly what shots to capture
3. You will know the order to shoot them in
4. You will know what camera movement to use for each shot
5. You will understand why each shot matters

---

## 5. Core Workflow

### Step 1 — Find Your Location

Three entry points, all available in V1:

**A. GPS auto-detect** — App reads current location, reverse geocodes to a place name and place type. User confirms or adjusts. "You're near Fort Kochi Beach Road. Is this right?"

**B. Search** — User types a place name. Autocomplete powered by Google Places API. Returns matching locations with type classification.

**C. Browse nearby** — Map view showing nearby locations that already have plans. Pins show plan count. Cluster density shows popular shooting areas.

Every location becomes a **Location Page** — the central organizing unit of the product.

### Step 2 — The Location Page

This is the most important screen in the product. When a user lands on a location, they see:

```
┌─────────────────────────────────────┐
│  Fort Kochi Beach Road              │
│  Kochi, Kerala                      │
│  Beach · Waterfront · Heritage      │
│                                     │
│  ☀ Golden hour in 2h 14m            │
│                                     │
│  ─── 14 shoot plans ───             │
│                                     │
│  🎬 Sunset Cinematic Walk     ★4.2  │
│     by @riya · Cinematic · 8 shots  │
│                                     │
│  🎬 Heritage Street Food      ★3.8  │
│     by @arjun · Food vlog · 10 shots│
│                                     │
│  🎬 Morning Fisher Life       ★4.5  │
│     by @meera · Documentary · 9 shots│
│                                     │
│  🎬 Quick Phone Reel          ★4.0  │
│     by @dev · Beginner · 6 shots    │
│                                     │
│  [ + Generate New Plan ]            │
│                                     │
└─────────────────────────────────────┘
```

Key elements:
- Location name, area, type tags
- Golden hour countdown (solar position calculation)
- All existing plans sorted by rating, with style tag, shot count, and creator attribution
- "Generate New Plan" button at the bottom

Plans are public by default. Every plan shows the creator who generated it (username or anonymous), the style, the shot count, and a community rating.

### Step 3 — View or Generate a Plan

**Option A: Use an existing plan**

User taps a plan card → sees the full storyboard → taps "Start Shooting" to enter guided mode. Zero AI cost for existing plans.

**Option B: Generate a new plan**

User taps "Generate New Plan" and selects context:

| Input | Options |
|---|---|
| Video intent | Cinematic reel · Travel memory · Food vlog · Event highlight · Wedding mood · Talking head + B-roll · YouTube short · Practice mode |
| Time of day | Auto-detected from clock, user can override |
| Vibe | Cinematic · Raw · Energetic · Moody · Warm · Documentary |
| Skill level | Beginner · Intermediate · Experienced |
| Camera | Phone · Phone + gimbal · Mirrorless · Action cam |
| Solo or with subject | Solo · With one person · With group |

AI generates a plan in 3–5 seconds. The plan is immediately saved to the location and visible to all future users.

### Step 4 — Guided Shoot Mode

Full-screen, minimal, one-shot-at-a-time:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━
Shot 1 of 8        ████░░░░
━━━━━━━━━━━━━━━━━━━━━━━━━━━

WIDE ESTABLISHING SHOT
Road and buildings — 4 sec

Hold steady. Sky in top half.

━━━━━━━━━━━━━━━━━━━━━━━━━━━
  [ Skip ]      [ ✓ Done ]
━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Each card: shot name, one-line instruction, duration. Tap "Done" to advance. Progress bar at top. Skip available. High contrast for outdoor use.

Optional: expand any shot card to see "Why this shot?" explanation (Learn Mode inline).

### Step 5 — Edit Assist

After completing shots, the plan shows:

- Recommended clip order (may differ from shoot order)
- Trim guidance per clip
- Speed adjustment suggestions
- Voiceover script with per-shot lines
- Music mood and BPM recommendation
- Caption and hashtag suggestions
- Export tips for CapCut, InShot, VN

### Step 6 — Rate the Plan

After shooting, user rates the plan (1–5 stars) and optionally leaves a one-line note ("sunset was perfect for this" or "too many close-ups, needed more wide shots"). Ratings surface the best plans per location.

---

## 6. Data Model

### 6.1 Core Entities

**Location**
- `id` (primary key)
- `name` (string) — "Fort Kochi Beach Road"
- `place_id` (string) — Google Places ID for deduplication
- `latitude` / `longitude` (decimal)
- `city`, `state`, `country` (strings)
- `place_types` (array of strings) — ["beach", "waterfront", "heritage"]
- `plans_count` (integer, counter cache)
- `created_at`, `updated_at`

**Plan** (the core content unit)
- `id` (primary key)
- `location_id` (foreign key → Location)
- `user_id` (foreign key → User, nullable for anonymous)
- `title` (string) — "Sunset Cinematic Walk"
- `story_theme` (string)
- `hook` (text)
- `video_intent` (enum) — cinematic, food_vlog, travel, event, etc.
- `vibe` (enum)
- `skill_level` (enum)
- `camera_type` (enum)
- `solo_or_group` (enum)
- `time_of_day` (enum)
- `total_duration_seconds` (integer)
- `caption` (text)
- `voiceover_script` (text)
- `edit_notes` (jsonb) — sequence strategy, pacing, sound design, music mood
- `alternate_conditions` (jsonb) — crowded, dark, rainy adaptations
- `is_public` (boolean, default true)
- `average_rating` (decimal)
- `ratings_count` (integer)
- `shoots_count` (integer) — how many users started shoot mode with this plan
- `created_at`, `updated_at`

**Shot** (belongs to Plan, ordered)
- `id` (primary key)
- `plan_id` (foreign key → Plan)
- `position` (integer) — order in sequence
- `shot_name` (string) — "Wide establishing — road and buildings"
- `purpose` (text) — why this shot matters
- `framing` (string) — "Wide shot, landscape, sky in top half"
- `camera_movement` (string) — "Static, hold steady 4 seconds"
- `duration_seconds` (integer)
- `pro_tip` (text)
- `beginner_note` (text)
- `voiceover_line` (text, nullable)

**User**
- `id` (primary key)
- `username` (string)
- `email` (string)
- `skill_level` (enum)
- `camera_type` (enum)
- `plans_generated_count` (integer)
- `shoots_completed_count` (integer)
- `created_at`

**Rating** (belongs to Plan and User)
- `id` (primary key)
- `plan_id` (foreign key → Plan)
- `user_id` (foreign key → User)
- `score` (integer, 1–5)
- `note` (text, nullable)
- `created_at`

### 6.2 Key Indexes

- `locations`: geospatial index on (latitude, longitude) for nearby queries
- `locations`: unique index on `place_id`
- `plans`: index on `location_id` + `average_rating DESC` (location page listing)
- `plans`: index on `video_intent` + `vibe` (filtering)
- `plans`: index on `is_public` (scoping)
- `ratings`: unique index on `plan_id` + `user_id` (one rating per user per plan)

---

## 7. AI Output Schema

Every generated plan must conform to this structure. The Rails backend validates against this schema before persisting.

```json
{
  "title": "Sunset Cinematic Walk",
  "story_theme": "Quiet evening at Fort Kochi",
  "hook": "Fort Kochi feels different when the light starts falling.",
  "total_duration_seconds": 60,
  "shots": [
    {
      "position": 1,
      "shot_name": "Wide establishing — road and buildings",
      "purpose": "Sets the scene. Tells the viewer where the story happens.",
      "framing": "Wide shot, landscape orientation, sky in top half",
      "camera_movement": "Static, hold steady for 4 seconds",
      "duration_seconds": 4,
      "pro_tip": "Include sky in top half for depth. Avoid cutting off buildings.",
      "beginner_note": "This is an establishing shot. Every video needs one.",
      "voiceover_line": "Fort Kochi feels different when the light starts falling."
    }
  ],
  "caption": "Some places do half the storytelling for you.",
  "voiceover_script": "Fort Kochi feels different when the light starts falling. Some evenings, you just walk and watch.",
  "edit_notes": {
    "sequence_strategy": "Start wide, alternate wide and detail, 1-second cuts",
    "pacing": "Slow shots 2 and 6 to 70% speed",
    "sound_design": "Ambient sound first 2 seconds, music bed from shot 3",
    "music_mood": "Lo-fi acoustic, warm, 85–90 BPM"
  },
  "alternate_conditions": {
    "crowded": "Replace walking shots with static frames. Use crowd as texture.",
    "dark": "Lean into silhouettes and artificial light sources.",
    "rainy": "Shoot reflections, wet surfaces, close-up water details."
  }
}
```

---

## 8. Location Intelligence

### 8.1 Location Classification

Every location gets tagged with place types, either from Google Places API categories or from user confirmation. These types drive the AI prompt:

| Location Type | Key Visual Opportunities | Characteristic Shots |
|---|---|---|
| Beach / waterfront | Horizon lines, reflections, golden light, open space | Wide horizon, walking silhouette, water texture, sunset frame |
| Busy market | Texture, color, sound, density | Overhead produce, vendor hands, crowd motion, signage detail |
| Church / temple | Architecture, ceremony, light through windows | Wide interior, lamp close-up, congregation, architectural detail |
| Hill station | Depth, layers, mist, reveal moments | Reveal pan, foreground framing, walking silhouette against sky |
| Cafe / restaurant | Warmth, intimacy, food, window light | Pour shot, macro food, window light portrait, ambient wide |
| Street / neighborhood | Character, signage, movement, local life | Walking POV, wall texture, shop front, passing vehicle motion |
| Fort / monument | Scale, history, texture, geometric patterns | Low-angle architecture, texture close-up, person-for-scale |

### 8.2 Context Enrichment (V1)

Available from day one through APIs and computation:

- **Reverse geocoding** — Google Geocoding API turns lat/lng into place name, city, state
- **Place type** — Google Places API returns categories; combined with user confirmation
- **Golden hour** — calculated from lat/lng + date using solar position algorithm (no API needed, pure computation)
- **Time of day** — auto-detected from device clock, user can override

### 8.3 Context Enrichment (V2)

- Weather API integration (OpenWeather or similar)
- Crowd level estimation from Google Popular Times data
- Indoor/outdoor classification
- Landmark-specific visual profiles (curated database)

---

## 9. Product Modes

### 9.1 — Browse Mode (default on location page)

Scroll through existing plans at a location. Filter by style, skill level, or rating. This is the primary entry point — most users will use an existing plan rather than generate.

### 9.2 — Shoot Mode (primary action mode)

Step-by-step checklist during recording. Minimal text, large tap targets, high contrast. One shot per screen. This is the hero experience.

### 9.3 — Learn Mode (inline toggle)

Any shot card in any plan can be expanded to show "Why this shot?" — a one-line educational explanation. Not a separate mode, but an inline layer on Browse and Shoot modes.

### 9.4 — Script Mode

Focuses on the narrative layer: hook, voiceover, caption, text overlays. Accessible from any plan's detail view.

### 9.5 — Edit Mode

Post-shoot assistant showing clip order, pacing, speed ramps, sound design, text placement. Accessible after completing Shoot Mode.

---

## 10. V1 Scope — What Ships

### Ships in V1

**Location system:**
- GPS auto-detect with reverse geocoding
- Location search with Google Places autocomplete
- Location pages with plan listings
- Browse nearby locations on map
- Golden hour countdown per location
- Place type tagging (auto from Google + user confirmed)

**Plan library:**
- Browse existing plans at any location
- Filter by style, skill level, rating
- Plan detail view with full storyboard
- Community ratings (1–5 stars + optional note)
- Plans are public by default

**Plan generation:**
- AI generation with structured inputs (intent, vibe, skill, camera, solo, time)
- Location-aware prompts (place name, place type, city fed into AI context)
- Structured JSON output validated on backend
- Auto-save to location library on generation

**Shoot mode:**
- Full-screen shot-by-shot checklist
- Progress tracking
- Skip / done per shot

**Edit assist:**
- Clip order, pacing, speed suggestions
- Voiceover script
- Caption and hashtags
- Music mood recommendation

**User system:**
- Sign up / log in (email + password, or Google OAuth)
- Username for plan attribution
- Profile with generated plans and completed shoots

**Platform:** Ruby on Rails monolith, mobile-first responsive web (Hotwire/Turbo), PWA-capable

### Does NOT ship in V1

- Weather API integration
- Crowd level data
- Video recording inside the app
- Video editing inside the app
- Computer vision / camera overlay
- Reference imagery or example clips
- Paid/private plans
- Progress tracking or gamification
- Native mobile apps

### V1 Success Metrics

| Metric | Target | Rationale |
|---|---|---|
| Plan generation success rate | >95% | AI returns valid structured output |
| Time to first plan view | <2 seconds | Existing plans load instantly |
| Time to generate new plan | <5 seconds | AI generation feels fast |
| Locations with ≥1 plan (month 1) | 500+ | Library is growing |
| Plans generated per user per week | ≥2 | Repeat value |
| Existing plan usage rate | >50% of sessions | Users prefer browsing over generating |
| Shoot mode completion rate | >40% | Users follow through |
| D7 retention | >25% | Users return |

---

## 11. Technical Architecture — V1

### Stack

**Ruby on Rails 8** — full-stack monolith

| Layer | Technology |
|---|---|
| Framework | Rails 8 with Hotwire (Turbo + Stimulus) |
| Database | PostgreSQL 16 with PostGIS extension (geospatial queries) |
| Background jobs | Solid Queue (Rails 8 default) |
| Caching | Solid Cache + Russian doll caching on location/plan views |
| Real-time | Turbo Streams (for plan generation progress) |
| AI integration | Anthropic Ruby SDK → Claude API |
| Geocoding | Google Places API + Google Geocoding API |
| Authentication | Devise (email/password + Google OAuth) |
| File storage | Active Storage with S3 (future: plan thumbnails, user uploads) |
| CSS | Tailwind CSS |
| Search | pg_search gem on locations and plans |
| Hosting | Render or Hetzner (single server to start) |
| CDN | Cloudflare |

### Key Rails Architecture Decisions

**Hotwire over React.** The product is primarily server-rendered content (location pages, plan listings, storyboard cards). Hotwire gives mobile-fast interactions without a JavaScript framework. Turbo Frames for partial page updates. Stimulus for client-side behavior (GPS detection, shoot mode state, golden hour countdown).

**PostGIS for geospatial.** Nearby location queries, radius search, map clustering — all handled at the database level. `ST_DWithin` for "locations near me" queries.

**Solid Queue over Redis/Sidekiq.** Rails 8's built-in job queue. AI plan generation runs as a background job with Turbo Stream updates when complete.

**Counter caches everywhere.** `plans_count` on Location, `ratings_count` and `shoots_count` on Plan. Avoids N+1 on listing pages.

### Project Structure

```
app/
├── controllers/
│   ├── locations_controller.rb        # index (nearby/search), show (location page)
│   ├── plans_controller.rb            # show, create (triggers AI generation), index (filtered)
│   ├── shoots_controller.rb           # create (start shoot), update (mark shot done)
│   ├── ratings_controller.rb          # create
│   └── sessions_controller.rb         # auth
├── models/
│   ├── location.rb                    # geocoding, nearby scope, place type logic
│   ├── plan.rb                        # validations, rating calculations, scopes
│   ├── shot.rb                        # ordered within plan, position acts_as_list
│   ├── user.rb                        # devise, associations
│   └── rating.rb                      # belongs_to plan + user, uniqueness
├── services/
│   ├── plan_generator.rb              # orchestrates AI call → parse → persist
│   ├── ai_client.rb                   # Anthropic SDK wrapper, prompt construction
│   ├── location_resolver.rb           # Google Places + Geocoding API integration
│   ├── golden_hour_calculator.rb      # solar position from lat/lng + date
│   └── plan_schema_validator.rb       # validates AI JSON output against schema
├── jobs/
│   └── generate_plan_job.rb           # async plan generation with Turbo Stream callback
├── views/
│   ├── locations/
│   │   ├── index.html.erb             # search + nearby + map
│   │   └── show.html.erb              # THE location page with plan listings
│   ├── plans/
│   │   ├── show.html.erb              # full storyboard view
│   │   ├── _plan_card.html.erb        # card partial for location page listing
│   │   ├── _shot_card.html.erb        # individual shot in storyboard
│   │   └── shoot.html.erb             # guided shoot mode (full screen)
│   └── shared/
│       └── _golden_hour.html.erb      # countdown partial
└── javascript/
    └── controllers/
        ├── geolocation_controller.js  # GPS detection via browser API
        ├── shoot_mode_controller.js   # shot progression, skip, done state
        ├── golden_hour_controller.js  # live countdown timer
        └── map_controller.js          # nearby locations map (Mapbox or Leaflet)
```

### AI Integration — PlanGenerator Service

```ruby
# app/services/plan_generator.rb
class PlanGenerator
  def initialize(location:, params:)
    @location = location
    @params = params  # intent, vibe, skill, camera, solo, time_of_day
  end

  def generate!
    response = ai_client.generate_plan(
      location_name: @location.name,
      place_types: @location.place_types,
      city: @location.city,
      latitude: @location.latitude,
      longitude: @location.longitude,
      golden_hour: GoldenHourCalculator.next_for(@location),
      **@params
    )

    parsed = PlanSchemaValidator.validate!(response)

    Plan.transaction do
      plan = @location.plans.create!(
        user: @params[:user],
        title: parsed["title"],
        story_theme: parsed["story_theme"],
        hook: parsed["hook"],
        # ... all plan attributes from schema
      )

      parsed["shots"].each do |shot_data|
        plan.shots.create!(shot_data.slice(
          "position", "shot_name", "purpose", "framing",
          "camera_movement", "duration_seconds", "pro_tip",
          "beginner_note", "voiceover_line"
        ))
      end

      plan
    end
  end
end
```

### API Flow for Plan Generation

```
User taps "Generate New Plan"
  → POST /locations/:id/plans (with context params)
  → Controller enqueues GeneratePlanJob
  → Turbo Stream shows "Generating your plan..." spinner
  → Job calls PlanGenerator.generate!
  → PlanGenerator → AiClient → Claude API (structured output)
  → Response parsed, validated, saved to DB
  → Job broadcasts Turbo Stream replacing spinner with plan card
  → User sees completed plan in ~3–5 seconds
```

---

## 12. Roadmap

### V1 — Location Library (this document)
Everything in Section 10.

### V2 — Enriched Context
- Weather API integration (plan adjusts for rain, overcast, harsh sun)
- Google Popular Times for crowd level awareness
- Indoor/outdoor auto-classification
- Curated landmark database (top 500 Indian locations with pre-tagged visual profiles)
- Plan thumbnails (AI-generated framing diagrams per shot)

### V3 — Private Plans + Monetization
- Paid tier: private plans, unlimited generations, advanced styles
- Free tier: 3 generations/day, all plans public
- Creator profiles with portfolio of plans + finished reels
- "Pro" badge for high-rated plan creators

### V4 — Smart Camera Companion
- Camera overlay mode: real-time framing suggestions
- "Good frame here" notifications
- "You still need a closing shot" progress awareness
- Shot quality scoring after capture

### V5 — Community + Learning
- Beginner-to-intermediate progression system
- Weekly location challenges ("shoot Fort Kochi this week")
- Before/after: plan vs. finished reel showcase
- Upvote system replacing star ratings
- Trending locations and plans

### V6 — Edit Integration
- Export to CapCut with pre-configured timeline
- Music library integration
- Voiceover recording and placement
- One-tap reel assembly

---

## 13. Design Principles

1. **Location page is the product.** If the location page is good, everything else follows. It must feel like arriving at a place and finding a crew of creators who've already figured out what to shoot here.

2. **Library before generation.** Always show existing plans first. Generation is the fallback when no plan fits, or the user wants something different. This saves AI costs and builds the library flywheel.

3. **Shoot-first interface.** Usable standing outdoors in bright sunlight with one hand. Every screen works at arm's length.

4. **Specificity is the product.** "Take a close-up" is useless. "Close-up of vendor's hands sorting spices, fill the frame, hold 3 seconds" is the product.

5. **Every generation is a gift.** Frame plan generation as contributing to the community, not just consuming AI. "Your plan is now available for other creators at Fort Kochi."

6. **Opinionated by default.** Give users 1 great plan, not 5 mediocre options. Regenerate if they want a different angle.

---

## 14. Key Risks and Mitigations

### Risk 1 — Generic AI output
**Problem:** Every beach plan says "wide shot, close-up, sunset."
**Mitigation:** Location name, city, and place types are injected into the AI prompt. The AI is instructed to reference specific local features. Curated shot template seeds per location archetype that the AI adapts rather than inventing from zero.

### Risk 2 — Thin library at launch
**Problem:** New locations have zero plans. Cold start problem.
**Mitigation:** Seed top 200 Indian tourist locations with 3–5 pre-generated plans each before launch. Target launch creators at popular locations to generate organic plans quickly.

### Risk 3 — Low quality plans polluting the library
**Problem:** Some AI generations will be mediocre. They sit on the location page forever.
**Mitigation:** Rating system surfaces best plans. Plans with <2.0 average after 5+ ratings get deprioritized. V2: community flagging for duplicate or low-quality plans.

### Risk 4 — Too much text on location
**Problem:** Users standing at a beach don't want to read 500 words.
**Mitigation:** Shoot mode shows only shot name, one-line instruction, duration. Full plan available before/after. Progressive disclosure.

### Risk 5 — Google Places API costs
**Problem:** Autocomplete and geocoding calls add up.
**Mitigation:** Cache location lookups aggressively. Once a location is created, it's never re-geocoded. Autocomplete debounced at 300ms. Session tokens for Places API billing optimization.

---

## 15. Competitive Landscape

| Product | What it does | ShotScout's edge |
|---|---|---|
| CapCut / InShot | Video editing | ShotScout is pre-editing — what to shoot, not how to edit |
| ChatGPT / Claude | Generic AI scripts | Not location-indexed, no community library, no shoot mode |
| Film school YouTube | Passive education | ShotScout is active — learn by doing at your location |
| Shot Lister (pro) | Shot list management | Built for film crews. No AI, no community, no mobile creators |
| TikTok templates | Trend-based templates | Not location-aware, not educational, not a shoot plan |

**Unique position:** No product combines location-indexed community plans + AI generation + on-location shoot coaching.

---

## 16. Go-to-Market

### Pre-launch
- Seed 200 Indian tourist locations with 3–5 plans each
- SEO pages: "How to shoot a reel at [location]" for top 100 Indian landmarks
- Each SEO page is a location page with pre-generated plans

### Launch
- Instagram Reels demonstrating the product (before/after: plan → finished reel)
- 10 micro-creators (10K–50K followers) use ShotScout on real trips
- Product Hunt launch
- r/IndiaSocial, r/videography community seeding

### Pricing (V1)
- Free: 3 plan generations per day, browse unlimited, all plans public
- Pro (V3): ₹199/month — unlimited generations, private plans, advanced styles

### First 1,000 users
- Target Indian travel and lifestyle creators via Instagram DM
- "Generate a plan at your favorite place" as the onboarding hook
- Every generation seeds the library for the next user — growth compounds

---

## 17. Success Definition

ShotScout succeeds when a creator searches for any popular Indian location and finds multiple high-quality shoot plans ready to use — and when creators at new locations generate plans that become the starting point for everyone who visits after them.

**Quantitative proxy:** Within 6 months, the top 100 Indian tourist locations each have 10+ community-rated plans, and 50%+ of sessions use an existing plan rather than generating.

---

*End of PRD v2.0*