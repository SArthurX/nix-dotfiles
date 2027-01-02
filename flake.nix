{
  description = "Cross-platform macOS (nix-darwin) & NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nix-darwin, nixpkgs, home-manager }:
  let
    inherit (import ./host.nix) username hostname system;
    isDarwin = nixpkgs.lib.hasSuffix "darwin" system;
  in
  nixpkgs.lib.optionalAttrs isDarwin {
    darwinConfigurations.${hostname} = nix-darwin.lib.darwinSystem {
      inherit system;
      specialArgs = { inherit self username system; };
      modules = [
        ./modules/darwin.nix
        ./modules/yabai.nix
        ./modules/skhd.nix
        ./modules/sketchybar.nix
        ./modules/borders.nix
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.${username} = import ./modules/home.nix;
        }
      ];
    };

    darwinPackages = self.darwinConfigurations.${hostname}.pkgs;
  }
  // nixpkgs.lib.optionalAttrs (!isDarwin) {
    nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit self username hostname system; };
      modules = [
        ./modules/nixos.nix
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.${username} = import ./modules/home.nix;
        }
      ];
    };
  };
}
