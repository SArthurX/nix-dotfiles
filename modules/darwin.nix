{ pkgs, self, username, system, ... }: {
  environment.systemPackages = with pkgs; [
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

  system.primaryUser = username;
  system.defaults.NSGlobalDomain._HIHideMenuBar = true;
  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = 4;

  nix = {
    optimise.automatic = true;
    settings = {
      experimental-features = "nix-command flakes";
    };
  };

  users.users.${username}.home = "/Users/${username}";
  programs.zsh.enable = true;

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
}
