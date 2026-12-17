# A daily logical backup of one database (pg_dump, custom format) into a directory the
# deployer provides, typically an independent volume. Keeps the newest `keep` dumps.
unified_mode true

property :database, String, name_property: true
property :cluster, String, required: true
property :version, Integer, required: true
property :dir, String, required: true
property :keep, Integer, default: 7, callbacks: { 'must keep at least one' => ->(v) { v >= 1 } }
property :on_calendar, String, default: 'daily'

action :create do
  unit = "homelab-postgresql-dump-#{new_resource.database}"
  dir = new_resource.dir

  directory dir do
    owner 'postgres'
    group 'postgres'
    mode '0700'
  end

  # Written under a temporary name and renamed: a failed dump never counts as one to keep.
  systemd_unit "#{unit}.service" do
    content <<~UNIT
      [Unit]
      Description=Dump PostgreSQL database #{new_resource.database} (homelab_postgresql)
      Requires=postgresql@#{new_resource.version}-#{new_resource.cluster}.service
      After=postgresql@#{new_resource.version}-#{new_resource.cluster}.service

      [Service]
      Type=oneshot
      User=postgres
      Environment=TARGET=#{dir}/#{new_resource.database}
      ExecStart=/bin/sh -ec 'f="$TARGET-$(date -u +%%Y%%m%%dT%%H%%M%%SZ).dump"; \\
        pg_dump --cluster #{new_resource.version}/#{new_resource.cluster} -Fc -f "$f.partial" #{new_resource.database}; \\
        mv "$f.partial" "$f"; \\
        ls -1t "$TARGET"-*.dump | tail -n +#{new_resource.keep + 1} | xargs -r rm --'
    UNIT
    action :create
  end

  systemd_unit "#{unit}.timer" do
    content <<~UNIT
      [Unit]
      Description=Dump PostgreSQL database #{new_resource.database} (homelab_postgresql)

      [Timer]
      OnCalendar=#{new_resource.on_calendar}
      RandomizedDelaySec=15min
      Persistent=true

      [Install]
      WantedBy=timers.target
    UNIT
    action %i(create enable start)
  end
end
