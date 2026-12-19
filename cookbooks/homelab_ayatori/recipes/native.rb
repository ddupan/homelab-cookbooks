# Ayatori native control plane (Ayatori ADR-0029 PoC, ddupan/ayatori#111): one podman quadlet beside k0s,
# its own PostgreSQL on this node, and its credentials from Bao with the node's SPIFFE ID.
#
# PostgreSQL listens only on its Unix socket with peer authentication: the container runs as the host
# user ayatori, which is also its role, so there is no database password. The same user is the control
# plane's SPIRE workload (unix:user:ayatori), which it needs to read the JWT bundle that verifies agents.
ay = node['homelab_ayatori']
nat = ay['native']
%w(image hostname audience oidc_issuer spiffe_trust_domain vip_pool bao_role pki_role).each do |key|
  raise "homelab_ayatori.native.#{key} must be set by the node policy" if nat[key].nil?
end
dns = nat['dns'].to_h
unless dns.empty? || (dns['url'].to_s.match?(%r{\Ahttps?://}) && dns['zone'].to_s.match?(/\A[a-z0-9.-]+[a-z0-9]\z/))
  raise 'homelab_ayatori.native.dns must be {url: http(s)://..., zone: <dns name>}'
end

api = ay['api_address'] || node['ipaddress']
pg_version = nat['postgresql_version']
run_as = 'ayatori'
config_dir = '/etc/ayatori-native'
tls_dir = "#{config_dir}/tls"
# tmpfs: secrets are read again from Bao after a reboot (the container wants the credentials unit).
# Created at boot even without secrets: podman refuses a volume whose source is missing.
secrets_dir = '/run/ayatori-native'
powerdns_key = "#{secrets_dir}/powerdns-api-key"

package %w(podman openssl python3)

user run_as do
  system true
  shell '/usr/sbin/nologin'
  home '/nonexistent'
  manage_home false
end

# --- PostgreSQL -------------------------------------------------------------------------

homelab_postgresql_cluster 'ayatori' do
  version pg_version
  settings('shared_buffers' => '128MB', 'max_connections' => 50)
end

homelab_postgresql_database run_as do
  owner run_as
  cluster 'ayatori'
  version pg_version
end

homelab_postgresql_dump run_as do
  cluster 'ayatori'
  version pg_version
  dir "#{ay['backup']['dir']}/native"
  keep ay['backup']['keep']
end

# --- credentials ------------------------------------------------------------------------

directory config_dir do
  mode '0755'
end

directory tls_dir do
  group run_as
  mode '0750'
end

file '/etc/tmpfiles.d/ayatori-native.conf' do
  content "d #{secrets_dir} 0750 root #{run_as} -\n"
  notifies :run, 'execute[systemd-tmpfiles --create /etc/tmpfiles.d/ayatori-native.conf]', :immediately
end

execute 'systemd-tmpfiles --create /etc/tmpfiles.d/ayatori-native.conf' do
  action :nothing
end

cookbook_file '/usr/local/sbin/ayatori-native-credentials' do
  source 'ayatori-native-credentials'
  mode '0755'
end

secrets = []
unless dns.empty?
  secrets << { 'path' => "kv/data/#{nat['dns_api_key']['path']}", 'field' => nat['dns_api_key']['property'],
               'file' => powerdns_key }
end

file "#{config_dir}/credentials.json" do
  content(JSON.pretty_generate(
    'bao' => ay['openbao_address'], 'bao_role' => nat['bao_role'], 'pki_role' => nat['pki_role'],
    'hostname' => nat['hostname'], 'tls_dir' => tls_dir, 'group' => run_as,
    # 60 days, renewed with 30 left (the PKI role's ttl).
    'ttl' => '1440h', 'renew_before_seconds' => 30 * 86_400,
    'secrets' => secrets, 'restart' => 'ayatori-native.service'
  ) + "\n")
  mode '0644'
end

systemd_unit 'ayatori-native-credentials.service' do
  content <<~UNIT
    [Unit]
    Description=Ayatori native 控制面的证书与密钥（Bao，SPIFFE）
    After=network-online.target spire-agent.service
    Wants=network-online.target

    [Service]
    Type=oneshot
    UMask=0077
    ExecStart=/usr/local/sbin/ayatori-native-credentials
    TimeoutStartSec=5min
  UNIT
  action :create
end

systemd_unit 'ayatori-native-credentials.timer' do
  content <<~UNIT
    [Unit]
    Description=每日检查 Ayatori native 控制面的证书并刷新密钥

    [Timer]
    OnCalendar=daily
    RandomizedDelaySec=1h
    Persistent=true

    [Install]
    WantedBy=timers.target
  UNIT
  action %i(create enable start)
end

# First issuance, so the first converge leaves the control plane able to start. A oneshot:
# systemctl start returns when it has finished.
prepared = %w(tls.crt tls.key ca.crt).map { |f| "#{tls_dir}/#{f}" } + secrets.map { |s| s['file'] }
service 'ayatori-native-credentials' do
  action :start
  not_if { prepared.all? { |f| ::File.exist?(f) } }
end

# --- control plane ----------------------------------------------------------------------

spiffe_sockets = '/run/spire/agent-sockets'
dns_args = if dns.empty?
             []
           else
             ["--loadbalancer-dns-zone=#{dns['zone']}", "--powerdns-url=#{dns['url']}",
              '--powerdns-api-key-file=/secrets/powerdns-api-key']
           end

homelab_ayatori_container 'ayatori-native' do
  image nat['image']
  entrypoint '/ayatori-controlplane'
  user run_as
  group run_as
  volumes ["#{tls_dir}:/tls:ro", "#{secrets_dir}:/secrets:ro", '/run/postgresql:/run/postgresql:ro',
           "#{spiffe_sockets}:#{spiffe_sockets}:ro"]
  env('SPIFFE_ENDPOINT_SOCKET' => "unix://#{spiffe_sockets}/spire-agent.sock")
  exec ["--bind-address=#{api}", "--secure-port=#{nat['port']}",
        '--tls-cert-file=/tls/tls.crt', '--tls-private-key-file=/tls/tls.key', '--discovery-ca-file=/tls/ca.crt',
        "--database-url=postgres://#{run_as}@/#{run_as}?host=/run/postgresql",
        "--api-audience=#{nat['audience']}", "--oidc-issuer-url=#{nat['oidc_issuer']}",
        "--spiffe-trust-domain=#{nat['spiffe_trust_domain']}",
        "--loadbalancer-vip-pool=#{nat['vip_pool']}", "--metrics-bind-address=#{api}:#{nat['metrics_port']}"] +
       (nat['admins'].empty? ? [] : ["--admins=#{nat['admins'].join(',')}"]) +
       (nat['lb_host_agent_id'] ? ["--loadbalancer-host-agent-id=#{nat['lb_host_agent_id']}"] : []) + dns_args
  memory '256M'
  wants %w(ayatori-native-credentials.service postgresql@%d-ayatori.service).map { |u| format(u, pg_version) }
end
