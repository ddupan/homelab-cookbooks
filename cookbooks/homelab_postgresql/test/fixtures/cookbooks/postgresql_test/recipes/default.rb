# The owning service: its OS user, a cluster, its database and a daily dump.
user 'app' do
  system true
  shell '/usr/sbin/nologin'
end

homelab_postgresql_cluster 'test' do
  version 18
  port 5433
  settings('shared_buffers' => '64MB', 'max_connections' => 20)
end

homelab_postgresql_database 'app' do
  owner 'app'
  cluster 'test'
  version 18
end

homelab_postgresql_dump 'app' do
  cluster 'test'
  version 18
  dir '/var/backups/app'
  keep 2
end
