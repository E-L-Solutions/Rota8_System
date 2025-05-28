Rails.application.routes.draw do
  devise_for :usuarios, controllers: {
    sessions: 'usuarios/sessions'
  }
  
  root 'dashboard#index'
  
  get 'dashboard', to: 'dashboard#index'
  
  resources :usuarios
  resources :pontos
  resources :rotas
  resources :viagens
  resources :ocorrencias
  resources :checkins
  resources :despesas
  resources :mesas
  
  # API routes
  namespace :api do
    namespace :v1 do
      resources :pontos, only: [:index, :show]
      resources :viagens, only: [:index, :show]
    end
  end
  
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
  
  # PWA routes
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
