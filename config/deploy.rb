# config valid only for current version of Capistrano
lock '3.5.0'

set :application, 'otomail'
set :repo_url, 'bitbucket:eggplant/otomail.git'

# Default branch is :master
# ask :branch, `git rev-parse --abbrev-ref HEAD`.chomp

# Default deploy_to directory is /var/www/my_app_name
# set :deploy_to, '/var/www/my_app_name'

# Default value for :scm is :git
# set :scm, :git
set :scm, :git
set :git_shallow_clone, 1
set :git_enable_submodules, 1

set :deploy_via, :checkout
# set :deploy_via, :remote_cache
set :branch, 'master'

set :deploy_to, "/home/ec2-user/#{fetch(:application)}"

# Default value for :format is :airbrussh.
# set :format, :airbrussh

# You can configure the Airbrussh format using :format_options.
# These are the defaults.
# set :format_options, command_output: true, log_file: 'log/capistrano.log', color: :auto, truncate: :auto

# Default value for :pty is false
# set :pty, true

# Default value for :linked_files is []
# set :linked_files, fetch(:linked_files, []).push('config/database.yml', 'config/secrets.yml')

# Default value for linked_dirs is []
# set :linked_dirs, fetch(:linked_dirs, []).push('log', 'tmp/pids', 'tmp/cache', 'tmp/sockets', 'public/system')
set :linked_dirs, %w{log tmp/pids tmp/cache tmp/sockets vendor/bundle public/uploads}

set :keep_releases, 5
set :rails_env, 'production'

# Default value for default_env is {}
# set :default_env, { path: "/opt/ruby/bin:$PATH" }

# Default value for keep_releases is 5
# set :keep_releases, 5

SSHKit.config.command_map[:ridgepole] = 'bundle exec ridgepole'
SSHKit.config.command_map[:rake] = 'bundle exec rake'

namespace :deploy do
  desc 'Remote cache clear'
  task :remote_cache_clear do
    on roles(:web) do
      info '---------- git の レポジトリを削除 ----------'
      execute "rm -rf #{repo_path}"
    end
  end

  before :starting, :remote_cache_clear

  desc 'Restart application'
  task :restart do
    on roles(:web), in: :sequence, wait: 5 do
      within current_path do
        info '---------- web 再起動 ----------'
        execute :rake, %w(unicorn:stop unicorn:start)
      end
    end
  end

  after :publishing, :restart

  desc 'Execute migration'
  task :migration do
    on roles(:db), in: :sequence, wait: 5 do
      info '----------migration 開始----------'
      set :ridgepole_database, -> { release_path.join('config/database.yml') }
      set :ridgepole_schemafile, -> { release_path.join('db/schemafile.rb') }
      within release_path do
        options = %w(--apply --enable-mysql-awesome)
        options << "-c #{fetch(:ridgepole_database)}" if fetch(:ridgepole_database)
        options << "-f #{fetch(:ridgepole_schemafile)}" if fetch(:ridgepole_schemafile)
        options << "-E #{fetch(:rails_env)}" if fetch(:rails_env)
        execute :ridgepole, options
      end
    end
  end

  after :updated, :migration

  # 開発環境と rails の環境が異なっていた時に落ちるため念のため binのアップデートを行う
  desc 'Update Bin'
  task :update_bin do
    on roles(:web), in: :sequence, wait: 5 do
      info '----------binのアップデート開始----------'
      within release_path do
        execute "rm -f #{fetch(:release_path)}/bin/*"
        execute :rake, %w(rails:update:bin -a)
        execute :rake, %w(bower:install)
      end
    end
  end

  after :updated, :update_bin

  after :restart, :clear_cache do
    on roles(:web), in: :groups, limit: 3, wait: 10 do
      # Here we can do anything such as:
      # within release_path do
      #   execute :rake, 'cache:clear'
      # end
    end
  end

end
