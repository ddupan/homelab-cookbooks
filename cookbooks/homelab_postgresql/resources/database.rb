# A database and its owner in a homelab_postgresql_cluster. The owner is a login role named
# after the OS user that runs the service, which peer authentication maps to it; it has no
# password and no other attribute. Never drops anything.
unified_mode true

IDENTIFIER = /\A[a-z_][a-z0-9_]*\z/.freeze

property :database, String, name_property: true, regex: IDENTIFIER
property :owner, String, required: true, regex: IDENTIFIER
property :cluster, String, required: true
property :version, Integer, required: true

action :create do
  psql = "runuser -u postgres -- psql --cluster #{new_resource.version}/#{new_resource.cluster} " \
         '-X -q -v ON_ERROR_STOP=1 -d postgres'
  owner = new_resource.owner
  database = new_resource.database

  execute "role #{owner}" do
    command "#{psql} -c 'CREATE ROLE #{owner} LOGIN'"
    not_if "#{psql} -tAc \"SELECT 1 FROM pg_roles WHERE rolname = '#{owner}'\" | grep -qx 1"
  end

  execute "database #{database}" do
    command "#{psql} -c 'CREATE DATABASE #{database} OWNER #{owner}'"
    not_if "#{psql} -tAc \"SELECT 1 FROM pg_database WHERE datname = '#{database}'\" | grep -qx 1"
  end
end
