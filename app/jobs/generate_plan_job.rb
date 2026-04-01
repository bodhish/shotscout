class GeneratePlanJob < ApplicationJob
  queue_as :default
  retry_on StandardError, wait: 5.seconds, attempts: 1

  def perform(plan_id, location_id, params)
    location = Location.find(location_id)
    plan = Plan.find(plan_id)

    plan.update!(generation_status: "generating")

    # Broadcast progress steps
    steps = [
      "Studying <strong>#{ERB::Util.html_escape(location.name)}</strong>...",
      "Analyzing light for <strong>#{ERB::Util.html_escape(params['time_of_day']&.humanize || 'your shoot')}</strong>...",
      "Designing shots for your <strong>#{ERB::Util.html_escape(params['video_intent']&.humanize || 'reel')}</strong>...",
      "Writing instructions for <strong>#{Array(params['camera_types']).join(' + ')}</strong>...",
      "Finalizing your storyboard..."
    ]

    steps.each_with_index do |step, i|
      Turbo::StreamsChannel.broadcast_replace_to(
        "plan_generation_#{plan_id}",
        target: "generation_step",
        html: "<span class='text-base text-stone-500'>#{step}</span>"
      )
      sleep 0.8 if i < steps.length - 1
    end

    generator = PlanGenerator.new(
      location: location,
      params: params.symbolize_keys.merge(user: plan.user)
    )

    generated_plan = generator.generate!

    # Copy generated attributes to the placeholder plan
    plan.update!(
      title: generated_plan.title,
      story_theme: generated_plan.story_theme,
      hook: generated_plan.hook,
      total_duration_seconds: generated_plan.total_duration_seconds,
      caption: generated_plan.caption,
      voiceover_script: generated_plan.voiceover_script,
      edit_notes: generated_plan.edit_notes,
      alternate_conditions: generated_plan.alternate_conditions,
      generation_status: "completed"
    )

    # Move shots and tags from generated plan to placeholder
    generated_plan.shots.update_all(plan_id: plan.id)
    plan.tags = generated_plan.tags
    generated_plan.destroy!

    # Broadcast the completed plan card
    Turbo::StreamsChannel.broadcast_replace_to(
      "plan_generation_#{plan_id}",
      target: "plan_generation_area",
      partial: "plans/generation_complete",
      locals: { plan: plan.reload }
    )
  rescue => e
    Rails.logger.error "GeneratePlanJob failed: #{e.message}\n#{e.backtrace&.first(5)&.join("\n")}"
    plan&.update(generation_status: "failed")

    Turbo::StreamsChannel.broadcast_replace_to(
      "plan_generation_#{plan_id}",
      target: "plan_generation_area",
      partial: "plans/generation_error",
      locals: { plan: plan, location: location }
    )
  end
end
