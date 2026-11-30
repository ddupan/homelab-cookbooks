require 'spec_helper'
require_relative '../../../libraries/release_arch'

describe HomelabBase do
  it 'maps kernel.machine to the release tarball architecture' do
    expect(described_class.release_arch('x86_64')).to eq('amd64')
    expect(described_class.release_arch('aarch64')).to eq('arm64')
  end

  it 'refuses an architecture it does not know instead of installing amd64' do
    expect { described_class.release_arch('riscv64') }.to raise_error(/riscv64/)
  end
end
