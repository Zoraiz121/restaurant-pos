Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  get "register", to: "restaurant_registrations#new",
                as: :new_restaurant_registration

  post "register", to: "restaurant_registrations#create",
                 as: :restaurant_registration

  devise_for :users

  get "dashboard", to: "dashboard#index", as: :dashboard

  authenticated :user do
    root "dashboard#index", as: :authenticated_root
  end

  root "restaurant_registrations#new"

  # Defines the root path route ("/")
  # root "posts#index"

  resources :staff, only: [ :index, :new, :create, :edit, :update ] do
    member do
      patch :deactivate
      patch :reactivate
    end
  end
  resources :menu_categories do
    resources :menu_items
  end

  resources :orders, only: [ :index, :show, :new, :create ] do
    patch :update_status, on: :member

    resources :payments, only: [ :create ]
  end

  resources :reports, only: :index
end
