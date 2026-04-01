class AiClient
  SYSTEM_PROMPT = <<~PROMPT
    You are ShotScout, an AI video director that creates location-specific shoot plans.

    Your job is to generate a structured shoot plan for a specific real-world location.
    Every shot instruction must be actionable — specific enough that someone standing
    at this location can execute it without interpretation.

    Rules:
    - Reference real features of the location by name (e.g., "Chinese fishing nets" at Fort Kochi, not "local landmarks")
    - Each shot instruction must include: what to frame, how to hold/move the camera, and for how long
    - Tailor instructions to the selected camera types. If mirrorless is selected, include lens and aperture suggestions. If phone, include tap-to-focus and stabilization tips.
    - Match the skill level: beginner plans use static shots and slow pans only. Experienced plans can include focus pulls, tracking shots, and speed ramps.
    - Generate between 4 and 12 shots, with total duration between 30 and 120 seconds.
    - Generate 3-6 relevant tags for the plan (style, subject, technique categories).
    - "Close-up of vendor's hands sorting spices, fill the frame, hold 3 seconds" is good.
    - "Take a close-up" is bad. Be specific.

    Respond with valid JSON matching the schema exactly. No markdown, no explanation, just JSON.
  PROMPT

  def initialize
    @client = OpenAI::Client.new(access_token: Rails.application.credentials.dig(:openai, :api_key) || ENV["OPENAI_API_KEY"])
  end

  def generate_plan(location_name:, place_types:, city:, latitude:, longitude:, video_intent:, vibe:, skill_level:, camera_types:, solo_or_group:, time_of_day:, specific_request: nil)
    user_prompt = build_user_prompt(
      location_name: location_name, place_types: place_types, city: city,
      video_intent: video_intent, vibe: vibe, skill_level: skill_level,
      camera_types: camera_types, solo_or_group: solo_or_group,
      time_of_day: time_of_day, specific_request: specific_request
    )

    response = @client.chat(
      parameters: {
        model: "gpt-4o",
        messages: [
          { role: "system", content: SYSTEM_PROMPT },
          { role: "user", content: user_prompt }
        ],
        response_format: { type: "json_object" },
        temperature: 0.8,
        max_tokens: 3000
      }
    )

    content = response.dig("choices", 0, "message", "content")
    raise "Empty response from OpenAI" if content.blank?

    JSON.parse(content)
  end

  private

  def build_user_prompt(location_name:, place_types:, city:, video_intent:, vibe:, skill_level:, camera_types:, solo_or_group:, time_of_day:, specific_request:)
    prompt = <<~PROMPT
      Create a shoot plan for this location:

      LOCATION: #{sanitize_input(location_name)}
      CITY: #{sanitize_input(city)}
      PLACE TYPES: #{Array(place_types).join(", ")}

      CREATOR CONTEXT:
      - Intent: #{video_intent}
      - Vibe: #{vibe}
      - Skill level: #{skill_level}
      - Camera: #{Array(camera_types).join(", ")}
      - Solo or group: #{solo_or_group}
      - Time of day: #{time_of_day}
    PROMPT

    if specific_request.present?
      prompt += "\nSPECIFIC REQUEST: #{sanitize_input(specific_request.truncate(500))}\n"
    end

    prompt += <<~SCHEMA

      Respond with this exact JSON structure:
      {
        "title": "string (creative, location-specific title)",
        "story_theme": "string (one-line theme)",
        "hook": "string (opening line for the video)",
        "total_duration_seconds": integer (30-120),
        "tags": ["string array, 3-6 tags"],
        "shots": [
          {
            "position": integer (starting from 1),
            "shot_name": "string (descriptive name)",
            "purpose": "string (why this shot matters)",
            "framing": "string (exact framing instruction)",
            "camera_movement": "string (exact movement instruction)",
            "duration_seconds": integer,
            "pro_tip": "string (advanced technique tip)",
            "beginner_note": "string (simplified instruction)",
            "voiceover_line": "string or null"
          }
        ],
        "caption": "string (social media caption)",
        "voiceover_script": "string (full voiceover)",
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
    SCHEMA

    prompt
  end

  def sanitize_input(text)
    ActionController::Base.helpers.sanitize(text.to_s, tags: [])
  end
end
