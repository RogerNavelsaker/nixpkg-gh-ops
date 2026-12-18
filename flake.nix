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
              rev = "db5ed07";
              hash = "sha256-aZEqRa428yfdYsm1eBtEUnyV+An66bApO+OL196Hmg0=";
            };
            cargoHash = "sha256-CXoAv4q6n46PdYXQNIkn8f9o9WTkBF7JZQLDskz+t+Y=";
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
