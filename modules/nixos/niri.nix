{
  flake-inputs,
  pkgs,
  username,
  ...
}:
{
  imports = [
    flake-inputs.niri.nixosModules.niri
    # Although already installed by niri-flake
    # Added here for completion
    ./xdg-portal.nix
  ];
  programs.niri = {
    enable = true;
    package = pkgs.niri;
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
    { pkgs, ... }:
    {
      # we configure our own config manually
      programs.niri.config = null;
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
