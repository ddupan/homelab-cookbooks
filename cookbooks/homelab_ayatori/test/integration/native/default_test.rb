# The native control plane serves its API with the deployed certificate, having reached its
# PostgreSQL over the Unix socket as the host user ayatori (peer: no password anywhere).

describe user('ayatori') do
  it { should exist }
  its('shell') { should eq '/usr/sbin/nologin' }
end

describe command('pg_lsclusters --no-header') do
  its('stdout') { should match(/^18\s+ayatori\s+5432\s+online/) }
end

describe command('ss -Hltn') do
  its('stdout') { should_not match(/:5432\b/) }
  its('stdout') { should match(/127\.0\.0\.1:8443\b/) }
end

# Migrations ran as the role ayatori, in the database it owns.
describe command(%q(runuser -u ayatori -- psql --cluster 18/ayatori -XtA -d ayatori -c "SELECT count(*) > 0 FROM pg_tables WHERE tableowner = 'ayatori'")) do
  its('stdout.strip') { should eq 't' }
end

# The discovery document is anonymous and carries the CA clients pin.
discovery = command('curl -sf --cacert /etc/ayatori-native/tls/ca.crt --resolve ayatori-native.test:8443:127.0.0.1 ' \
                    'https://ayatori-native.test:8443/v1/discovery')
describe discovery do
  its('exit_status') { should eq 0 }
  its('stdout') { should include 'ayatori-kitchen' }
  its('stdout') { should include 'https://sso.ddupan.top' }
end

describe command('curl -sf http://127.0.0.1:8090/metrics') do
  its('stdout') { should include 'ayatori_authz_projection_lag_revisions' }
end

# Anything else needs a token.
describe command('curl -s -o /dev/null -w "%{http_code}" --cacert /etc/ayatori-native/tls/ca.crt ' \
                 '--resolve ayatori-native.test:8443:127.0.0.1 https://ayatori-native.test:8443/v1/projects') do
  its('stdout') { should eq '401' }
end

describe file('/run/ayatori-native') do
  it { should be_directory }
  its('group') { should eq 'ayatori' }
  its('mode') { should cmp '0750' }
end

describe file('/etc/ayatori-native/credentials.json') do
  its('content') { should include '"bao_role": "kitchen"' }
  its('content') { should include '"secrets": []' }
end

%w(ayatori-native-credentials.timer homelab-postgresql-dump-ayatori.timer).each do |timer|
  describe systemd_service(timer) do
    it { should be_enabled }
  end
end

describe file('/etc/containers/systemd/ayatori-native.container') do
  its('content') { should match(/^After=.*ayatori-native-credentials\.service postgresql@18-ayatori\.service$/) }
  its('content') { should_not include 'password' }
end
