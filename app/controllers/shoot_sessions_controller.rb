class ShootSessionsController < ApplicationController
  before_action :authenticate_user!

  def create
    @plan = Plan.find(params[:plan_id])

    @session = @plan.shoot_sessions.create!(
      user: current_user,
      started_at: Time.current,
      shot_data: @plan.shots.order(:position).map { |s| { position: s.position, status: "pending" } }
    )

    redirect_to shoot_plan_shoot_session_path(@plan)
  end

  def show
    @plan = Plan.includes(:shots).find(params[:plan_id])
    @session = current_user.shoot_sessions.where(plan: @plan).order(created_at: :desc).first!
    @shots = @plan.shots.order(:position)
  end

  def update
    @plan = Plan.find(params[:plan_id])
    @session = current_user.shoot_sessions.where(plan: @plan).order(created_at: :desc).first!

    if params[:complete]
      @session.update!(
        completed_at: Time.current,
        shots_completed: params[:shots_completed].to_i,
        shots_skipped: params[:shots_skipped].to_i,
        shot_data: params[:shot_data].present? ? JSON.parse(params[:shot_data]) : @session.shot_data
      )
      redirect_to complete_plan_shoot_session_path(@plan)
    elsif params[:result_url].present?
      @session.update!(
        result_url: params[:result_url],
        result_added_at: Time.current
      )
      redirect_to plan_path(@plan), notice: "Reel linked!"
    end
  end

  private

  def shoot_plan_shoot_session_path(plan)
    plan_shoot_session_path(plan)
  end

  def complete_plan_shoot_session_path(plan)
    "#{plan_shoot_session_path(plan)}?view=complete"
  end
end
