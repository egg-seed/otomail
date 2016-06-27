Rails.application.routes.draw do
  # ログイン・ログアウト
  root 'session#login', via: [:get, :post]
  get 'logout' => 'session#logout'

  # 管理ページ ログインが必要
  scope '/admin' do
    # 禁止語句 ルーティング
    get 'ng_word/index'
    post 'ng_word/index'
    patch 'ng_word/index'
    # 投稿先
    get 'media_scaffold/index'
    post 'media_scaffold/index'
    patch 'media_scaffold/index'

    get 'mail/forward'
  end

  namespace :api, defaults: { format: :json } do
    resources :ng_words, :media_scaffolds, :authors, except: [:show, :new, :edit]
  end

  # The priority is based upon order of creation: first created -> highest priority.
  # See how all your routes lay out with "rake routes".

  # You can have the root of your site routed with "root"
  # root 'welcome#index'

  # Example of regular route:
  #   get 'products/:id' => 'catalog#view'

  # Example of named route that can be invoked with purchase_url(id: product.id)
  #   get 'products/:id/purchase' => 'catalog#purchase', as: :purchase

  # Example resource route (maps HTTP verbs to controller actions automatically):
  #   resources :products

  # Example resource route with options:
  #   resources :products do
  #     member do
  #       get 'short'
  #       post 'toggle'
  #     end
  #
  #     collection do
  #       get 'sold'
  #     end
  #   end

  # Example resource route with sub-resources:
  #   resources :products do
  #     resources :comments, :sales
  #     resource :seller
  #   end

  # Example resource route with more complex sub-resources:
  #   resources :products do
  #     resources :comments
  #     resources :sales do
  #       get 'recent', on: :collection
  #     end
  #   end

  # Example resource route with concerns:
  #   concern :toggleable do
  #     post 'toggle'
  #   end
  #   resources :posts, concerns: :toggleable
  #   resources :photos, concerns: :toggleable

  # Example resource route within a namespace:
  #   namespace :admin do
  #     # Directs /admin/products/* to Admin::ProductsController
  #     # (app/controllers/admin/products_controller.rb)
  #     resources :products
  #   end
end
