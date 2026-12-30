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
              rev = "96c1f0ed5f9441172904fe8dcd443b93f3a95628";
              hash = "sha256-Xiv/4vIYWW5jn4/6/T5aw6FiF560ZEB+a0MQKZ/Vn3c=";
            };
            cargoHash = "sha256-Qh5e4LYgFEE6eNOF7WFFMQMQbTFbEvfXjE4pa0aNUBA=";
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
