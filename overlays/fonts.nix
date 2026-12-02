{ inputs, ... }:
final: prev: {
  # ───────────────────────────────────────────────────────────────────────────
  # rhodium-fonts
  # ───────────────────────────────────────────────────────────────────────────
  # Upstream Rhodium built this from a PRIVATE flake input (`iridium-rh`) that
  # shipped Berkeley Mono (paid, commercial) + Server Mono. That made the repo
  # unbuildable for anyone without access to that private repo.
  #
  # We replace it with a FREE (SIL OFL) Nerd Font so the system builds anywhere.
  # The font family name used across the configs is "IoskeleyMono Nerd Font".
  #
  # Ioskeley Mono is Berkeley Mono's free look-alike. It lives in
  # `nixpkgs-unstable` (NOT in the pinned 25.11 nixpkgs), hence the explicit
  # input reference. Available variants: normal-NF, normal-term-NF (terminal
  # metrics), condensed-NF, semiCondensed-NF, plus -NL (no ligatures) variants.
  #
  # Want a different one? Any `pkgs.nerd-fonts.*` attr works, e.g.:
  #   prev.nerd-fonts.maple-mono
  #   prev.nerd-fonts.iosevka
  #   prev.nerd-fonts.commit-mono
  # Remember to also update the font-family strings (search "IoskeleyMono Nerd Font").
  # ───────────────────────────────────────────────────────────────────────────
  rhodium-fonts = inputs.nixpkgs-unstable.legacyPackages.${prev.system}.ioskeley-mono.normal-NF;
}
