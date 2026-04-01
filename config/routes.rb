Rails.application.routes.draw do
  devise_for :users

  root "locations#index"

  resources :locations, only: [:index, :show] do
    post :search, on: :collection
    resources :plans, only: [:new, :create]
  end

  resources :plans, only: [:show] do
    resource :shoot_session, only: [:show, :create, :update]
    resources :ratings, only: [:create]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
