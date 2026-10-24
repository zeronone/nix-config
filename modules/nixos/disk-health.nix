# Disk health for NAS-style hosts: SMART monitoring and alerts, SSD TRIM.
# Alerts are push notifications (./notify.nix), also in the journal: `journalctl -t notify`.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  notify = lib.getExe config.notify.package;

  # smartd `-M exec` passes the details via environment variables
  smartdNotify = pkgs.writeShellScript "smartd-notify" ''
    exec ${notify} -p high -t warning,floppy_disk "$SMARTD_SUBJECT" "$SMARTD_FULLMESSAGE"
  '';
in
{
  imports = [ ./notify.nix ];

  environment.systemPackages = [
    pkgs.smartmontools
    pkgs.nvme-cli
    pkgs.hdparm
  ];

  services.smartd = {
    enable = true;
    autodetect = true;
    # Use our own notifier instead of the module's wall/mail/x11 ones
    notifications.wall.enable = false;
    # -a: all checks; -n standby,q: don't wake sleeping disks just to poll;
    # short self-test every Saturday 03:00, long test on the 1st of each month 04:00;
    # -W: warn on +4C change, log at 45C, alert at 55C.
    defaults.autodetected = lib.concatStringsSep " " [
      "-a"
      "-n standby,q"
      "-s (S/../../6/03|L/../01/./04)"
      "-W 4,45,55"
      "-m <nomailer>"
      "-M exec ${smartdNotify}"
    ];
  };

  services.fstrim.enable = true;
}
