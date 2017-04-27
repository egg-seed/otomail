rails_env = ENV['RAILS_ENV'] || 'development'
def real_path(rails_file)
  File.expand_path(rails_file, Dir.pwd)
end

timeout 30
preload_app true
worker_processes Integer(ENV['WEB_CONCURRENCY'] || 3)

listen real_path("tmp/sockets/unicorn_#{rails_env}.sock")
pid real_path("tmp/pids/unicorn_#{rails_env}.pid")

# use correct Gemfile on restarts
before_exec do |_server|
  ENV['BUNDLE_GEMFILE'] = real_path('Gemfile')
end

before_fork do |server, worker|
  # This allows a new master process to incrementally
  # phase out the old master process with SIGTTOU to avoid a
  # thundering herd (especially in the "preload_app false" case)
  # when doing a transparent upgrade.  The last worker spawned
  # will then kill off the old master process with a SIGQUIT.
  old_pid = "#{server.config[:pid]}.oldbin"
  if File.exists?(old_pid) && server.pid != old_pid
    begin
      sig = (worker.nr + 1) >= server.worker_processes ? :QUIT : :TTOU
      Process.kill(sig, File.read(old_pid).to_i)
    rescue Errno::ENOENT, Errno::ESRCH
      # someone else did our job for us
    end
  end

  sleep(1)

  Signal.trap 'TERM' do
    puts 'Unicorn master intercepting TERM and sending myself QUIT instead'
    # Process.kill 'QUIT', Process.pid
  end

  defined?(ActiveRecord::Base) &&
      ActiveRecord::Base.connection.disconnect!
end

after_fork do |_server, _worker|
  Signal.trap 'TERM' do
    puts 'Unicorn worker intercepting TERM and doing nothing. Wait for master to send QUIT'
  end

  defined?(ActiveRecord::Base) &&
      ActiveRecord::Base.establish_connection
end

after_fork do |_server, _worker|
  ActiveRecord::Base.establish_connection if defined?(ActiveRecord::Base)
end


# ログの出力
stderr_path real_path("log/#{rails_env}_unicorn_error.log")
stdout_path real_path("log/#{rails_env}_unicorn.log")

