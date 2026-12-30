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
              rev = "eeaae1cb85d3fb1b3334501bf91ce27eb2d12b17";
              hash = "sha256-Iziq9y3aQbKPFUJf11Opj95XdCZa32tFZjcTGEEky98=";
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
