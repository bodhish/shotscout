# ShotScout V1 — Design Specification

**Date:** 2026-03-30
**Status:** Approved
**Scope:** V1 MVP — core loop only

---

## 1. What We're Building

ShotScout is a location-indexed community library of AI-generated shoot plans. Pick a real place, see what other creators have shot there, or generate a new plan. Every generation is public and grows the library for the next creator.

**Core loop:** Search location → browse existing plans → use one OR generate a new plan → shoot using guided mode → rate → library grows.

**One-line pitch:** Pick a place. Get the shot list. Shoot a great reel.

---

## 2. Stack

| Layer | Technology |
|---|---|
| Framework | Rails 8 with Hotwire (Turbo + Stimulus) |
| Database | PostgreSQL 16 + PostGIS |
| Background jobs | Solid Queue |
| Caching | Solid Cache |
| Real-time | Turbo Streams (plan generation progress) |
| AI | OpenAI API (gpt-4o, structured JSON output) via ruby-openai gem |
| Geocoding | Google Places API + Google Geocoding API |
| Auth | Devise (email/password only in V1) |
| CSS | Tailwind CSS |
| JS | Importmaps (no build pipeline) |
| Search | pg_search on locations and plans |
| Hosting | DigitalOcean Apps Platform |
| Database hosting | DigitalOcean Managed PostgreSQL |

**Key architecture decisions:**

- **Hotwire over React.** Server-rendered content with Turbo Frames for partial updates and Stimulus for client-side behavior (shoot mode state, form interactions). No JS framework.
- **PostGIS for geospatial.** `ST_DWithin` for future nearby queries. Overkill for V1 (6 locations) but correct foundation.
- **Solid Queue over Sidekiq.** No Redis dependency. Queue backed by same Postgres. Plan generation runs as async job.
- **No separate worker process.** Solid Queue runs in-process with Puma for V1. Split when needed.
- **OpenAI over Anthropic.** The PRD originally specified Anthropic Ruby SDK / Claude API. During design review, we switched to OpenAI (gpt-4o via ruby-openai gem) for its mature Ruby ecosystem and solid structured output support. This is a deliberate deviation.
- **Email/password only.** The PRD listed Google OAuth as V1 scope. We cut it to reduce launch scope. Devise email/password is sufficient for initial users. OAuth is a fast follow.

---

## 3. Data Model

### 3.1 Tables

**users**

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| username | string | unique, for plan attribution |
| email | string | unique, Devise |
| encrypted_password | string | Devise |
| skill_level | string | beginner, intermediate, experienced |
| camera_types | text[] | Postgres array, multi-select |
| plans_generated_count | integer | counter cache |
| shoots_completed_count | integer | counter cache |
| created_at | datetime | |
| updated_at | datetime | |

**locations**

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| name | string | "Fort Kochi Beach Road" |
| place_id | string | Google Places ID, unique index |
| latitude | decimal | |
| longitude | decimal | |
| city | string | |
| state | string | |
| country | string | |
| place_types | text[] | Postgres array: ["beach", "waterfront", "heritage"] |
| plans_count | integer | counter cache |
| created_at | datetime | |
| updated_at | datetime | |

**plans**

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| location_id | bigint FK | → locations |
| user_id | bigint FK | → users, nullable for anonymous |
| forked_from_id | bigint FK | → plans, nullable. No UI in V1, schema future-proofing |
| title | string | "Sunset Cinematic Walk" |
| story_theme | string | |
| hook | text | opening line/concept |
| skill_level | string | beginner, intermediate, experienced |
| camera_types | text[] | multi-select, same as user but per-plan |
| video_intent | string | cinematic_reel, travel_memory, food_vlog, event, wedding, talking_head, youtube_short, practice |
| vibe | string | cinematic, raw, energetic, moody, warm, documentary |
| solo_or_group | string | solo, one_person, group |
| time_of_day | string | dawn, morning, midday, afternoon, golden_hour, sunset, blue_hour, night |
| specific_request | text | nullable, free-text "anything specific?" input |
| total_duration_seconds | integer | |
| caption | text | suggested social caption |
| voiceover_script | text | |
| edit_notes | jsonb | {sequence_strategy, pacing, sound_design, music_mood} |
| alternate_conditions | jsonb | {crowded, dark, rainy} |
| is_public | boolean | default true |
| average_rating | decimal | cached |
| ratings_count | integer | counter cache |
| shoots_count | integer | counter cache |
| created_at | datetime | |
| updated_at | datetime | |

**shots** (belongs to plan, ordered)

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| plan_id | bigint FK | → plans |
| position | integer | order in sequence |
| shot_name | string | "Wide establishing — road and buildings" |
| purpose | text | why this shot matters |
| framing | string | "Wide shot, landscape, sky in top half" |
| camera_movement | string | "Static, hold steady 4 seconds" |
| duration_seconds | integer | |
| pro_tip | text | |
| beginner_note | text | |
| voiceover_line | text | nullable |

**tags**

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| name | string | unique, lowercase |
| category | string | style, subject, technique, duration, difficulty |
| created_at | datetime | |

**plan_tags** (join table)

| Column | Type | Notes |
|---|---|---|
| plan_id | bigint FK | → plans |
| tag_id | bigint FK | → tags |

Composite unique index on (plan_id, tag_id).

**ratings**

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| plan_id | bigint FK | → plans |
| user_id | bigint FK | → users |
| score | integer | 1-5 |
| note | text | nullable, one-line review |
| created_at | datetime | |

Unique index on (plan_id, user_id). One rating per user per plan.

**shoots** (tracks guided mode usage)

| Column | Type | Notes |
|---|---|---|
| id | bigint PK | |
| plan_id | bigint FK | → plans |
| user_id | bigint FK | → users |
| started_at | datetime | |
| completed_at | datetime | nullable, null if abandoned |
| shots_completed | integer | |
| shots_skipped | integer | |
| shot_data | jsonb | [{position: 1, status: "done"}, {position: 2, status: "skipped"}] |
| result_url | string | nullable, link to finished reel (Instagram, YouTube, etc.) |
| result_added_at | datetime | nullable |

### 3.2 Key Indexes

- `locations`: unique on `place_id`
- `locations`: geospatial on `(latitude, longitude)` via PostGIS
- `plans`: `(location_id, average_rating DESC)` for location page listing
- `plans`: `(is_public)` for scoping
- `ratings`: unique on `(plan_id, user_id)`
- `tags`: unique on `(name)`
- `plan_tags`: unique on `(plan_id, tag_id)`
- `shoots`: index on `(plan_id)` for "N creators shot this plan" queries
- `shoots`: index on `(user_id)` for user profile shoot history

---

## 4. Core Screens

Five screens. Mobile-first, outdoor-usable.

### 4.1 Home / Search

- Search bar with Google Places autocomplete (debounced 300ms)
- Below search: list of seeded locations with plan counts
- No map, no GPS in V1
- Clicking a location goes to its location page

### 4.2 Location Page

The most important screen. When a user lands on a location:

- Location name, city, state
- Place type tags (pills)
- Plan count
- List of existing plans sorted by average_rating DESC, showing:
  - Title, creator username, tags, shot count, rating
- "Generate New Plan" button at bottom
- If no plans exist: empty state encouraging generation

### 4.3 Generate Form

Tapping "Generate New Plan" on a location page opens the form:

- **What are you shooting?** Pill selector (cinematic reel, travel memory, food vlog, event, wedding, talking head, youtube short, practice)
- **Vibe** Pill selector (cinematic, raw, energetic, moody, warm, documentary)
- **Camera** Multi-select pills (phone, phone + gimbal, mirrorless, action cam)
- **Skill level** Pill selector (beginner, intermediate, experienced)
- **Solo or with subject** Pill selector (solo, with one person, with group)
- **Time of day** Auto-detected from device clock, user can override. Pills (dawn, morning, midday, afternoon, golden hour, sunset, blue hour, night)
- **Anything specific?** Optional free-text field. "Anything specific you want to capture?" Injected into AI prompt for relevance.
- **Generate Plan** button

On submit: enqueue GeneratePlanJob, show Turbo Stream spinner, replace with plan card on completion.

### 4.4 Plan Detail / Storyboard

Full plan view:

- Title, creator, shot count, total duration
- Tags as pills
- Hook quote (italic, accent border)
- Numbered shot list, each showing:
  - Position number
  - Shot name
  - Camera movement + duration
  - Purpose (collapsed by default, expandable)
- Edit notes section (sequence strategy, pacing, sound design, music mood) displayed as simple text block
- Alternate conditions (crowded/dark/rainy) as collapsible section
- "Start Shooting" CTA button
- Completed shoots section: "N creators shot this plan" with result links if available

### 4.5 Shoot Mode

Full-screen, one shot at a time:

- Black background, high contrast (outdoor sunlight usable)
- Progress bar at top (shot N of M)
- Shot name in large uppercase text
- One-line instruction (framing + movement)
- Duration
- "Why this shot?" expandable (shows purpose + pro_tip or beginner_note based on user skill level)
- Skip button (secondary) and Done button (primary, large)
- On completion: summary screen with shots_completed / shots_skipped, prompt to rate the plan
- After rating: option to add result URL ("Link your finished reel")

---

## 5. AI Plan Generation

### 5.1 Service Architecture

```
POST /locations/:id/plans (with form params)
  → PlansController#create
  → Enqueue GeneratePlanJob
  → Turbo Stream: show spinner
  → GeneratePlanJob#perform
    → PlanGenerator.new(location:, params:).generate!
      → Build prompt (location context + user inputs)
      → OpenAI API call (gpt-4o, response_format: json_schema)
      → PlanSchemaValidator.validate!(response)
      → Plan.transaction { create plan + shots + tags }
    → Broadcast Turbo Stream: replace spinner with plan card
```

### 5.2 Prompt Strategy

The system prompt instructs the AI to:

1. **Reference location-specific features.** The place name, city, and place types are injected. The AI must reference real features of that type of location (e.g., Chinese fishing nets at Fort Kochi, not generic "beach features").
2. **Write actionable shot instructions.** Each shot must be specific enough to execute standing at the location. "Close-up of vendor's hands sorting spices, fill the frame, hold 3 seconds" not "take a close-up."
3. **Tailor to camera type.** If multiple cameras selected, each shot gets per-camera notes where relevant (focus technique, stabilization, lens suggestions for mirrorless).
4. **Match skill level.** Beginner plans use simpler movements (static, slow pan). Experienced plans include focus pulls, tracking shots, speed ramps.
5. **Incorporate the free-text field.** If the user specified something specific ("Chinese fishing nets at sunset"), the plan centers on that.

### 5.3 Structured Output Schema

```json
{
  "title": "string",
  "story_theme": "string",
  "hook": "string",
  "total_duration_seconds": "integer (30-120)",
  "tags": ["string"],
  "shots": [
    {
      "position": "integer",
      "shot_name": "string",
      "purpose": "string",
      "framing": "string",
      "camera_movement": "string",
      "duration_seconds": "integer",
      "pro_tip": "string",
      "beginner_note": "string",
      "voiceover_line": "string|null"
    }
  ],
  "caption": "string",
  "voiceover_script": "string",
  "edit_notes": {
    "sequence_strategy": "string",
    "pacing": "string",
    "sound_design": "string",
    "music_mood": "string"
  },
  "alternate_conditions": {
    "crowded": "string",
    "dark": "string",
    "rainy": "string"
  }
}
```

### 5.4 Validation

`PlanSchemaValidator` checks:
- All required fields present and non-empty
- Shot count between 4-12
- Total duration between 30-120 seconds
- Each shot has non-empty shot_name, framing, camera_movement
- Tags array is non-empty

On validation failure: retry once with a tighter prompt. On second failure: return error to user, log the failure.

**Error UX:** On generation failure, the Turbo Stream replaces the spinner with an error card: "Something went wrong generating your plan. This is rare." with a "Try Again" button that re-submits the same form params. The error card also shows a "Go Back" link to the location page. Failed generations are logged to Rails logger with the raw API response for debugging.

### 5.5 Tag Processing

On successful generation:
- For each tag string in the AI response, find_or_create a Tag record
- Category is inferred from the tag name using a mapping (e.g., "cinematic" → style, "food" → subject, "timelapse" → technique, "beginner-friendly" → difficulty)
- Unknown tags default to category "style"
- Create plan_tag join records

**Initial category mapping:**

| Category | Tags |
|---|---|
| style | cinematic, documentary, vlog, raw, moody, energetic, warm, dramatic, minimal |
| subject | food, architecture, people, nature, street, ceremony, heritage, water, wildlife |
| technique | timelapse, slow-mo, tracking, handheld, static, aerial, panning, dolly, rack-focus |
| duration | 15s, 30s, 60s, 90s |
| difficulty | beginner-friendly, intermediate, advanced |

Tags not in this mapping default to "style". The mapping grows as the AI generates new tags.

---

## 6. Seed Data

Rake task: `rails seed:plans`

### 6.1 Seed Locations

**Kochi (3):**
1. Fort Kochi Beach Road — beach, waterfront, heritage
2. Mattancherry / Jew Town — market, heritage, street
3. Marine Drive Kochi — waterfront, promenade, urban

**Kottayam (3):**
1. Kumarakom Backwaters — waterfront, nature, boat
2. Thirunakkara Mahadeva Temple — temple, heritage, ceremony
3. Illikkal Kallu — hill, nature, trekking

### 6.2 Seed Plans

3 plans per location (18 total), generated via the same PlanGenerator service:
1. Cinematic style, experienced skill level
2. Vlog style, intermediate skill level
3. Beginner-friendly, phone only

Each seeded plan gets a system user attribution ("@shotscout").

---

## 7. Project Structure

```
app/
├── controllers/
│   ├── locations_controller.rb      # index (search), show (location page)
│   ├── plans_controller.rb          # show (storyboard), create (triggers generation)
│   ├── shoots_controller.rb         # create (start), update (shot done/skip), complete
│   ├── ratings_controller.rb        # create
│   └── registrations_controller.rb  # Devise customization
├── models/
│   ├── user.rb
│   ├── location.rb                  # geocoding scopes, place type logic
│   ├── plan.rb                      # validations, rating calc, tag associations
│   ├── shot.rb                      # acts_as_list on position within plan
│   ├── tag.rb
│   ├── plan_tag.rb
│   ├── rating.rb                    # uniqueness, counter cache update
│   └── shoot.rb                     # completion tracking, shot_data jsonb
├── services/
│   ├── plan_generator.rb            # orchestrates: prompt → API → validate → persist
│   ├── ai_client.rb                 # OpenAI SDK wrapper, prompt construction
│   ├── location_resolver.rb         # Google Places + Geocoding integration
│   └── plan_schema_validator.rb     # validates AI JSON against schema
├── jobs/
│   └── generate_plan_job.rb         # async generation with Turbo Stream broadcast
├── views/
│   ├── locations/
│   │   ├── index.html.erb           # search + seeded locations list
│   │   └── show.html.erb            # location page with plan listings
│   ├── plans/
│   │   ├── show.html.erb            # storyboard view
│   │   ├── _plan_card.html.erb      # card for location page listing
│   │   ├── _shot_card.html.erb      # shot in storyboard
│   │   └── shoot.html.erb           # guided shoot mode
│   ├── shoots/
│   │   └── complete.html.erb        # post-shoot summary + rate + add result URL
│   ├── ratings/
│   │   └── _form.html.erb           # inline rating form
│   └── shared/
│       └── _tag_pills.html.erb      # reusable tag display
└── javascript/
    └── controllers/
        ├── search_controller.js     # Google Places autocomplete
        ├── shoot_mode_controller.js # shot progression, skip, done, timer
        ├── pill_select_controller.js# pill-style form inputs (single + multi)
        └── plan_form_controller.js  # generate form submission + spinner
```

---

## 8. V1 Scope — Explicit Boundaries

### Ships

- Location search (Google Places autocomplete)
- Location pages with plan listings sorted by rating
- Plan generation (OpenAI, structured output, all context inputs + free text)
- Plan detail / storyboard view
- Shoot mode (full-screen, shot-by-shot, per-shot tracking)
- Post-shoot: result URL submission
- Completed shoots displayed on plan detail page
- Ratings (1-5 stars + optional note)
- Tags (flexible, AI-generated, category-grouped, filterable)
- User auth (Devise, email/password)
- Seed data (6 locations, 18 plans)
- Mobile-first responsive design (Tailwind)

### Does NOT Ship (with rationale)

These features are in the PRD but deliberately cut from V1 to ship the tightest core loop:

- **GPS auto-detect** — search gets you there. Small feature, add in V1.1.
- **Map view / browse nearby** — significant frontend work (Mapbox/Leaflet), and with only 6 seeded locations there's nothing to browse. Add when the library has 50+ locations.
- **Golden hour countdown** — pure computation polish. Not needed for core loop.
- **Edit assist UI** — edit_notes displayed as text in the plan view, but no dedicated Edit Mode screen. This is a separate product surface, not core to shoot planning.
- **Google OAuth** — email/password is sufficient for launch. OAuth is a fast follow.
- **Plan forking UI** — schema supports it via `forked_from_id` (nullable, no validation), but no UI in V1.
- **Weather API** — V2 enrichment.
- **Crowd level data** — V2 enrichment.
- **Video recording or editing** — out of product scope entirely.
- **Native mobile apps** — PWA-capable responsive web first.
- **Private plans or paid tier** — V3 monetization.
- **Rate limiting on generation** — the PRD mentions 3 generations/day for free tier. Deferred to V1.1 when we have enough users to warrant it. No abuse risk with 6 locations.

---

## 9. External API Usage

### Google Places API
- Autocomplete: called on search input (debounced 300ms, session tokens for billing)
- Place Details: called once per new location to get place_id, lat/lng, types
- Cached aggressively: once a location exists, never re-fetched

### Google Geocoding API
- Reverse geocode: city, state, country from lat/lng on location creation
- One call per new location, result cached in location record

### OpenAI API
- Model: gpt-4o
- One call per plan generation
- Structured output (response_format with json_schema)
- Estimated cost: $0.01-0.03 per generation

---

## 10. Success Criteria

| Metric | Target |
|---|---|
| Plan generation success rate | >95% valid structured output |
| Time to generate new plan | <5 seconds |
| Existing plan page load | <2 seconds |
| Shoot mode completion rate | >40% of started shoots |
| Seed locations with plans at launch | 6 locations, 18 plans |
