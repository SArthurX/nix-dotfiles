{ pkgs, ... }:
let
  luaPkg = pkgs.lua5_5;
in
{
  fonts.packages = [ pkgs.sketchybar-app-font ];

  services.sketchybar = {
    enable = true;
    extraPackages = [
      luaPkg
      pkgs.sketchybar-app-font
    ];
    config = ''
      export LUA_CPATH="${pkgs.sbarlua}/lib/lua/${luaPkg.luaversion}/?.so;;"
      export LUA_PATH="$HOME/.config/nix-darwin/sketchybar/?.lua;$HOME/.config/nix-darwin/sketchybar/?/init.lua;${pkgs.sketchybar-app-font}/lib/sketchybar-app-font/?.lua;;"
      exec ${luaPkg}/bin/lua "$HOME/.config/nix-darwin/sketchybar/init.lua"
    '';
  };
}
