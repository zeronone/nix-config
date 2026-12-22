{
  pkgs,
  flake-inputs,
  username,
  ...
}:
let
  fcitx5Cycle = pkgs.writeShellApplication {
    name = "fcitx5-cycle";
    runtimeInputs = [
      pkgs.systemd
      pkgs.jq
    ];
    text = ''
      dir="''${1:-next}"
      group=$(busctl --user --json=short call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 CurrentInputMethodGroup | jq -r '.data[0]')
      current=$(busctl --user --json=short call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 CurrentInputMethod | jq -r '.data[0]')
      mapfile -t ims < <(busctl --user --json=short call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 InputMethodGroupInfo s "$group" | jq -r '.data[1][][0]')

      count=''${#ims[@]}
      if (( count == 0 )); then
        exit 0
      fi

      if [[ "$dir" == "first" ]]; then
        busctl --user call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 SetCurrentIM s "''${ims[0]}"
        exit 0
      fi

      idx=-1
      for i in "''${!ims[@]}"; do
        if [[ "''${ims[$i]}" == "$current" ]]; then
          idx=$i
          break
        fi
      done

      if (( idx < 0 )); then
        target="''${ims[0]}"
      elif [[ "$dir" == "prev" ]]; then
        target="''${ims[$(( (idx - 1 + count) % count ))]}"
      else
        target="''${ims[$(( (idx + 1) % count ))]}"
      fi

      busctl --user call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 SetCurrentIM s "$target"
    '';
  };
in
{
  # Pre-requisites
  networking.networkmanager.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  environment.systemPackages = [
    flake-inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    fcitx5Cycle
  ];

  users.users."${username}" = {
    extraGroups = [ "bluetooth" ];
  };

  home-manager.users.${username} =
    { flake-inputs, ... }:
    {
      imports = [
        flake-inputs.noctalia.homeModules.default
      ];

      programs.noctalia = {
        enable = true;
        settings = {
          shell = {
            keyboard_layout = {
              custom_labels = {
                "Keyboard - English (US) - English (Macintosh, ABC, ISO)" = "EN";
                "Mozc" = "JP";
                "Keyboard - Dari" = "FA";
                "Hangul" = "KR";
              };
            };
          };
          wallpaper = {
            enabled = false;
          };
          bar = {
            main = {
              position = "top";
              capsule = true;
              margin_edge = 8;
              start = [
                "workspaces"
                "launcher"
                "sysmon"
                "active-window"
                "media"
              ];
              center = [ ];
              end = [
                "tray"
                "keyboard_layout"
                "network"
                "bluetooth"
                "volume"
                "brightness"
                "battery"
                "clock"
                "notifications"
                "control-center"
              ];
            };
          };
          widget = {
            clock = {
              format = "{:%H:%M}";
            };
            keyboard_layout = {
              display = "short";
              show_glyph = true;
              show_label = true;
              hide_when_single_layout = false;
              actions = {
                left = "exec ${fcitx5Cycle}/bin/fcitx5-cycle next";
                right = "exec ${pkgs.qt6Packages.fcitx5-configtool}/bin/fcitx5-configtool";
                scroll_up = "exec ${fcitx5Cycle}/bin/fcitx5-cycle prev";
                scroll_down = "exec ${fcitx5Cycle}/bin/fcitx5-cycle next";
              };
            };
          };
        };
      };
    };
}
