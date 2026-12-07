{ pkgs, ... }:

{
  home.packages = [
    pkgs.swayidle
    pkgs.swaylock
  ];

  xdg.configFile = {
    "swayidle/config".source = ./swayidle.conf;
    "swaylock/config".source = ./swaylock.conf;
  };
}
