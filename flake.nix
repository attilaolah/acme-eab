{
  description = "Smallstep ACME EAB helper";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs";

  outputs = {
    self,
    nixpkgs,
    ...
  }: let
    inherit (nixpkgs) lib;

    systems = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-darwin"
      "x86_64-linux"
    ];

    forAllSystems = lib.genAttrs systems;

    version = self.shortRev or self.dirtyShortRev or "dirty";
  in {
    packages = forAllSystems (system: let
      pkgs = import nixpkgs {inherit system;};
      acme-eab = pkgs.callPackage ./package.nix {inherit version;};
    in {
      inherit acme-eab;
      default = acme-eab;
    });

    overlays.default = final: _prev: {
      acme-eab = final.callPackage ./package.nix {inherit version;};
    };

    devShells = forAllSystems (system: let
      pkgs = import nixpkgs {inherit system;};
    in {
      default = pkgs.mkShell {
        packages = with pkgs; [
          go
          gopls
        ];
      };
    });
  };
}
