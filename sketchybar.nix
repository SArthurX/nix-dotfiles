{ ... }: {
  services.sketchybar = {
    enable = true;
    config = ''
      source $HOME/.config/nix-darwin/sketchybar/sketchybar.sh
    '';
  };
}
