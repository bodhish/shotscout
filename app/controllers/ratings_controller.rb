class RatingsController < ApplicationController
  before_action :authenticate_user!

  def create
    @plan = Plan.find(params[:plan_id])
    @rating = @plan.ratings.find_or_initialize_by(user: current_user)
    @rating.assign_attributes(rating_params)

    if @rating.save
      redirect_to plan_path(@plan), notice: "Thanks! Your rating helps other creators."
    else
      redirect_to plan_path(@plan), alert: @rating.errors.full_messages.first
    end
  end

  private

  def rating_params
    params.require(:rating).permit(:score, :note)
  end
end
