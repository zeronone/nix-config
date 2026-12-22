# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  config,
  lib,
  pkgs,
  flake-inputs,
  myNixModules,
  username,
  ...
}:
{
  imports = [
    # Apple Silicon support from flake input
    flake-inputs.nixos-apple-silicon.nixosModules.apple-silicon-support
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    myNixModules.networking
    # myNixModules.x86_64-emulation
    # myNixModules.muvm-fex
    myNixModules.niri
    myNixModules.noctalia
    myNixModules.fonts
    myNixModules.macbook-notch
    myNixModules.macbook-us-ansi
    myNixModules.podman
    myNixModules.rust
    myNixModules.gui-apps
    myNixModules.desktop
    myNixModules.tailscale
    myNixModules.ssh
    myNixModules.mdns
    myNixModules.fhs
    myNixModules.ac-no-sleep
  ];

  # Binary cache for apple-silicon kernel
  nix.settings = {
    extra-substituters = [ "https://nixos-apple-silicon.cachix.org" ];
    extra-trusted-public-keys = [
      "nixos-apple-silicon.cachix.org-1:8psDu5SA5dAD7qA0zMy5UT292TxeEPzIz8VVEr2Js20="
    ];
  };

  hardware.asahi = {
    enable = true;
    avd = {
      enable = true;
      codecs = [ "all" ];
      vaapi-support = true;
    };
  };

  # Use the fairydust branch: the asahi-x.y.z release that nixos-apple-silicon
  # ships, plus the DP alt mode hacks that make the left-front USB-C port a
  # DisplayPort output on the 14/16" MacBook Pro (see t600x-j314-j316.dtsi).
  # Keep version in sync with the branch's Makefile, and the Asahi config in
  # sync with nixos-apple-silicon's packages/linux-asahi/default.nix.
  boot.kernelPackages = lib.mkForce (
    pkgs.linuxPackagesFor (
      pkgs.buildLinux {
        inherit (pkgs) stdenv lib;
        version = "7.3.7";
        modDirVersion = "7.3.7";
        extraMeta.branch = "7.3";
        pname = "linux-fairydust";

        src = pkgs.fetchFromGitHub {
          owner = "AsahiLinux";
          repo = "linux";
          rev = "c65ee4510bec70e3f0662de7f3675b36e4d0f9dd"; # fairydust, 2026-12-02
          hash = "sha256-VF+rFePHts2Jejhh+Hnmp+b82ylX8jfjZMVYTneUT48=";
        };

        kernelPatches = [
          {
            name = "Asahi config";
            patch = null;
            structuredExtraConfig = with lib.kernel; {
              # Apple Silicon Specifics
              ARM64_16K_PAGES = yes;
              ARM64_MEMORY_MODEL_CONTROL = yes;
              ARM64_ACTLR_STATE = yes;
              APPLE_WATCHDOG = yes;
              APPLE_M1_CPU_PMU = yes;
              HID_APPLE = module;
              APPLE_PMGR_MISC = yes;
              APPLE_PMGR_PWRSTATE = yes;
              # Prevents bluetooth stuttering (defaults to 'n')
              BT_BRCMEXT = yes;
              # Synced from nixos-apple-silicon (https://github.com/NixOS/nixpkgs/pull/585528)
              DRM_TYR = no;
              # DP Alt Mode support
              DRM_APPLE = module;
              PHY_APPLE_ATC = module;
              PHY_APPLE_DPTX = module;
              TYPEC_DP_ALTMODE = module;
              TYPEC_TPS6598X = module;
            };
            features.rust = true;
          }
        ];
      }
    )
  );

  # Bluetooth
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.bluetooth.settings = {
    General = {
      ControllerMode = "bredr";
      JustWorksRepairing = "always";
      AlwaysPairable = true;
      PairableTimeout = 0;
      Experimental = true;
    };
  };

  # Sound
  hardware.asahi.setupAsahiSound = true;
  # Fix Bluetooth audio disconnections on Apple Silicon / Asahi Linux:
  # 1. Disable HFP/HSP headset profiles ("bluez5.roles") so apps (like Chromium input)
  #    requesting mic access don't trigger a profile switch. Switching between A2DP
  #    and HSP/HFP often fails under Broadcom firmware/driver and crashes the transport.
  #    This forces the use of the high-quality internal MacBook microphones instead.
  # 2. Increase idle suspend timeout to 30 seconds to prevent audio dropouts during
  #    momentary pauses or network buffering, while still preserving power in long runs.
  services.pipewire.wireplumber.extraConfig = {
    "10-bluez" = {
      "monitor.bluez.properties" = {
        "bluez5.roles" = [
          "a2dp_sink"
          "a2dp_source"
          "bap_sink"
          "bap_source"
        ];
      };
      "monitor.bluez.rules" = [
        {
          matches = [
            { "node.name" = "~bluez_output.*"; }
          ];
          actions = {
            update-props = {
              "session.suspend-timeout-seconds" = 30;
            };
          };
        }
      ];
    };
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  # should be set to false for asahi
  boot.loader.efi.canTouchEfiVariables = false;

  # Optimize initrd compression
  boot.initrd.compressor = "zstd";
  boot.initrd.compressorArgs = [
    "-19"
    "-T0"
  ];

  # SSH from the home LAN as asahi-nixos.local (DHCP address, name via mDNS). Unlike the NAS's
  # ssh-lan module, only the home subnet is let in, since this laptop also joins other networks.
  networking.firewall.extraInputRules = ''
    iifname != "tailscale0" ip saddr 192.168.100.0/24 tcp dport 22 accept
  '';
  services.openssh.settings = {
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
    PermitRootLogin = "no";
  };
  users.users.${username}.openssh.authorizedKeys.keys = [
    # Work Mac (~/.ssh/id_homelab)
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGm9EQ3WlBQ3nterYlu0OlJNDepguJndQh9AxpLIiNP+ arezai@ITSO-WX6092"
  ];

  # Set your time zone.
  time.timeZone = "Asia/Tokyo";

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  system.stateVersion = "25.11";
}
