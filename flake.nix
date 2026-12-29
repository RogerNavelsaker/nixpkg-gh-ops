{
  description = "gh-ops: Fast GitHub CLI companion for multi-repo CI assessment, PR triage, and safe PR shipping";

  nixConfig = {
    extra-substituters = [ "https://cache.nixos.org" "https://rogernavelsaker.cachix.org" ];
    extra-trusted-public-keys = [ "rogernavelsaker.cachix.org-1:n1DtzMNhA9Rz4Kg3xlXOi/KceULu8VrMbs9WXyMFQNQ=" ];
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packagesFor = system:
        let
          pkgs = import nixpkgs { inherit system; };
          gh-ops = pkgs.rustPlatform.buildRustPackage {
            pname = "gh-ops";
            version = "0.1.0";
            src = pkgs.fetchFromGitHub {
              owner = "RogerNavelsaker";
              repo = "gh-ops";
              rev = "671a405af0f8b5eecd1c92a6854d6800fd20259c";
              hash = "sha256-qfu9zHaBx63TYpUbEj1acgpra11qoIm130bvKnH1W+0=";
            };
            cargoHash = "sha256-LPPylRdac12EKCnYzUivlGkjLuPgwuwFM2SjtkbAiUs=";
            meta = {
              description = "Fast GitHub CLI companion for multi-repo CI assessment, PR triage, and safe PR shipping";
              license = with pkgs.lib.licenses; [ mit asl20 ];
              mainProgram = "gh-ops";
            };
          };
        in { inherit gh-ops; };
    in {
      packages = forAllSystems (system: packagesFor system // { default = (packagesFor system).gh-ops; });
      apps = forAllSystems (system: {
        default = { type = "app"; program = "${(packagesFor system).gh-ops}/bin/gh-ops"; };
        gh-ops = { type = "app"; program = "${(packagesFor system).gh-ops}/bin/gh-ops"; };
      });
      checks = forAllSystems (system: packagesFor system);
    };
}
