{
  lib,
  pkgs,
  theme,
  ...
}:
let
  fontDefinitions = import ../assets/fonts/fonts.nix { inherit pkgs; };
  isFontEnabled = fontDef: fontDef ? enable && fontDef.enable == true;

  getFontPackages =
    fontDef:
    let
      mainPackage = lib.optional (fontDef.package != null) fontDef.package;
      extraPackages = fontDef.extraPackages or [ ];
    in
    mainPackage ++ extraPackages;

  collectEnabledFonts =
    categoryFonts:
    lib.pipe categoryFonts [
      (lib.filterAttrs (_: isFontEnabled))
      (lib.mapAttrsToList (_: getFontPackages))
      lib.flatten
    ];

  enabledFontPackages = lib.pipe fontDefinitions [
    (lib.mapAttrsToList (_: collectEnabledFonts))
    lib.flatten
  ];
in
{
  fonts.fontconfig.enable = true;
  home.packages = enabledFontPackages ++ [ pkgs.rhodium-fonts ];

  # Make the rice font the preferred face for the generic `monospace` family, so
  # programs that never name a family (GTK apps, unconfigured terminals) pick it
  # up too. `Symbols Nerd Font Mono` stays behind it as the icon fallback, and
  # fontconfig still falls through to any font that carries a missing glyph.
  home.file.".config/fontconfig/conf.d/99-rhodium-fonts.conf".text = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <alias>
        <family>monospace</family>
        <prefer>
          <family>${theme.fonts.fontFamilyMono}</family>
          <family>Symbols Nerd Font Mono</family>
        </prefer>
      </alias>
    </fontconfig>
  '';

  # NOTE: List all installed fonts for debugging
  home.file.".local/share/fonts-installed.txt".text =
    let
      enabledFontsList = lib.pipe fontDefinitions [
        (lib.mapAttrsToList (
          categoryName: categoryFonts:
          lib.pipe categoryFonts [
            (lib.filterAttrs (_: isFontEnabled))
            (lib.mapAttrsToList (fontName: fontDef: "${categoryName}/${fontName}: ${fontDef.name}"))
          ]
        ))
        lib.flatten
        (lib.concatStringsSep "\n")
      ];
    in
    "# Installed Fonts\n# Generated automatically\n\n${enabledFontsList}\n";
}
