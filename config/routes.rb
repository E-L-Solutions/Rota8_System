Rails.application.routes.draw do
  devise_for :usuarios, controllers: {
    sessions: 'usuarios/sessions'
  }, skip: [:registrations]
  
  root 'dashboard#index'
  
  # Dashboard principal (admin)
  get 'dashboard', to: 'dashboard#index'
  
  # Área do funcionário
  get 'funcionario', to: 'funcionario#dashboard', as: 'funcionario_dashboard'
  
  # Check-ins
  get 'funcionario/checkin', to: 'funcionario#checkin', as: 'funcionario_checkin'
  post 'funcionario/checkin', to: 'funcionario#create_checkin', as: 'funcionario_create_checkin'
  patch 'funcionario/checkin/:id/checkout', to: 'funcionario#checkout', as: 'funcionario_checkout'
  get 'funcionario/meus_checkins', to: 'funcionario#meus_checkins', as: 'funcionario_meus_checkins'

  # Edição e cancelamento de check-ins
  get 'funcionario/checkin/:id/editar', to: 'funcionario#editar_checkin', as: 'funcionario_editar_checkin'
  patch 'funcionario/checkin/:id', to: 'funcionario#atualizar_checkin', as: 'funcionario_atualizar_checkin'
  patch 'funcionario/checkin/:id/cancelar', to: 'funcionario#cancelar_checkin', as: 'funcionario_cancelar_checkin'
  
  # Ocorrências
  get 'funcionario/nova_ocorrencia', to: 'funcionario#nova_ocorrencia', as: 'funcionario_nova_ocorrencia'
  post 'funcionario/nova_ocorrencia', to: 'funcionario#create_ocorrencia', as: 'funcionario_create_ocorrencia'
  get 'funcionario/minhas_ocorrencias', to: 'funcionario#minhas_ocorrencias', as: 'funcionario_minhas_ocorrencias'
  
  # Despesas
  get 'funcionario/nova_despesa', to: 'funcionario#nova_despesa', as: 'funcionario_nova_despesa'
  post 'funcionario/nova_despesa', to: 'funcionario#create_despesa', as: 'funcionario_create_despesa'
  get 'funcionario/minhas_despesas', to: 'funcionario#minhas_despesas', as: 'funcionario_minhas_despesas'

  # Recursos administrativos (apenas admin) - MOVIDO PARA ANTES DO DEVISE
  resources :usuarios
  resources :pontos
  resources :rotas
  resources :mesas
  resources :viagens do
    member do
      get :ocorrencias
    end
  end
  resources :checkins
  resources :despesas
  resources :ocorrencias

  namespace :api do
    namespace :v1 do
      resources :pontos, only: [:index, :show]
      resources :viagens, only: [:index, :show]
    end
  end
  
  get "up" => "rails/health#show", as: :rails_health_check
  
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
