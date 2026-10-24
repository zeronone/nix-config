# Display override for the U13ZT portable monitor (13.3", 3840x2400, 16:10): macOS only offers it a few
# scaled modes, so this adds finer 16:10 HiDPI ones. 1920x1200 is an exact 2x of the panel, 1280x800
# an exact 3x; the rest are kept to clean scale factors.
# Takes effect after re-plugging the monitor. Changing a display's mode is in System Settings > Displays.
{ pkgs, ... }:
let
  vendorId = 8810; # 0x226a, "HSJ"
  productId = 4928; # 0x1340
  # In points; macOS renders each at 2x and scales it to the panel
  modes = [
    "1280x800"
    "1440x900"
    "1536x960"
    "1600x1000"
    "1680x1050"
    "1920x1200"
  ];

  hex = n: pkgs.lib.toLower (pkgs.lib.toHexString n);
  dir = "/Library/Displays/Contents/Resources/Overrides/DisplayVendorID-${hex vendorId}";
  file = "${dir}/DisplayProductID-${hex productId}";

  plist =
    pkgs.runCommand "u13zt-display-override.plist"
      {
        nativeBuildInputs = [ pkgs.python3 ];
        modes = builtins.toJSON modes;
      }
      ''
        python3 - <<'EOF'
        import json, os, plistlib, struct
        res = []
        for w, h in (map(int, m.split("x")) for m in json.loads(os.environ["modes"])):
            # Backing size in pixels, without and with the HiDPI flags
            res.append(struct.pack(">II", w * 2, h * 2))
            res.append(struct.pack(">IIII", w * 2, h * 2, 0x9, 0x200000))
        with open(os.environ["out"], "wb") as f:
            plistlib.dump({
                "DisplayProductName": "U13ZT",
                "DisplayVendorID": ${toString vendorId},
                "DisplayProductID": ${toString productId},
                "scale-resolutions": res,
            }, f)
        EOF
      '';
in
{
  system.activationScripts.postActivation.text = ''
    if ! cmp -s ${plist} "${file}"; then
      echo "installing the U13ZT display override..."
      mkdir -p "${dir}"
      install -m 644 ${plist} "${file}"
    fi
  '';
}
