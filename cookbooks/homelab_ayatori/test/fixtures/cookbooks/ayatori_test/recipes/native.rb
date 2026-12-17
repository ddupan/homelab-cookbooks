# The deployer's part for the native control plane in Kitchen, where there is no SPIRE or Bao: the
# serving certificate is signed by the test CA up front, so the credentials unit is not started (as on a
# node whose certificate is still valid), and the SPIRE socket directory exists without an agent. Test
# material only.
tls = '/etc/ayatori-native/tls'

directory tls do
  recursive true
end

execute 'test serving certificate' do
  command <<~SH
    set -e
    openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -subj /CN=ayatori-native.test \
      -addext subjectAltName=DNS:ayatori-native.test -keyout #{tls}/tls.key -out /tmp/native.csr
    openssl x509 -req -in /tmp/native.csr -CA /etc/ayatori-test/ca.pem -CAkey /etc/ayatori-test/ca.key \
      -days 30 -copy_extensions copy -out #{tls}/tls.crt
    cp /etc/ayatori-test/ca.pem #{tls}/ca.crt
    chmod 0644 #{tls}/tls.key
  SH
  creates "#{tls}/tls.crt"
end

directory '/run/spire/agent-sockets' do
  recursive true
end
