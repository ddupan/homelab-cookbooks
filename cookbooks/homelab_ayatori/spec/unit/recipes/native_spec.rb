require 'spec_helper'

describe 'homelab_ayatori::native' do
  platform 'ubuntu', '24.04'
  step_into :homelab_ayatori_container
  quadlet = '/etc/containers/systemd/ayatori-native.container'

  default_attributes['homelab_ayatori'] = {
    'openbao_address' => 'https://bao.example:8200',
    'native' => {
      'image' => 'zot.example/ayatori-controlplane@sha256:' + 'a' * 64, 'hostname' => 'ayatori-native.example',
      'audience' => 'ayatori-test', 'oidc_issuer' => 'https://sso.example', 'spiffe_trust_domain' => 'example',
      'vip_pool' => '10.99.0.0/24', 'bao_role' => 'test', 'pki_role' => 'test'
    },
  }
  automatic_attributes['ipaddress'] = '10.0.0.11'

  before do
    stub_command(/psql/).and_return(false)
    stub_command(/^podman image exists/).and_return(true)
    stub_command(/^systemctl show -p SubState/).and_return(false)
  end

  it 'lets no LB host register without an agent ID template' do
    is_expected.to render_file(quadlet).with_content { |c| expect(c).not_to include('--loadbalancer-host-agent-id') }
  end

  context 'with an LB host agent ID template' do
    default_attributes['homelab_ayatori']['native']['lb_host_agent_id'] = 'spiffe://example/node/{host}/ayatori-lb-agent'

    it 'passes it to the control plane' do
      is_expected.to render_file(quadlet)
        .with_content('--loadbalancer-host-agent-id=spiffe://example/node/{host}/ayatori-lb-agent')
    end
  end

  context 'when the user ayatori exists' do
    before do
      allow(Etc).to receive(:getpwnam).and_call_original
      allow(Etc).to receive(:getpwnam).with('ayatori').and_return(double(uid: 991))
      allow(Etc).to receive(:getgrnam).and_call_original
      allow(Etc).to receive(:getgrnam).with('ayatori').and_return(double(gid: 988))
    end

    it 'runs the container as its uid and gid: the image has no entry for them' do
      is_expected.to render_file(quadlet).with_content("User=991\nGroup=988\n")
    end
  end

  # A why-run on a node that never ran this recipe: the user is only "would create".
  context 'before the user ayatori exists' do
    before do
      allow(Etc).to receive(:getpwnam).and_call_original
      allow(Etc).to receive(:getpwnam).with('ayatori').and_raise(ArgumentError, "can't find user for ayatori")
      allow(Etc).to receive(:getgrnam).and_call_original
      allow(Etc).to receive(:getgrnam).with('ayatori').and_raise(ArgumentError, "can't find group for ayatori")
    end

    it 'shows the names instead of failing' do
      is_expected.to render_file(quadlet).with_content("User=ayatori\nGroup=ayatori\n")
    end
  end
end
