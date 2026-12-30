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
  in {
    packages = forAllSystems (system: let
      pkgs = import nixpkgs {inherit system;};
    in rec {
      acme-eab = pkgs.buildGoLatestModule {
        pname = "acme-eab";
        version = self.shortRev or self.dirtyShortRev or "dirty";

        src = ./.;
        vendorHash = "sha256-gMwKX6rwKia4+hhbMJrJLhXidT47JGsd0//fyBemRVA=";

        subPackages = ["cmd/acme-eab"];

        env.CGO_ENABLED = 0;

        ldflags = [
          "-s"
          "-w"
        ];

        meta = {
          description = "Manage Smallstep ACME External Account Binding credentials in the Step CA database";
          homepage = "https://github.com/attilaolah/acme-eab";
          license = lib.licenses.mit;
          mainProgram = "acme-eab";
          sourceProvenance = [lib.sourceTypes.fromSource];
        };
      };

      default = acme-eab;
    });

    overlays.default = _final: prev: {
      acme-eab = self.packages.${prev.stdenv.hostPlatform.system}.acme-eab;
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
