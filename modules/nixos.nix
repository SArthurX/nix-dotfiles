{ pkgs, lib, username, hostname, ... }: {
  imports = lib.optional (builtins.pathExists ../hardware-configuration.nix) ../hardware-configuration.nix;

  networking.hostName = hostname;
  networking.networkmanager.enable = true;

  nix = {
    optimise.automatic = true;
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
    };
  };

  nixpkgs.config.allowUnfree = true;

  # Graphics & Audio (PipeWire)
  hardware.graphics.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # Hyprland Wayland Compositor (packages ready; add custom config later)
  programs.hyprland.enable = true;

  environment.systemPackages = with pkgs; [
    # Hyprland & Wayland desktop essentials
    rofi
    waybar
    dunst
    awww
    wl-clipboard
    grim
    slurp
    pavucontrol
    networkmanagerapplet

    # Shared dev & desktop apps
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
  ];

  fonts.packages = with pkgs; [
    meslo-lgs-nf
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  programs.zsh.enable = true;
  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "video" "audio" ];
  };

  system.stateVersion = "25.11";
}
