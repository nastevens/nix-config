# Configuration for the Nix project's devShell

{ inputs, ... }:
let
  hooks = [
    "nixfmt"

    # TODO: fix issues and add these checks
    # "deadnix"
    # "statix"
  ];
in
{
  imports = [
    # Automatically wires `nix fmt` and `nix flake check`
    inputs.git-hooks.flakeModule
  ];
  perSystem = { pkgs, ... }: {
    devShells.default = pkgs.mkShell {
      name = "nixos-config-shell";
      meta.description = "Dev environment for nixos-config";
      packages = with pkgs; [
        just
      ];
    };
    pre-commit.settings.hooks = builtins.listToAttrs (
      map (name: {
        name = name;
        value = {
          enable = true;
        };
      }) hooks
    );
  };
}
