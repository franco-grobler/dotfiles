# The macOS application firewall, off by default. Signed software may still
# accept connections, so AirDrop, screen sharing and signed apps keep working.
# An unsigned dev server that listens beyond localhost has to be allowed first.
{
  networking.applicationFirewall = {
    enable = true;
    allowSigned = true;
    allowSignedApp = true;
  };
}
