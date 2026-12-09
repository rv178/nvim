{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nvf = {
      url = "github:rv178/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};

          mkNeovim =
            isMaximal:
            (inputs.nvf.lib.neovimConfiguration {
              inherit pkgs;
              modules = [ ./config ];

              extraSpecialArgs = {
                inherit isMaximal;
              };
            }).neovim;
        in
        rec {
          minimal = mkNeovim false;
          maximal = mkNeovim true;
          default = maximal;
        }
      );
    };
}
