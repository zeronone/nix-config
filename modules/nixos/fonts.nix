{ pkgs, ... }:
{
  fonts.enableDefaultPackages = true;
  fonts.packages = with pkgs; [
    # nerd fonts
    nerd-fonts.iosevka-term
    nerd-fonts.hack
    nerd-fonts.jetbrains-mono

    # emoji
    noto-fonts-color-emoji
    # JP & KR fonts (noto-fonts-cjk includes JP, KR, SC, TC)
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    plemoljp-nf
    ipafont
    kochi-substitute
    # Persian / Dari fonts
    vazirmatn
  ];

  i18n.defaultLocale = "en_US.UTF-8";
}
