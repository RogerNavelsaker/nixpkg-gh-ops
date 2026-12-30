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
              rev = "6a4c53409ddb9489cabbf8f49ac406ae199487d5";
              hash = "sha256-yqaXsOlqt90nQpnNfNEfbUGUQG5OaN7Ed9JDEb3kAyI=";
            };
            cargoHash = "sha256-4AEvbkXWGNd6XOxGGN+PzUegkGikaq3eow2eSUILf9g=";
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
