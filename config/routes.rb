Rails.application.routes.draw do
  get 'user/index'

  # ログイン・ログアウト
  root 'session#login', via: [:get, :post]
  get 'logout' => 'session#logout'

  # 管理ページ ログインが必要
  scope '/admin' do
    # 禁止語句 ルーティング
    get 'ng_word/index'
    # 投稿先 一覧
    get 'media_scaffold/index'
    # 投稿先 編集
    get 'media_scaffold/:id/edit' => 'media_scaffold#edit', as: :media_scaffold_edit, id: /\d+/
    get 'mail/forward'
    # 投稿者の新規追加
    get 'author/new' => 'mail#new', as: :author_new
    # 投稿者 編集 （投稿者のメール設定の編集）
    get 'author/:id/edit' => 'mail#edit', as: :author_edit, id: /\d+/
    # CSVエクスポート
    get 'author/csv_download' => 'mail#csv_download', constraints: {format: :csv}

    # 管理ユーザ
    get 'user/index'

    # AngularJSの画面遷移の為の静的（部分出力）ファイル
    get 'views/:controller_name/:action_name.html' => 'templates#generate', controller_name: /[\d\w]+/, action_name:/[\d\w]+/
  end

  namespace :api, defaults: { format: :json } do
    get 'media_scaffolds/default_media'
    post 'authors/valid_unique'
    post 'authors/import'
    resources :ng_words, :media_scaffolds, :authors, :users, except: [:new, :edit]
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
