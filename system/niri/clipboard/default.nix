{ pkgs, ... }:

{
  home.packages = [
    pkgs.cliphist

    (pkgs.writeShellApplication {
      name = "niri-clipboard";

      runtimeInputs = [
        pkgs.cliphist
        pkgs.fuzzel
        pkgs.wl-clipboard
      ];

      text = builtins.readFile ./clipboard.sh;
    })
  ];
}
