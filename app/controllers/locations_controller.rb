class LocationsController < ApplicationController
  def index
    @locations = if params[:query].present?
      Location.search_by_name(params[:query])
    else
      Location.with_plans.grouped_by_city
    end

    @locations_by_city = @locations.group_by(&:city)
  end

  def show
    @location = Location.find(params[:id])
    @plans = @location.plans
      .completed
      .publicly_visible
      .by_rating
      .includes(:tags, :user)
  end

  def search
    @locations = if params[:query].present?
      Location.search_by_name(params[:query]).limit(10)
    else
      Location.with_plans.grouped_by_city.limit(20)
    end

    render partial: "search_results", locals: { locations: @locations }
  end
end
