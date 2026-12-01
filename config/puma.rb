# Puma configuration (based on the Rails 7.2 template).
#
# Threads: RAILS_MAX_THREADS (default 5, as before). Keep the database pool
# in config/database.yml at least this large.
threads_count = ENV.fetch("RAILS_MAX_THREADS", 5)
threads threads_count, threads_count

# Worker processes: WEB_CONCURRENCY (default 0 = single mode, as before).
# sucker_punch runs jobs in-process, so each worker has its own job threads.
workers Integer(ENV.fetch("WEB_CONCURRENCY", 0))

port ENV.fetch("PORT", 3000)
environment ENV.fetch("RAILS_ENV", "development")

# Allow puma to be restarted by `bin/rails restart` command.
plugin :tmp_restart

# Only use a pidfile when requested.
pidfile ENV["PIDFILE"] if ENV["PIDFILE"]
