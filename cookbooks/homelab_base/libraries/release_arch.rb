# The architecture name upstream release tarballs use (Go's GOARCH), from ohai's
# kernel.machine. Unknown machines fail the run: installing an amd64 binary on an
# arm64 host "succeeds" and only breaks when the service starts.
module HomelabBase
  def self.release_arch(machine)
    { 'x86_64' => 'amd64', 'aarch64' => 'arm64' }.fetch(machine) do
      raise "homelab_base: no release architecture for #{machine.inspect}"
    end
  end
end
