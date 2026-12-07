{ pkgs, ... }:

{
  systemd.user.services.niri-wallpaper = {
    Unit = {
      Description = "Niri wallpaper";
      PartOf = [ "niri.service" ];
      BindsTo = [ "niri.service" ];
      After = [ "niri.service" ];
      StartLimitIntervalSec = 30;
      StartLimitBurst = 5;
    };

    Service = {
      ExecStart = "${pkgs.swaybg}/bin/swaybg -i ${./wallpaper.png} -m fill";
      Restart = "on-failure";
      RestartSec = 2;
    };

    Install.WantedBy = [ "niri.service" ];
  };
}
