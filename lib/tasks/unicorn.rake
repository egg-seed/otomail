namespace :unicorn do
  ##
  # Tasks
  ##
  desc 'Start unicorn for development env.'
  task(:start) do
    config = Rails.root.join('config', 'unicorn.rb')
    sh "bundle exec unicorn_rails -c #{config} -E #{environment} -D"
  end

  desc 'Stop unicorn'
  task(:stop) { unicorn_signal :QUIT }

  desc 'Restart unicorn with USR2'
  task(:restart) { unicorn_signal :USR2 }

  desc 'Increment number of worker processes'
  task(:increment) { unicorn_signal :TTIN }

  desc 'Decrement number of worker processes'
  task(:decrement) { unicorn_signal :TTOU }

  desc 'Unicorn pstree (depends on pstree command)'
  task(:pstree) do
    sh "pstree '#{unicorn_pid}'"
  end

  def unicorn_signal(signal)
    p 'unicorn_signal------start'

    if unicorn_pid
      p 'unicorn_pid------あり'
      Process.kill signal, unicorn_pid
    elsif signal != :QUIT
      Rake::Task['unicorn:start'].execute()
    end

    p 'unicorn_signal------end'
  end

  def unicorn_pid
    begin
      File.open(Rails.root.join('tmp', 'pids', "unicorn_#{environment}.pid")) do |pid_file|
        pid_file.readline.chomp.to_i
      end
    rescue Errno::ENOENT
      #raise "Unicorn doesn't seem to be running"
      false
    end
  end

  def environment
    ENV['RAILS_ENV'] || 'development'
  end

end
