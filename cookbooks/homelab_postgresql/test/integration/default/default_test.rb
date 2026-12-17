# Runs inside the converged container (Test Kitchen + Cinc Auditor).
describe systemd_service('postgresql@18-test') do
  it { should be_enabled }
  it { should be_running }
end

# The packages created no "main" cluster beside it.
describe command('pg_lsclusters -h') do
  its('stdout') { should match(/\A18 +test +5433 +online /) }
  its('stdout.lines.count') { should eq 1 }
end

# No TCP listener at all: only the Unix socket.
describe command('ss -Htlnp') do
  its('stdout') { should_not match(/postgres/) }
end

describe file('/var/run/postgresql/.s.PGSQL.5433') do
  it { should be_socket }
end

# Peer authentication: the OS user is the role, and owns its database.
describe command("runuser -u app -- psql -h /var/run/postgresql -p 5433 -d app -XtAc 'SELECT current_user, pg_catalog.pg_get_userbyid(datdba) FROM pg_database WHERE datname = current_database()'") do
  its('exit_status') { should eq 0 }
  its('stdout') { should eq "app|app\n" }
end

describe command("runuser -u app -- psql -h /var/run/postgresql -p 5433 -d app -XtAc 'SHOW shared_buffers'") do
  its('stdout') { should eq "64MB\n" }
end

# Another OS user cannot claim the role.
describe command("runuser -u nobody -- psql -h /var/run/postgresql -p 5433 -U app -d app -Xc 'SELECT 1'") do
  its('exit_status') { should_not eq 0 }
  its('stderr') { should match(/Peer authentication failed/) }
end

# Three dumps with keep 2: the oldest is removed, and each is restorable.
describe command('for i in 1 2 3; do systemctl start homelab-postgresql-dump-app.service && sleep 1; done; ls /var/backups/app') do
  its('exit_status') { should eq 0 }
  its('stdout.lines.count') { should eq 2 }
  its('stdout') { should_not match(/partial/) }
end

describe command('pg_restore --list "$(ls -1t /var/backups/app/*.dump | head -1)"') do
  its('exit_status') { should eq 0 }
end

describe systemd_service('homelab-postgresql-dump-app.timer') do
  it { should be_enabled }
  it { should be_running }
end
