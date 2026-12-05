{ config, pkgs, ... }:


{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "hao";
  home.homeDirectory = "/home/hao";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "25.11"; # Please read the comment before changing.

  nixpkgs.config.allowUnfree = true;

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
    nixfmt
    # nixd
    nil
    neovim
    unzip # mason: 解压 zip 包（修 stylua 等安装失败）
    gcc # nvim-treesitter: tree-sitter build 通过 cc 编译 parser
    lazygit # LazyVim git UI（<leader>gg）
    yazi
    pnpm
    rustup
    ripgrep
    fd
    tree-sitter
    fastfetch
    tree
    nodejs
    bun
    claude-code
    python3
    perf
    dig
    cloudflared
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
    # Point at the live repo dir (not ./nvim) so lazy.nvim can write
    # lazy-lock.json back into the repo. The store copy would be read-only.
    ".config/nvim".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/.config/home-manager/nvim";
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/hao/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    RUSTUP_DIST_SERVER = "https://rsproxy.cn";
    RUSTUP_UPDATE_ROOT = "https://rsproxy.cn/rustup";
    EDITOR = "${pkgs.neovim}/bin/nvim";
    DUCKDB_LIB_DIR = "$HOME/libduckdb";
    DUCKDB_INCLUDE_DIR = "$HOME/libduckdb";
    LD_FALLBACK_LIBRARY_PATH = "$HOME/libduckdb";
    BUN_INSTALL = "$HOME/.bun";
    LIBGL_ALWAYS_SOFTWARE="1";
    WRY_USE_HTTPS_SCHEME="false";
  };

  home.sessionPath = [
    "$HOME/.cargo/bin"
    "$HOME/.bun/bin"
    "$HOME/.local/share/pnpm/bin"
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.zellij.enable = true;

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    initContent = ''
      bindkey -e

      y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
          builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
      }

      # DUCKDB_* / LD_FALLBACK_LIBRARY_PATH are exported by hm-session-vars.sh
      # (sourced from ~/.zshenv and ~/.zprofile), so no duplicates here.
    '';
  };

  programs.jujutsu = {
    enable = true;
  };

  xdg.configFile."jj/config.toml".text = builtins.readFile ./jj/config.toml;

  programs.starship.enable = true;
  programs.bottom.enable = true;
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "hao";
        email = "hao@hao.com";
      };
    };
  };
}
