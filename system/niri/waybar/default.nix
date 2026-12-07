_:

{
  programs.waybar = {
    enable = true;
    systemd.enable = false;

    style = builtins.readFile ./style.css;

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 34;

      modules-left = [
        "niri/workspaces"
        "niri/window"
      ];

      modules-center = [
        "clock"
      ];

      modules-right = [
        "cpu"
        "memory"
        "pulseaudio"
        "network"
        "tray"
      ];

      "niri/workspaces" = {
        format = "{index}";
      };

      "niri/window" = {
        max-length = 40;
      };

      clock = {
        format = "{:%d.%m  %H:%M}";
        tooltip-format = "{:%A, %d %B %Y}";
      };

      cpu = {
        format = "CPU {usage}%";
        interval = 5;
      };

      memory = {
        format = "RAM {percentage}%";
        interval = 5;
      };

      pulseaudio = {
        format = "VOL {volume}%";
        format-muted = "MUTE";
        scroll-step = 5;
      };

      network = {
        format-wifi = "Wi-Fi {essid}";
        format-ethernet = "LAN";
        format-disconnected = "Offline";
        tooltip-format = "{ifname}: {ipaddr}";
      };

      tray = {
        spacing = 8;
      };
    };
  };
}
