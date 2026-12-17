# Kitchen only. Real node policies live in homelab-infra (infrastructure/chef/policies/)
# and pin this cookbook by git tag. The fixture plays the deployer's part: the backup
# volume and a stand-in for Bao's CA.
name 'homelab_ayatori'
run_list 'ayatori_test::default', 'homelab_ayatori::adopt', 'homelab_ayatori::default'
cookbook 'homelab_ayatori', path: '.'
cookbook 'homelab_base', path: '../homelab_base'
cookbook 'homelab_postgresql', path: '../homelab_postgresql'
cookbook 'ayatori_test', path: 'test/fixtures/cookbooks/ayatori_test'
# The native control plane alone: no k0s.
named_run_list :native, 'ayatori_test::default', 'ayatori_test::native', 'homelab_ayatori::native'
