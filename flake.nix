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
    host = if builtins.pathExists ./host.nix then import ./host.nix else import ./host.nix.example;
    inherit (host) username hostname system;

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
      
      fonts.packages = [ pkgs.meslo-lgs-nf ];

      #services.nix-daemon.enable = true;
      system.primaryUser = username;
      system.defaults.NSGlobalDomain._HIHideMenuBar = true;
      nix = {
        optimise.automatic = true;
        settings = {
          experimental-features = "nix-command flakes";
        };
      };
      users.users.${username}.home = "/Users/${username}";
      programs.zsh.enable = true;

      system.configurationRevision = self.rev or self.dirtyRev or null;

      system.stateVersion = 4;

      nixpkgs = {
        hostPlatform = system;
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
    darwinConfigurations.${hostname} = nix-darwin.lib.darwinSystem {
      inherit system;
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
          home-manager.users.${username} = import ./home.nix;
        }
      ];
    };

    darwinPackages = self.darwinConfigurations.${hostname}.pkgs;
  };
}
