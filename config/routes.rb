Rails.application.routes.draw do
  root 'dashboard#index'

  devise_for :usuarios, controllers: {
    sessions: 'usuarios/sessions'
  }

  resources :usuarios
  resources :dashboard, only: [:index]
  resources :points
  resources :trips
  resources :routes

  # ✅ Novos resources adicionados:
  resources :checkins
  resources :despesas
  resources :ocorrencias  # Se renomear o model, ajuste aqui também!
  resources :mesas
end
