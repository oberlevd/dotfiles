{ pkgs, ... }:

{
  home.packages = [
    pkgs.satty

    (pkgs.writeShellApplication {
      name = "niri-screenshot-edit";

      runtimeInputs = [
        pkgs.coreutils
        pkgs.xdg-user-dirs
        pkgs.grim
        pkgs.slurp
        pkgs.satty
        pkgs.wl-clipboard
      ];

      text = builtins.readFile ./annotate.sh;
    })
  ];
}
