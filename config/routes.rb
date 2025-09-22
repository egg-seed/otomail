Rails.application.routes.draw do
  get 'user/index'

  root to: 'session#login'
  post '/', to: 'session#login'
  get 'logout' => 'session#logout'

  scope '/admin' do
    get 'ng_word/index'
    get 'media_scaffold/index'
    get 'media_scaffold/:id/edit' => 'media_scaffold#edit', as: :media_scaffold_edit, id: /\d+/
    get 'mail/forward'
    get 'author/new' => 'mail#new', as: :author_new
    get 'author/:id/edit' => 'mail#edit', as: :author_edit, id: /\d+/
    get 'author/csv_download' => 'mail#csv_download', constraints: { format: :csv }
    get 'user/index'
    get 'views/:controller_name/:action_name.html' => 'templates#generate', controller_name: /[\d\w]+/, action_name: /[\d\w]+/
  end

  namespace :api, defaults: { format: :json } do
    get 'media_scaffolds/default_media'
    post 'authors/valid_unique'
    post 'authors/import'
    resources :ng_words, :media_scaffolds, :authors, :users, except: [:new, :edit]
  end
end
