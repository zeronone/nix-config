{
  pkgs,
  username,
  ...
}:
{
  imports = [
    ./xdg-portal.nix
  ];

  programs.niri = {
    enable = true;
    package = pkgs.niri;
    useNautilus = false;
  };

  security.polkit.enable = true;
  systemd.user.services.polkit-kde-agent = {
    description = "KDE PolicyKit Authentication Agent";
    wantedBy = [ "niri.service" ];
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  programs.yazi = {
    enable = true;
    plugins = {
      starship = pkgs.yaziPlugins.starship;
      wl-clipboard = pkgs.yaziPlugins.wl-clipboard;
      git = pkgs.yaziPlugins.git;
      chmod = pkgs.yaziPlugins.chmod;
    };
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.systemPackages = with pkgs; [
    # necessary
    xwayland-satellite
    swaybg
    mako
    flameshot
    grim

    # Dolphin
    kdePackages.qtsvg
    kdePackages.dolphin
  ];

  # Clamshell mode startup script in config.kdl reads the lid switch from
  # /dev/input/event0, which is owned by the "input" group.
  users.users.${username}.extraGroups = [ "input" ];

  xdg.autostart.enable = true;

  home-manager.users.${username} =
    { ... }:
    {
      home.file."wallpaper.png" = {
        source = ../../nix-dark.png;
        force = true;
      };
      xdg.configFile = {
        "niri/config.kdl".source = ../../config/niri/config.kdl;
        "flameshot/flameshot.ini".text = ''
          [General]
          disabledGrimWarning=true
          useGrimAdapter=true
        '';
      };
    };
}
