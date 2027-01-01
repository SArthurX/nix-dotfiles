{ config, pkgs, lib, ... }:

{
  home.stateVersion = "25.11";

  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;

  home.packages = with pkgs; [
    #vscode-fhs
    neovim
    ripgrep
    fd
    lazygit
    tree-sitter
    #zellij
    #tigervnc
    


    btop
    fastfetch
    cmatrix
    cbonsai
    cava
    ffmpeg

    curl
    wget
    zip
    unzip
    jq
    tldr
    yazi

    tmux

    #arduino-ide

    discord
    #spotify

    qemu_riscv_mini
  ] ++ lib.optionals stdenv.hostPlatform.isDarwin [
    	cocoapods
    	m-cli
  ];

  
  programs.home-manager.enable = true;
  programs.zsh.enable = true;
  programs.bat.enable = true;
  programs.fzf = {
    enable = true;
    historyWidget.command = "";
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.eza = {
    enable = true;
    enableZshIntegration = true;
    icons = "auto";
    git = true;
  };

  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    flags = [ "--disable-up-arrow" ];
    settings = {
      style = "compact";
      inline_height = 18;
      show_preview = true;
    };
  };

  programs.delta = {
    enable = true;
    options = {
      side-by-side = true;
      line-numbers = true;
      navigate = true;
    };
  };

  programs.zsh = {
    autosuggestion.enable = true;
    enableCompletion = true;
    # enablesyntax-highlighting
	  autocd = true;
    initContent =
    ''
      export PATH="$HOME/.cargo/bin:$PATH"
      export PATH="$HOME/.rustup/toolchains/stable-aarch64-apple-darwin/bin:$PATH"

      ff() {
        local auto=0
        if [[ "''${1:-}" == "--auto" ]]; then
          auto=1
          shift
        fi
        local cols=''${COLUMNS:-$(tput cols 2>/dev/null || echo 100)}
        local lines=''${LINES:-$(tput lines 2>/dev/null || echo 30)}
        if (( cols >= 110 && lines >= 25 )); then
          fastfetch "$@"
        elif (( cols >= 58 && lines >= 18 )); then
          fastfetch --logo none "$@"
        elif (( auto == 0 )); then
          fastfetch --logo none --structure os:shell:memory:battery "$@"
        fi
      }

      if [[ -o interactive && -t 1 && -z "$TMUX" && -z "$NVIM" && "$TERM_PROGRAM" != "vscode" && "$SHLVL" -le 2 ]]; then
        ff --auto
      fi
    '';

    plugins = [
	  {
		  name = "powerlevel10k";
		  src = pkgs.zsh-powerlevel10k;
		  file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
    }
    {
		  name = "powerlevel10k-config";
		  src = ./zsh/p10k-config;
		  file = ".p10k.zsh";
    }
    {
      name = "zsh-vscode";
      src = ./zsh/plugins/zsh-vscode;
      file = "zsh-vscode.plugin.zsh";
    }
    ];
    
	  oh-my-zsh = {
		  enable = false;
		  theme = "darkblood";
	  };

    shellAliases = {
      vi="nvim";
      vim="nvim";
      
      py="python";
	    
      cserver="ssh sx@172.26.50.233";
      
      ys="yabai -m query --windows";

	    darwin-re="sudo darwin-rebuild switch --flake $HOME/.config/nix-darwin";
      theme="$HOME/.config/nix-darwin/scripts/theme-switch.sh";

      nix-esp="nix develop github:mirrexagon/nixpkgs-esp-dev#esp32-idf -c $SHELL";
	    idfr="idf.py build flash";
	    idfm="idf.py monitor";

	    reyab="pkill yabai;darwin-re";
	    sh-mv="ssh milkv";
      sh-ar="ssh arch";
	    nix-jk="nix-shell -p clang-tools git cppcheck 'aspellWithDicts (ps: [ ps.en ])' --command $SHELL";
    };

    historySubstringSearch = {
      enable = true;
      searchUpKey = [
        "^[[A"
	    ];
    };
  };

  programs.bat = {
    config = {
      theme = "OneHalfDark";
	  };
  };

  programs.ghostty = {
    enable = true;
    package = pkgs.ghostty-bin;
    enableZshIntegration = true;
    settings = {
      theme = "Catppuccin Macchiato";
      font-family = "MesloLGS NF";
      font-style = "Regular";
      font-size = 14;
      background-opacity = 0.78;
      background-blur = 20;
      macos-titlebar-style = "hidden";
      window-padding-x = 12;
      window-padding-y = 10;
      window-padding-balance = true;
      cursor-style = "block";
      custom-shader = "${config.home.homeDirectory}/.config/nix-darwin/ghostty/shaders/cursor_smear.glsl";
      custom-shader-animation = "always";
      config-file = "?${config.home.homeDirectory}/.config/ghostty/theme.conf";
    };
  };

  home.sessionVariables.EDITOR = "nvim";
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nix-darwin/nvim";
  
}
