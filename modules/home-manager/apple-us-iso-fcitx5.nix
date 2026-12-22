{ pkgs, ... }:
let
  iniFormat = pkgs.formats.ini { };
in
{
  # https://wiki.nixos.org/wiki/Fcitx5
  # Fcitx5 itself is enabled at the NixOS level (modules/nixos/jp-ime.nix), so
  # Home Manager's i18n.inputMethod.fcitx5.settings is inactive. Write `config`
  # and `profile` here so `conf/` and user dictionaries stay writable.
  # Rotating input-method switching (Ctrl+Alt+Space / Ctrl+Alt+Shift+Space) is
  # handled globally by Niri via `fcitx5-cycle`.
  xdg.configFile."fcitx5/config" = {
    force = true;
    source = iniFormat.generate "fcitx5-config" {
      Hotkey = {
        EnumerateWithTriggerKeys = "True";
        EnumerateForwardKeys = "";
        EnumerateBackwardKeys = "";
        EnumerateSkipFirst = "False";
        ModifierOnlyKeyTimeout = 250;
      };
      "Hotkey/TriggerKeys" = {
        "0" = "Zenkaku_Hankaku";
        "1" = "Hangul";
      };
      "Hotkey/PrevPage"."0" = "Up";
      "Hotkey/NextPage"."0" = "Down";
      "Hotkey/PrevCandidate"."0" = "Shift+Tab";
      "Hotkey/NextCandidate"."0" = "Tab";
      "Hotkey/TogglePreedit"."0" = "Control+Alt+P";
      Behavior = {
        ActiveByDefault = "False";
        resetStateWhenFocusIn = "No";
        ShareInputState = "No";
        PreeditEnabledByDefault = "True";
        ShowInputMethodInformation = "True";
        showInputMethodInformationWhenFocusIn = "False";
        CompactInputMethodInformation = "True";
        ShowFirstInputMethodInformation = "True";
        DefaultPageSize = 5;
        OverrideXkbOption = "False";
        CustomXkbOption = "";
        EnabledAddons = "";
        DisabledAddons = "";
        PreloadInputMethod = "True";
        AllowInputMethodForPassword = "False";
        ShowPreeditForPassword = "False";
        AutoSavePeriod = 30;
      };
    };
  };

  xdg.configFile."fcitx5/profile" = {
    force = true;
    source = iniFormat.generate "fcitx5-profile" {
      GroupOrder."0" = "Default";
      "Groups/0" = {
        Name = "Default";
        "Default Layout" = "us-mac-iso";
        DefaultIM = "mozc";
      };
      "Groups/0/Items/0" = {
        Name = "keyboard-us-mac-iso";
        Layout = "";
      };
      "Groups/0/Items/1" = {
        Name = "mozc";
        Layout = "us-mac-iso";
      };
      "Groups/0/Items/2" = {
        Name = "keyboard-af";
        Layout = "";
      };
      "Groups/0/Items/3" = {
        Name = "hangul";
        Layout = "us-mac-iso";
      };
    };
  };
}
