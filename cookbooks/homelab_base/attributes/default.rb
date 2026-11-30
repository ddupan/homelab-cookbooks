# Site endpoints. Defaults only: a node policy in homelab-infra overrides them, so
# moving a service needs no cookbook release.
# bao by HOSTNAME: its cert has DNS SANs only.
default['homelab_base']['bao'] = 'https://bao.lab.ddupan.top:8200'
default['homelab_base']['spire_server'] = 'spire-server.lab.ddupan.top'
default['homelab_base']['trust_domain'] = 'ddupan.top'
# A node's lab DNS name is <hostname>.<domain>.
default['homelab_base']['domain'] = 'lab.ddupan.top'
# Address host services (sshd, node_exporter) listen on; nil = all addresses. Set on
# hosts that carry addresses for others (LB VIPs): a wildcard listener answers on
# those too, and its port can never be used by a VIP.
default['homelab_base']['listen_address'] = nil
# Per-service overrides of listen_address, which stays the fallback for both. A host may
# need node_exporter pinned but sshd left alone: pinning sshd rebinds ssh.socket, which
# bao, at the root of the SSH trust chain, must not risk.
default['homelab_base']['ssh']['listen_address'] = nil
default['homelab_base']['node_exporter']['listen_address'] = nil
# Extra node_exporter flags from the node policy, e.g. the systemd collector limited to the
# units a node runs (Ayatori control plane alerts on node_systemd_unit_state).
default['homelab_base']['node_exporter']['extra_args'] = []
# OpenBao SSH CA issuers whose keys sshd trusts. Two during a CA rotation (homelab-infra
# infrastructure/openbao/README.md "Rotating the SSH CA"), one otherwise.
default['homelab_base']['ssh_ca_issuers'] = %w(
  2a23763d-fa0a-7d7f-d74e-f98d6d932066
  ed25519-2026
)
