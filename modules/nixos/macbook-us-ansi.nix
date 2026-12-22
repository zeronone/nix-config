{ pkgs, pkgs-unstable, ... }:
{
  # Import JP IME
  imports = [ ./jp-ime.nix ];

  # To easily inspect keyboard input in the terminal
  # wev | grep sym
  environment.systemPackages = with pkgs; [
    wev
  ];

  services.kanata = {
    enable = true;
    # Use latest version
    package = pkgs-unstable.kanata;

    keyboards.default = {
      extraDefCfg = "process-unmapped-keys yes";
      config = ''
        ;; fn not supported
        (defsrc
          esc  f1   f2   f3   f4   f5   f6   f7   f8   f9   f10  f11  f12
          grv  1    2    3    4    5    6    7    8    9    0    -    =    bspc
          tab  q    w    e    r    t    y    u    i    o    p    [    ]    \
          caps a    s    d    f    g    h    j    k    l    ;    '    ret
          lsft z    x    c    v    b    n    m    ,    .    /         rsft
          lctl lalt lmet           spc            rmet ralt      up lft down rght
        )

        (defvar
          tap-timeout   200
          hold-timeout  200
          chord-timeout 50
          tt            $tap-timeout
          ht            $hold-timeout
        )

        (defalias
          ;; Tab Logic:
          ;;    Tap  = Tab
          ;;    Hold = Super (lmet) for window management
          tab_super (tap-hold-press $tt $ht tab lmet)

          ;; Return Logic:
          ;;    Tap  = Return
          ;;    Hold = rctl
          ret_super (tap-hold-press $tt $ht ret rctl)
        )

        (defchords my-chords $chord-timeout
          ;; 1. The Combination: lalt + lmet = Super (lmet)
          (lalt lmet) lmet

          ;; 2. The Fallbacks: What happens if only ONE is pressed
          (lalt) lalt
          (lmet) lctl
        )

        ;; ---------------------------------------------------------------------------
        ;; DEFLAYERMAP: Sparse mapping
        ;; Keys NOT listed here will default to their defsrc behavior (pass-through).
        ;; ---------------------------------------------------------------------------
        (deflayermap (base-layer)
          ;; Caps Lock -> Left Control
          caps lctl
          ;; ret -> ret/ctrl alias
          ret @ret_super

          ;; Tab -> Tab/Super alias
          tab  @tab_super

          ;; Command Keys -> Ctrl (with lalt+lmet chord -> Super)
          lalt (chord my-chords lalt)
          lmet (chord my-chords lmet)
          rmet rctl
        )
      '';
    };
  };
}
