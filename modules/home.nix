{ config, pkgs, lib, ... }:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  copyCmd = if isDarwin then "pbcopy" else "wl-copy";
in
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

    sesh

    #arduino-ide

    discord
    #spotify
  ] ++ lib.optionals isDarwin [
    qemu_riscv_mini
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

  programs.tmux = {
    enable = true;
    prefix = "C-a";
    baseIndex = 1;
    escapeTime = 0;
    focusEvents = true;
    historyLimit = 10000;
    keyMode = "vi";
    mouse = true;
    terminal = "tmux-256color";
    extraConfig = ''
      # True color & Ghostty passthrough
      set -ag terminal-overrides ",xterm-ghostty:RGB,xterm-256color:RGB"
      set -g allow-passthrough on
      set -g set-clipboard on
      set -g detach-on-destroy off
      set -g renumber-windows on
      setw -g pane-base-index 1
      set -g status-position bottom
      set -g status-interval 5
      set -g status-justify left

      # Prefix & splits (keep current directory)
      unbind %
      unbind '"'
      bind C-a send-prefix
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"
      bind r source-file ~/.config/tmux/tmux.conf \; display-message " ◈ tmux reloaded "

      # Vim-style pane navigation & resizing
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R
      bind -r H resize-pane -L 5
      bind -r J resize-pane -D 5
      bind -r K resize-pane -U 5
      bind -r L resize-pane -R 5

      # Vi copy mode -> system clipboard
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi y send -X copy-pipe-and-cancel "${copyCmd}"

      # Sesh floating session picker (prefix + T)
      bind T display-popup -E -w 78% -h 68% -b rounded -T " ◈ SESH " "sesh connect \"\$(sesh list --icons | fzf --ansi --no-sort --prompt='⚡ ' --header='  ^a all  ^t tmux  ^z zoxide  ^x kill' --bind='tab:down,btab:up' --bind='ctrl-a:change-prompt(⚡ )+reload(sesh list --icons)' --bind='ctrl-t:change-prompt( )+reload(sesh list -t --icons)' --bind='ctrl-z:change-prompt( )+reload(sesh list -z --icons)' --bind='ctrl-x:execute(tmux kill-session -t {2..})+change-prompt(⚡ )+reload(sesh list --icons)' --preview-window='right:55%' --preview='sesh preview {}')\""

      # Lazygit floating popup (prefix + g)
      bind g display-popup -E -w 88% -h 86% -b rounded -T " 󰊢 LAZYGIT " -d "#{pane_current_path}" "lazygit"

      # Load live theme-synced capsule status bar
      if-shell "[ -f ~/.config/tmux/theme.conf ]" "source-file ~/.config/tmux/theme.conf"
    '';
  };

  xdg.configFile."sesh/sesh.toml".text = ''
    [default_session]
    preview_command = "eza --all --git --icons --color=always {}"

    [[session]]
    name = "nix-darwin"
    path = "~/.config/nix-darwin"
    startup_command = "nvim"
  '';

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

      s() {
        local session
        session=$(sesh list --icons | fzf \
          --ansi --no-sort --border=rounded --border-label=" ◈ SESH " \
          --prompt="⚡ " --header="  ^a all  ^t tmux  ^z zoxide  ^x kill" \
          --bind="tab:down,btab:up" \
          --bind="ctrl-a:change-prompt(⚡ )+reload(sesh list --icons)" \
          --bind="ctrl-t:change-prompt( )+reload(sesh list -t --icons)" \
          --bind="ctrl-z:change-prompt( )+reload(sesh list -z --icons)" \
          --bind="ctrl-x:execute(tmux kill-session -t {2..})+change-prompt(⚡ )+reload(sesh list --icons)" \
          --preview-window="right:55%" \
          --preview="sesh preview {}")
        [[ -n "$session" ]] && sesh connect "$session"
      }
    '';

    plugins = [
	  {
		  name = "powerlevel10k";
		  src = pkgs.zsh-powerlevel10k;
		  file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
    }
    {
		  name = "powerlevel10k-config";
		  src = ../zsh/p10k-config;
		  file = ".p10k.zsh";
    }
    {
      name = "zsh-vscode";
      src = ../zsh/plugins/zsh-vscode;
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

	    darwin-re="$HOME/.config/nix-darwin/install.sh";
      nix-re="$HOME/.config/nix-darwin/install.sh";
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
    enable = isDarwin;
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

  programs.kitty = {
    enable = !isDarwin;
    font = {
      name = "MesloLGS NF";
      size = 13;
    };
    settings = {
      background_opacity = "0.82";
      window_padding_width = 10;
      hide_window_decorations = true;
      confirm_os_window_close = 0;
      enable_audio_bell = false;
    };
  };

  home.sessionVariables.EDITOR = "nvim";
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/nix-darwin/nvim";

  # Auto-initialize default theme files on a fresh machine
  home.activation.initTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -f "$HOME/.config/sketchybar_theme" ] && [ -x "$HOME/.config/nix-darwin/scripts/theme-switch.sh" ]; then
      $DRY_RUN_CMD "$HOME/.config/nix-darwin/scripts/theme-switch.sh" cyberpunk
    fi
  '';
}
