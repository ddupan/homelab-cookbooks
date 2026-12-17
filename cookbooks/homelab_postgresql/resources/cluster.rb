# A PostgreSQL cluster (postgresql-common's pg_createcluster) for the service on this node:
# no TCP listener, only its Unix socket, and only peer authentication — an OS user connects
# as the role of the same name, so there is no password to deliver or rotate. PGDG packages,
# because the distributions trail the supported majors.
unified_mode true

# No '-': postgresql@.service names the cluster as %I, which turns a '-' in the instance into '/'.
property :cluster, String, name_property: true, regex: /\A[a-z][a-z0-9_]*\z/
property :version, Integer, required: true
property :port, Integer, default: 5432
# postgresql.conf parameters, e.g. { 'shared_buffers' => '256MB' }. listen_addresses is ours.
property :settings, Hash, default: {},
                          callbacks: { 'must not set listen_addresses' => ->(v) { !v.key?('listen_addresses') } }

PGDG_KEY = '/usr/share/keyrings/homelab-pgdg.asc'.freeze
# The PGDG archive key (fingerprint B97B 0AFC AA1A 47F0 44F2 44A0 7FCC 7D46 ACCC 4CF8). Pinned:
# a different key fails the download instead of being trusted.
PGDG_KEY_SHA256 = '0144068502a1eddd2a0280ede10ef607d1ec592ce819940991203941564e8e76'.freeze
PGDG_SOURCES = '/etc/apt/sources.list.d/homelab-pgdg.sources'.freeze

action :create do
  version = new_resource.version
  name = new_resource.cluster
  config_dir = "/etc/postgresql/#{version}/#{name}"

  # Before the server package: it would otherwise create and start a "main" cluster.
  directory '/etc/postgresql-common/createcluster.d' do
    recursive true
  end

  file '/etc/postgresql-common/createcluster.d/homelab.conf' do
    content "# Managed by Cinc (homelab_postgresql)\ncreate_main_cluster = false\n"
  end

  package 'ca-certificates'

  remote_file PGDG_KEY do
    source 'https://www.postgresql.org/media/keys/ACCC4CF8.asc'
    checksum PGDG_KEY_SHA256
    mode '0644'
    retries 3
    retry_delay 10
  end

  file PGDG_SOURCES do
    content <<~SOURCES
      # Managed by Cinc (homelab_postgresql)
      Types: deb
      URIs: https://apt.postgresql.org/pub/repos/apt
      Suites: #{node['lsb']['codename']}-pgdg
      Components: main
      Signed-By: #{PGDG_KEY}
    SOURCES
    notifies :run, 'execute[refresh PGDG index]', :immediately
  end

  # Only this source: a broken third-party source elsewhere on the node must not block it.
  execute 'refresh PGDG index' do
    command "apt-get -o Dir::Etc::sourcelist=#{PGDG_SOURCES} -o Dir::Etc::sourceparts=- " \
            '-o APT::Get::List-Cleanup=0 -o APT::Update::Error-Mode=any update'
    retries 3
    retry_delay 10
    action :nothing
  end

  package "postgresql-#{version}"

  execute "pg_createcluster #{version} #{name}" do
    command "pg_createcluster #{version} #{name} --port #{new_resource.port} -- --auth-local=peer --auth-host=reject"
    creates "#{config_dir}/postgresql.conf"
  end

  settings = { 'listen_addresses' => '' }.merge(new_resource.settings)
  file "#{config_dir}/conf.d/homelab.conf" do
    content "# Managed by Cinc (homelab_postgresql)\n" +
            settings.sort.map { |key, value| "#{key} = #{quote(value)}\n" }.join
    owner 'postgres'
    group 'postgres'
    mode '0644'
    notifies :restart, "service[postgresql@#{version}-#{name}]"
  end

  file "#{config_dir}/pg_hba.conf" do
    content <<~HBA
      # Managed by Cinc (homelab_postgresql): Unix socket, peer only.
      local all all peer
    HBA
    owner 'postgres'
    group 'postgres'
    mode '0640'
    notifies :reload, "service[postgresql@#{version}-#{name}]"
  end

  service "postgresql@#{version}-#{name}" do
    action %i(enable start)
  end
end

action_class do
  def quote(value)
    value.is_a?(Integer) ? value.to_s : "'#{value.to_s.gsub("'", "''")}'"
  end
end
