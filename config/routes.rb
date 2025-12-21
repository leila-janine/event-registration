Rails.application.routes.draw do
  devise_for :users, controllers: {
    registrations: 'users/registrations'
  }
  
  # Set root based on authentication status
  root to: "events#index"

  resources :events do
    resources :registrations, except: [:index, :show]
  end

  namespace :admin do
    get 'dashboard', to: 'dashboard#index'
    
    resources :events, only: [:index] do
      collection do
        delete :destroy_multiple
      end
    end
    
    resources :registrations do
      collection do
        delete :destroy_multiple # Changed from bulk_delete to match controller
        get :export
      end
    end
    
    resources :rooms, only: [:index]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end