{
  description = "MacOS nix-darwin Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nix-darwin, nixpkgs, home-manager }@inputs:
  let
    configuration = { pkgs, ... }: {
      environment.systemPackages = with pkgs;[
        #vscode-fhs

        python3
        uv
        rustc
        cargo
        wasm-pack
        nodejs

        hexo-cli
        obsidian
        
        vencord

        telegram-desktop
        raycast


      ];
      
      #services.nix-daemon.enable = true;
      system.primaryUser = "sx";      
      nix = {
        optimise.automatic = true;
        settings = {
          experimental-features = "nix-command flakes";
        };
      };
      users.users.sx.home = "/Users/sx";
      programs.zsh.enable = true;

      system.configurationRevision = self.rev or self.dirtyRev or null;

      system.stateVersion = 4;

      nixpkgs = {
        hostPlatform = "aarch64-darwin";
        overlays = import ./overlays.nix;
        config = {
          allowUnsupportedSystem = true;
          allowUnfree = true; 
          allowBroken = false;
        };
      };
      security.pam.services.sudo_local.touchIdAuth = true;
      services.skhd.enable = true;
    };
  in
  {
    darwinConfigurations."mbp" = nix-darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      modules = [
        configuration
        #(import ./homebrew.nix)
        (import ./yabai.nix)
        (import ./skhd.nix)
        (import ./sketchybar.nix)
        (import ./borders.nix)
        home-manager.darwinModules.home-manager {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.sx = import ./home.nix;
        }
      ];
    };

    darwinPackages = self.darwinConfigurations."mbp".pkgs;
  };
}
