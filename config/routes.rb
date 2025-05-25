Rails.application.routes.draw do
  get "usuarios/index"
  get "usuarios/show"
  get "usuarios/new"
  get "usuarios/edit"
  devise_for :usuarios

  resources :usuarios, only: [:index, :show, :edit, :update, :destroy]

  root 'dashboard#index'

  resources :dashboard, only: [:index]
  resources :points
  resources :trips
  resources :routes
  resources :usuarios

end
