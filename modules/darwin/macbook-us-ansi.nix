{
  config,
  pkgs,
  username,
  ...
}:
let
  user = config.system.primaryUser;

  # Updates only entries 60 & 61 in com.apple.symbolichotkeys without touching other macOS shortcuts:
  # - 60 ("Select the previous input source", default Ctrl+Space): disabled so Ctrl+Space stays free
  # - 61 ("Select next source in Input menu"): Ctrl+Option+Space (ASCII 32, kVK_Space 49, Ctrl|Opt 0xC0000)
  updateSymbolicHotkeys = pkgs.writeText "update-input-hotkeys.py" ''
    import plistlib
    import sys

    raw = sys.stdin.buffer.read()
    data = plistlib.loads(raw) if raw else {}
    hotkeys = data.setdefault("AppleSymbolicHotKeys", {})

    desired_61 = {
        "enabled": True,
        "value": {
            "type": "standard",
            "parameters": [32, 49, 786432],
        },
    }

    changed = False
    if hotkeys.get("60", {}).get("enabled") is not False:
        entry = dict(hotkeys.get("60", {}))
        entry["enabled"] = False
        hotkeys["60"] = entry
        changed = True

    if hotkeys.get("61") != desired_61:
        hotkeys["61"] = desired_61
        changed = True

    if changed:
        sys.stdout.buffer.write(plistlib.dumps(data, fmt=plistlib.FMT_XML))
  '';
in
{
  # Keyboard & input source switching on macOS
  homebrew.casks = [
    "karabiner-elements"
  ];

  system.activationScripts.postActivation.text = ''
    if updated=$(
      sudo -u ${user} /usr/bin/defaults export com.apple.symbolichotkeys - 2>/dev/null \
        | ${pkgs.python3}/bin/python3 ${updateSymbolicHotkeys}
    ) && [ -n "$updated" ]; then
      echo "configuring macOS input source shortcut (Ctrl+Option+Space)..."
      printf '%s\n' "$updated" | sudo -u ${user} /usr/bin/defaults import com.apple.symbolichotkeys -
      sudo -u ${user} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    fi
  '';

  home-manager.users.${username} =
    { ... }:
    {
      home.file.".config/karabiner/karabiner.json".source = ../../config/karabiner/karabiner.json;
    };
}
