{ pkgs, ... }:
let
  # Hyper is opt+cmd; on Linux, kanata (macbook-us-ansi.nix) turns that chord into Super
  hyper = if pkgs.stdenv.hostPlatform.isDarwin then "alt+super" else "super";
in
{
  programs.ghostty = {
    enable = true;
    package = if pkgs.system == "aarch64-darwin" then null else pkgs.ghostty;
    enableZshIntegration = true;
    settings = {
      theme = "Monokai Pro Light Sun";
      # to make zellij work
      macos-option-as-alt = true;
      mouse-scroll-multiplier = 1.0;

      # Inside tmux (alternate screen + mouse on) the wheel goes to tmux;
      # this scrollback is only used outside tmux. Bytes, default 10 MB.
      scrollback-limit = 10000000;

      # This breaks paperwm.spoon
      # macos-titlebar-style = "hidden";
      gtk-titlebar = false;
      font-family = "Iosevka Term";

      keybind = [
        # Disable full-screen (conflicts with PaperWM)
        "super+enter=unbind"
        # Both mac and linux
        "performable:ctrl+c=copy_to_clipboard"
        "performable:super+c=copy_to_clipboard"
        # cmd+v pastes by default on macOS (super = cmd)
        "cmd+shift+v=paste_from_clipboard"

        # hyper+v: vim-style scrollback (outside tmux; inside tmux use copy-mode)
        "${hyper}+v=activate_key_table:vim"
        "vim/j=scroll_page_lines:1"
        "vim/k=scroll_page_lines:-1"
        "vim/ctrl+d=scroll_page_fractional:0.5"
        "vim/ctrl+u=scroll_page_fractional:-0.5"
        "vim/ctrl+f=scroll_page_down"
        "vim/ctrl+b=scroll_page_up"
        "vim/g>g=scroll_to_top"
        "vim/shift+g=scroll_to_bottom"
        # Previous/next shell prompt
        "vim/bracket_left=jump_to_prompt:-1"
        "vim/bracket_right=jump_to_prompt:1"
        "vim/slash=start_search"
        "vim/n=navigate_search:next"
        "vim/shift+n=navigate_search:previous"
        # Ghostty can't start a selection from the keyboard: select with the mouse,
        # extend it with H/J/K/L, then y copies and exits
        "vim/shift+h=adjust_selection:left"
        "vim/shift+j=adjust_selection:down"
        "vim/shift+k=adjust_selection:up"
        "vim/shift+l=adjust_selection:right"
        "vim/y=copy_to_clipboard"
        "chain=deactivate_key_table"
        "vim/escape=deactivate_key_table"
        "vim/q=deactivate_key_table"
        "vim/catch_all=ignore"
      ];
    };
  };
}
