class PlanGenerator
  class GenerationError < StandardError; end

  def initialize(location:, params:)
    @location = location
    @params = params
  end

  def generate!
    response = ai_client.generate_plan(
      location_name: @location.name,
      place_types: @location.place_types,
      city: @location.city,
      latitude: @location.latitude,
      longitude: @location.longitude,
      video_intent: @params[:video_intent],
      vibe: @params[:vibe],
      skill_level: @params[:skill_level],
      camera_types: @params[:camera_types],
      solo_or_group: @params[:solo_or_group],
      time_of_day: @params[:time_of_day],
      specific_request: @params[:specific_request]
    )

    parsed = PlanSchemaValidator.validate!(response)
    persist!(parsed)
  rescue PlanSchemaValidator::ValidationError => e
    # Retry once with a tighter prompt
    Rails.logger.warn "PlanGenerator: validation failed (#{e.message}), retrying..."
    response = ai_client.generate_plan(
      location_name: @location.name,
      place_types: @location.place_types,
      city: @location.city,
      latitude: @location.latitude,
      longitude: @location.longitude,
      **@params.slice(:video_intent, :vibe, :skill_level, :camera_types, :solo_or_group, :time_of_day, :specific_request)
    )
    parsed = PlanSchemaValidator.validate!(response)
    persist!(parsed)
  end

  private

  def ai_client
    @ai_client ||= AiClient.new
  end

  def persist!(parsed)
    Plan.transaction do
      plan = @location.plans.create!(
        user: @params[:user],
        title: sanitize(parsed["title"]),
        story_theme: sanitize(parsed["story_theme"]),
        hook: sanitize(parsed["hook"]),
        skill_level: @params[:skill_level],
        camera_types: @params[:camera_types],
        video_intent: @params[:video_intent],
        vibe: @params[:vibe],
        solo_or_group: @params[:solo_or_group],
        time_of_day: @params[:time_of_day],
        specific_request: @params[:specific_request],
        total_duration_seconds: parsed["total_duration_seconds"],
        caption: sanitize(parsed["caption"]),
        voiceover_script: sanitize(parsed["voiceover_script"]),
        edit_notes: parsed["edit_notes"] || {},
        alternate_conditions: parsed["alternate_conditions"] || {},
        generation_status: "completed"
      )

      parsed["shots"].each do |shot_data|
        plan.shots.create!(
          position: shot_data["position"],
          shot_name: sanitize(shot_data["shot_name"]),
          purpose: sanitize(shot_data["purpose"]),
          framing: sanitize(shot_data["framing"]),
          camera_movement: sanitize(shot_data["camera_movement"]),
          duration_seconds: shot_data["duration_seconds"],
          pro_tip: sanitize(shot_data["pro_tip"]),
          beginner_note: sanitize(shot_data["beginner_note"]),
          voiceover_line: sanitize(shot_data["voiceover_line"])
        )
      end

      # Process tags
      Array(parsed["tags"]).each do |tag_name|
        tag = Tag.find_or_create_with_category(sanitize(tag_name))
        plan.tags << tag unless plan.tags.include?(tag)
      end

      plan
    end
  end

  def sanitize(text)
    return nil if text.nil?
    ActionController::Base.helpers.sanitize(text.to_s, tags: []).truncate(2000)
  end
end
