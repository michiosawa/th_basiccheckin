Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
  root "page#main"
  get "/workers", to: "page#workers", as: :workers
  get "workers/:id", to: "page#worker", as: :worker
  post "workers/:id", to: "page#start_workday", as: :start_workday
  patch "workers/:id", to: "page#end_workday", as: :end_workday
  delete "workers/:id", to: "page#delete_workday", as: :delete_workday
  # admin routes
  get "/admin", to: "admin#admin", as: :admin
  # admin workers routes
  get "/admin/workers", to: "admin#admin_workers", as: :admin_workers
  get "/admin/workers/new", to: "admin#new_worker", as: :new_admin_worker
  post "/admin/workers", to: "admin#create_worker", as: :create_admin_worker
  get "/admin/workers/:id", to: "admin#show_worker", as: :admin_worker
  get "/admin/workers/:id/edit", to: "admin#edit_worker", as: :edit_admin_worker
  patch "/admin/workers/:id", to: "admin#update_worker", as: :update_admin_worker
  delete "/admin/workers/:id", to: "admin#destroy_worker", as: :destroy_admin_worker
  # admin workdays routes
  get "/admin/workday", to: "admin#admin_workday", as: :admin_workday

  get "/admin/workdays/new/:id", to: "admin#new_workday", as: :new_admin_workday
  post "/admin/workdays/:id", to: "admin#create_workday", as: :create_admin_workday
  get "/admin/workdays/:id/edit", to: "admin#edit_workday", as: :edit_admin_workday
  patch "/admin/workdays/:id", to: "admin#update_workday", as: :update_admin_workday
  delete "/admin/workdays/:id", to: "admin#destroy_workday", as: :destroy_admin_workday
end
