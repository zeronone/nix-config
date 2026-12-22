# `ssh momiji-homelab` (and `just deploy momiji-homelab`) from any machine, same config everywhere.
# The bare name is canonicalized to the first domain that resolves:
#   - on the tailnet: momiji-homelab.<tailnet> (MagicDNS) -> Tailscale SSH, no key needed
#   - otherwise: momiji-homelab.home.lan (router DNS) -> LAN sshd, key only; the machine's
#     ~/.ssh/id_homelab must be in the LAN-only list in machines/nixos/momiji-homelab/system.nix
# `ssh asahi-nixos` works the same way, with asahi-nixos.local (mDNS, DHCP address) as the LAN name.
# System-wide ssh_config, so user ~/.ssh/config files (Ansible-managed on the work Mac) stay untouched.
{ tailscaleNet, ... }:
{
  programs.ssh.extraConfig = ''
    # Must apply to every host: ssh parses (and rejects unknown options in) non-matching
    # blocks too, so a block-scoped IgnoreUnknown breaks e.g. `git pull` from github.com.
    Match all
      IgnoreUnknown UseKeychain
    Host momiji-homelab
      CanonicalizeHostname yes
      CanonicalDomains ${tailscaleNet} home.lan
    Host asahi-nixos
      CanonicalizeHostname yes
      CanonicalDomains ${tailscaleNet} local
    # mDNS also announces a public IPv6 address, but its firewall only allows SSH from the IPv4
    # LAN: without this, ssh hangs on IPv6 before falling back.
    Host asahi-nixos asahi-nixos.*
      AddressFamily inet
    Host momiji-homelab momiji-homelab.* asahi-nixos asahi-nixos.*
      User arif
      IdentityFile ~/.ssh/id_homelab
      IdentitiesOnly yes
      AddKeysToAgent yes
      # macOS: key passphrase from the Keychain; Linux/nixpkgs ssh doesn't know the option
      UseKeychain yes
  '';
}
