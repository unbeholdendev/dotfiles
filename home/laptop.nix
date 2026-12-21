{ config, pkgs, ... }:
{
  imports = [
    ./common.nix
    ./dictate.nix
    ./dots.nix
    ./foot.nix
    ./mime.nix
    ./mpv.nix
    ./niri.nix
    ./noctalia.nix
    ./nvim.nix
    ./ssh.nix
    ./theme.nix
    ./yazi.nix
    ./zsh.nix
  ];

  home.packages = with pkgs; [
    age
    ansible
    dbeaver-bin
    ddcutil
    firefox
    fluxcd
    git
    jq
    kubectl
    libnotify
    libreoffice
    loupe
    opentofu
    playerctl
    signal-desktop
    slack
    sops
    sparrow
    (t3code.override { enableCodex = false; })
    talosctl
    thunderbird
    tor-browser
    ungoogled-chromium
    unzip
    wl-clipboard
    zip
  ];

  home.sessionVariables = {
    DOTFILES_SHOW_HOST = "0";
    KUBECONFIG = "${config.home.homeDirectory}/talos/dion/kubeconfig";
    TALOSCONFIG = "${config.home.homeDirectory}/talos/dion/talosconfig";
  };

  home.pointerCursor = {
    enable = true;
    package = pkgs.adwaita-icon-theme;
    name = "Adwaita";
  };

  home.username = "pycan";
  home.homeDirectory = "/home/pycan";

  home.file."nas".source = config.lib.file.mkOutOfStoreSymlink "/mnt/nas";

  programs.home-manager.enable = true;
}
