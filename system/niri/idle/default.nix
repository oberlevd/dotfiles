{ pkgs, ... }:

let
  lock = "${pkgs.swaylock}/bin/swaylock -f";
  niri = "${pkgs.niri}/bin/niri";
in
{
  programs.swaylock = {
    enable = true;

    settings = {
      color = "1e1e2e";
      font = "JetBrainsMono Nerd Font Mono";
      indicator-radius = 80;
      indicator-thickness = 8;
      show-failed-attempts = true;
    };
  };

  services.swayidle = {
    enable = true;
    systemdTargets = [ "niri.service" ];

    timeouts = [
      {
        timeout = 3600;
        command = lock;
      }
      {
        timeout = 3610;
        command = "${niri} msg action power-off-monitors";
        resumeCommand = "${niri} msg action power-on-monitors";
      }
    ];

    events = {
      before-sleep = lock;
      inherit lock;
    };
  };

  systemd.user.services.swayidle.Unit = {
    BindsTo = [ "niri.service" ];
    StartLimitIntervalSec = 30;
    StartLimitBurst = 5;
  };
}
