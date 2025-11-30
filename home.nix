{ config, pkgs, usernameGiven, ... }:

let
  nixDotsDirectory = "${config.home.homeDirectory}/.nixdots";
in

{
  home.username = "${usernameGiven}";
  home.homeDirectory = "/home/${config.home.username}";
  home.stateVersion = "25.05"; # Please read the comment before changing.
  
  # The home.packages option allows you to install Nix packages into your
  # environment.
      home.packages = with pkgs; [
      # These packages are needed for language servers on neovim.
      python3
	  python311Packages.pip
	  nodejs
	  rustc
	  cargo
	  gnumake # needed for emacs vterm
	  libtool # read above
      ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    "${config.home.homeDirectory}/.config/emacs/config.org".source = ./configs/emacs/config.org;
    "${config.home.homeDirectory}/.config/emacs/init.el".source = ./configs/emacs/init.el;
    "${config.home.homeDirectory}/.config/nvim/init.lua".source = ./configs/nvim/init.lua;
    "${config.home.homeDirectory}/.config/nvim/lua".source = ./configs/nvim/lua; 
    "${config.home.homeDirectory}/Pictures/mwall.jpg".source = ./configs/mwall.jpg; # wallpaper
    "${config.home.homeDirectory}/.config/hypr/hyprland.conf".source = ./configs/hypr/hyprland.conf;
  };

  imports = [
     ./programs/starship.nix
     (import ./programs/fish.nix { inherit config pkgs nixDotsDirectory; }) # Programs that need access to the dotfiles directory will need this.
     ./programs/fastfetch.nix
     ./programs/dunst.nix
     ./programs/rofi.nix
     ./programs/alacritty.nix
     ./programs/waybar.nix
     ./programs/hyprlock.nix
     ./programs/hyprpanel.nix
  ];

  home.sessionVariables = {
      EDITOR = "nvim";
      XDG_DATA_HOME = "${config.home.homeDirectory}/.local/share";
      XDG_CONFIG_HOME = "${config.home.homeDirectory}/.config";
      XDG_STATE_HOME = "${config.home.homeDirectory}/.local/state";
      XDG_CACHE_HOME = "${config.home.homeDirectory}/.cache";
      XCURSOR_THEME = "capitaine-cursors-white";
      XCURSOR_SIZE = "24";
      NIX_CONFIG_HOME = "${nixDotsDirectory}";

      # XDG NINJA
      # Bash
      HISTFILE = "$XDG_STATE_HOME/bash/history";
      # Cargo
      CARGO_HOME = "$XDG_DATA_HOME/cargo";
      # NPM
      NPM_CONFIG_INIT_MODULE = "$XDG_CONFIG_HOME/npm/config/npm-init.js";
      NPM_CONFIG_CACHE = "$XDG_CACHE_HOME/npm";
      NPM_CONFIG_TMP="$XDG_RUNTIME_DIR/npm";

      HYPRLAND_DEBUG="full_cm_pronto=true";
  };

  gtk = {
      enable = true;
      theme = {
	  package = pkgs.orchis-theme;
	  name = "Orchis-Purple-Dark";
      };
      iconTheme = {
	  package = pkgs.tela-icon-theme;
	  name = "Tela-purple-dark";
      };
      font.name = "Ubuntu Sans";
  };

  # fcitx5 is a method of managing keyboards, an alternative to ibus. Allows me to use openbangla (Bangla) keyboard.
  i18n.inputMethod = {
      enable = true;
      type = "fcitx5";

      fcitx5 = {
	  addons = with pkgs; [
	      fcitx5-gtk
		  qt6Packages.fcitx5-configtool
		  fcitx5-openbangla-keyboard
		  fcitx5-m17n
	  ];
	  waylandFrontend = true;
      };
  };

# Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
