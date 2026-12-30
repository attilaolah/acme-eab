{
  lib,
  buildGoLatestModule,
  version ? "dirty",
}:
buildGoLatestModule {
  pname = "acme-eab";
  inherit version;

  src = ./.;
  vendorHash = "sha256-SfOzelFFeAoKHriukJe6eXAoodn6FrcOYLqjWBJO6Uo=";

  subPackages = ["cmd/acme-eab"];

  # Disable CGO to produce a static binary on Linux.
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
}
