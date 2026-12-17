require 'spec_helper'

describe 'postgresql_test::default' do
  platform 'ubuntu', '24.04'
  step_into :homelab_postgresql_cluster, :homelab_postgresql_database, :homelab_postgresql_dump

  # The role and database guards ask the running cluster.
  before { stub_command(/psql/).and_return(false) }

  it 'keeps the packages from creating a main cluster' do
    is_expected.to render_file('/etc/postgresql-common/createcluster.d/homelab.conf')
      .with_content('create_main_cluster = false')
  end

  it 'trusts only the pinned PGDG key' do
    expect(chef_run.remote_file('/usr/share/keyrings/homelab-pgdg.asc').checksum)
      .to eq('0144068502a1eddd2a0280ede10ef607d1ec592ce819940991203941564e8e76')
    is_expected.to render_file('/etc/apt/sources.list.d/homelab-pgdg.sources')
      .with_content('Signed-By: /usr/share/keyrings/homelab-pgdg.asc')
  end

  it 'listens on no address and accepts peer authentication only' do
    is_expected.to render_file('/etc/postgresql/18/test/conf.d/homelab.conf')
      .with_content("listen_addresses = ''")
      .with_content('max_connections = 20')
      .with_content("shared_buffers = '64MB'")
    hba = chef_run.file('/etc/postgresql/18/test/pg_hba.conf').content
    expect(hba.lines.grep_v(/\A#/)).to eq(["local all all peer\n"])
  end
end
