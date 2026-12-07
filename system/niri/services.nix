{ lib, pkgs, ... }:

let
  runtimePath = lib.makeBinPath [
    pkgs.niri
    pkgs.swaylock
    pkgs.cliphist
    pkgs.wl-clipboard
  ];

  mkNiriService =
    description: command:
    {
      Unit = {
        Description = description;
        PartOf = [ "niri.service" ];
        BindsTo = [ "niri.service" ];
        After = [ "niri.service" ];

        StartLimitIntervalSec = 30;
        StartLimitBurst = 5;
      };

      Service = {
        ExecStart = command;
        Restart = "on-failure";
        RestartSec = 2;

        Environment = [
          "PATH=${runtimePath}:/run/current-system/sw/bin"
        ];
      };

      Install.WantedBy = [ "niri.service" ];
    };
in
{
  systemd.user.services = {
    niri-waybar = mkNiriService
      "Niri status bar"
      "${pkgs.waybar}/bin/waybar";

    niri-mako = mkNiriService
      "Niri notification daemon"
      "${pkgs.mako}/bin/mako";

    niri-polkit = mkNiriService
      "Niri authentication agent"
      "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";

    niri-idle = mkNiriService
      "Niri idle manager"
      "${pkgs.swayidle}/bin/swayidle -w";

    niri-clipboard-text = mkNiriService
      "Niri text clipboard history"
      "${pkgs.wl-clipboard}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store";

    niri-clipboard-image = mkNiriService
      "Niri image clipboard history"
      "${pkgs.wl-clipboard}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist store";
  };
}
