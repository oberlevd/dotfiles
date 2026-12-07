{ pkgs, ... }:

{
  home.packages = [
    pkgs.mako
    pkgs.libnotify
  ];

  xdg.configFile."mako/config".source = ./config;
}
