{ _, ... }:
{
  fonts.fontconfig = {
    enable = true;
    antialiasing = true;
    hinting = "medium";
    subpixelRendering = "rgb";

    # Run fc-list
    defaultFonts = {
      serif = [
        "Noto Serif CJK JP"
        "Noto Serif CJK KR"
        "Vazirmatn"
        "Noto Color Emoji"
      ];
      sansSerif = [
        "Noto Sans CJK JP"
        "Noto Sans CJK KR"
        "Vazirmatn"
        "Noto Color Emoji"
      ];
      monospace = [
        "IosevkaTerm Nerd Font Mono"
        "JetBrainsMonoNL Nerd Font"
        # 日本語
        "PlemolJP Console NF"
        "Noto Sans CJK KR"
        "Vazirmatn"
        "Noto Color Emoji"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
