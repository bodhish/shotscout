class PlansController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create]

  def show
    @plan = Plan.includes(shots: [], tags: [], user: []).find(params[:id])
    @location = @plan.location
    @shoot_sessions_count = @plan.shoot_sessions.where.not(completed_at: nil).count
  end

  def new
    @location = Location.find(params[:location_id])
    @plan = Plan.new
  end

  def create
    @location = Location.find(params[:location_id])

    # Create a placeholder plan
    @plan = @location.plans.create!(
      user: current_user,
      title: "Generating...",
      skill_level: plan_params[:skill_level] || "beginner",
      camera_types: plan_params[:camera_types] || ["phone"],
      video_intent: plan_params[:video_intent],
      vibe: plan_params[:vibe],
      solo_or_group: plan_params[:solo_or_group],
      time_of_day: plan_params[:time_of_day],
      specific_request: plan_params[:specific_request],
      generation_status: "pending"
    )

    # Enqueue the generation job
    GeneratePlanJob.perform_later(
      @plan.id,
      @location.id,
      plan_params.to_h
    )

    redirect_to plan_path(@plan)
  end

  private

  def plan_params
    params.require(:plan).permit(
      :video_intent, :vibe, :skill_level, :solo_or_group,
      :time_of_day, :specific_request, camera_types: []
    )
  end
end
