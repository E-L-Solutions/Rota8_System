Rails.application.routes.draw do
  devise_for :usuarios, path: '', path_names: {
    sign_in: 'login',
    sign_out: 'logout',
    sign_up: 'register'
  }
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  
  # Root route
  root "dashboard#index"
  
  # Dashboard
  get "dashboard", to: "dashboard#index"
  
  # Resources
  resources :usuarios
  resources :pontos do
    resources :mesas, except: [:index]
  end
  resources :mesas, only: [:index, :show]
  resources :checkins
  resources :despesas
  resources :ocorrencia
  
  # Routes (Rotas)
  resources :routes, controller: 'routes', as: 'routes'
  
  # Trips (Viagens)
  resources :trips, controller: 'trips', as: 'trips'
  
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
  
  # PWA routes
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
