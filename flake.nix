{
  description = "Kompou CLI for macOS and Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;

      # Renovate matches each release tag with the SHA-256 of its asset.
      sources = {
        aarch64-darwin = {
          platform = "macos-universal";
          tag = "v1.3.4";
          sha256 = "aa9849a6e5fa91fcbfa57d1b53cbc02735193edb2da46def7e5469199cdd94fa";
        };
        aarch64-linux = {
          platform = "linux-arm64";
          tag = "v1.3.4";
          sha256 = "20420da33ba0aeb24531d70edb60901abe3bfd628386a830fe090975172f9091";
        };
        x86_64-linux = {
          platform = "linux-x64";
          tag = "v1.3.4";
          sha256 = "f7eaff2f8151838de711c0e42974cf6125f4479c42178418738850a5f53bcbf0";
        };
      };
      tags = lib.unique (lib.catAttrs "tag" (lib.attrValues sources));
    in
    assert lib.assertMsg (builtins.length tags == 1) "All platforms must use the same Kompou release";
    {
      packages = lib.genAttrs (builtins.attrNames sources) (
        system:
        let
          kompou = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { inherit sources; };
        in
        {
          inherit kompou;
          default = kompou;
        }
      );

      checks = lib.mapAttrs (_: packages: { inherit (packages) kompou; }) self.packages;
    };
}
