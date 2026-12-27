# No automatic proxy discovery (WPAD) or proxy auto-config (PAC) on any
# network service. Nothing on these networks serves a `wpad` host, so with
# discovery on, Chrome waited ~6 s on every new connection for the lookup to
# fail before going direct: Forgejo pages took 7.7 s instead of 0.3 s.
#
# nix-darwin has no option for proxies, so this sets them with networksetup on
# each switch. Both commands are idempotent. Every service is covered, not
# just Wi-Fi, because the names differ from one Mac to the next. It turns off
# only discovery and PAC: a manually set proxy server is left alone.
#
# Personal macs only: a company may route the work mac through a proxy with
# these very settings.
{
  system.activationScripts.postActivation.text = ''
    echo "turning off proxy auto-discovery..." >&2
    networksetup -listallnetworkservices | tail -n +2 | while IFS= read -r service; do
      # A leading `*` marks a disabled service, whose settings can't be changed.
      case "$service" in "*"*) continue ;; esac
      # Warn instead of failing: some services, such as VPNs, may refuse proxy
      # settings, and a failed command here would stop the whole activation.
      networksetup -setproxyautodiscovery "$service" off ||
        echo "warning: could not turn off proxy auto-discovery on $service" >&2
      networksetup -setautoproxystate "$service" off ||
        echo "warning: could not turn off proxy auto-config on $service" >&2
    done
  '';
}
