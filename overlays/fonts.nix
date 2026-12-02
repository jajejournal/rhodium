{ ... }:
let
  # ───────────────────────────────────────────────────────────────────────────
  # Ioskeley Mono — the rice font
  # ───────────────────────────────────────────────────────────────────────────
  # Upstream Rhodium built this from a PRIVATE flake input (`iridium-rh`) that
  # shipped Berkeley Mono (paid, commercial) + Server Mono, which made the repo
  # unbuildable for anyone without access to that repo. We replace it with a
  # FREE (SIL OFL 1.1) look-alike: Ioskeley Mono, built on Iosevka.
  #
  # Variant: Term + Nerd Font Mono (NFM), i.e. family "IoskeleyMonoTerm Nerd
  # Font Mono".
  #   * Term  → arrows, dashes and box drawing are drawn to fit one cell, so
  #             nothing overlaps the next character in a terminal.
  #   * NFM   → every glyph advances exactly one cell and the font reports
  #             "spacing=100" to fontconfig, i.e. it is a *strict* monospace
  #             face (font pickers and terminals that filter on that accept it).
  #   * NF    → includes the Nerd Fonts icon set (powerline, dev/file icons…).
  #
  # Why a pinned derivation instead of `inputs.nixpkgs-unstable`? That input
  # ships 2.0.0, which has no NFM variant and reports spacing=90 (not a true
  # monospace). NFM only exists from 2.2.0.
  #
  # Other builds available from the same release: IoskeleyMono-NerdFont.zip
  # (standard, not Term), *-NL-*.zip (no ligatures) and *-Term-*.zip (Term).
  # A packaged alternative once nixpkgs catches up:
  #   inputs.nixpkgs-unstable.legacyPackages.${prev.system}.ioskeley-mono.normal-NF
  #
  # Remember to also update the font-family strings (search "IoskeleyMonoTerm Nerd Font Mono").
  # ───────────────────────────────────────────────────────────────────────────
  version = "2.2.0";
in
final: prev:
let
  ioskeley-mono = prev.stdenvNoCC.mkDerivation {
    pname = "ioskeley-mono-term-nfmono";
    inherit version;

    src = prev.fetchurl {
      url = "https://github.com/ahatem/IoskeleyMono/releases/download/v${version}/IoskeleyMono-Term-NerdFont.zip";
      hash = "sha256-JcYBsaVh9zy7A2aTEUiGFFGpckY3GNJedr+Gn9PVR1Q=";
    };

    nativeBuildInputs = [ prev.unzip ];
    dontBuild = true;
    # The archive has two top-level dirs (Normal/, SemiCondensed/), so tell the
    # unpacker not to look for a single source root.
    sourceRoot = ".";

    installPhase = ''
      runHook preInstall
      install -d "$out/share/fonts/truetype"
      install -m444 Normal/IoskeleyMonoTermNerdFontMono-*.ttf \
        "$out/share/fonts/truetype/"
      runHook postInstall
    '';

    meta = {
      description = "Ioskeley Mono Term Nerd Font Mono — free Berkeley Mono look-alike (SIL OFL)";
      homepage = "https://github.com/ahatem/IoskeleyMono";
      license = prev.lib.licenses.ofl;
      platforms = prev.lib.platforms.all;
      sourceProvenance = [ prev.lib.sourceTypes.binaryNativeCode ];
    };
  };
in
{
  rhodium-fonts = ioskeley-mono;
}
