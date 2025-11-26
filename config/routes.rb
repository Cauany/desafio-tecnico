Rails.application.routes.draw do
  require "sidekiq/web"
  mount Sidekiq::Web => "/sidekiq"

  resources :uploads, only: %i[new create]
  resources :customers, only: :index
  resources :processing_logs, only: :index

  get "up" => "rails/health#show", as: :rails_health_check

  root "uploads#new"
end
