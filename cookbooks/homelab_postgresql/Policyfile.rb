# Kitchen only. Real node policies live in homelab-infra (infrastructure/chef/policies/).
# postgresql_test plays the owning service: an OS user, its database and a dump.
name 'homelab_postgresql'
run_list 'postgresql_test::default'
cookbook 'homelab_postgresql', path: '.'
cookbook 'postgresql_test', path: 'test/fixtures/cookbooks/postgresql_test'
