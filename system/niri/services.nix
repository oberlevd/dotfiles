{ pkgs, ... }:

let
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
      };

      Install.WantedBy = [ "niri.service" ];
    };
in
{
  systemd.user.services = {
    niri-waybar = mkNiriService "Niri status bar" "${pkgs.waybar}/bin/waybar";
    niri-mako = mkNiriService "Niri notification daemon" "${pkgs.mako}/bin/mako";

    niri-polkit =
      mkNiriService
        "Niri authentication agent"
        "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
  };
}
