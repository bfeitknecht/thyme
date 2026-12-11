{
  # The tools for this repository: `nix develop`, or direnv (`.envrc`).
  description = "thyme: Typst package (static sites and blogs)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
            }
          )
        );
      # One formatter per file type (treefmt.toml). `nix fmt`, `just fmt`, CI
      # and Zed's format on save all run this, so the output is the same.
      treefmt =
        pkgs:
        pkgs.writeShellApplication {
          name = "treefmt";
          runtimeInputs = [
            pkgs.typstyle
            pkgs.nixfmt
            pkgs.prettier
            pkgs.taplo
            pkgs.just
            pkgs.ruff
          ];
          text = ''exec ${pkgs.lib.getExe pkgs.treefmt} "$@"'';
        };
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = [
            (treefmt pkgs)
            pkgs.typst
            pkgs.just
            pkgs.typos
            # `just submit`
            pkgs.gh
            # `just lint`
            pkgs.ruff
            # `just test`: the Python checks of the HTML output
            pkgs.python3
          ];
          # The fonts of the default theme: STIX Two and Commit Mono.
          TYPST_FONT_PATHS = "${pkgs.stix-two}/share/fonts:${pkgs.commit-mono}/share/fonts";
        };
      });
      formatter = forAllSystems treefmt;
    };
}
