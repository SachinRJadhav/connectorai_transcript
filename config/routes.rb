
Rails.application.routes.draw do
  root 'transcriptions#index'
  resources :transcriptions, only: [:index, :create]
  get 'summary/:id', to: 'transcriptions#summary'
end

