Rails.application.routes.draw do
  resources :tickets do
    # replying adds a message to one ticket
    resources :messages, only: :create

    # the status dropdown sends its choice here
    patch :change_status, on: :member
    patch :claim, on: :member
  end

  # the role menu in the navbar sends the picked role (and name) here
  patch "role", to: "roles#update", as: :role
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "tickets#index"
end
