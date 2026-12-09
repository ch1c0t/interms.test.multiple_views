task :bgem do
  sh 'bundle exec bgem'
end

task :build do
  sh 'shards build'
end

task :spec do
  sh 'crystal spec'
end

task :cli do
  sh 'bundle exec rspec'
end

task :acceptance do
  sh 'bundle exec scen'
end

task :default => [:bgem, :build]
