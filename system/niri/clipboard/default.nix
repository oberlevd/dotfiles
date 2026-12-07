{ pkgs, ... }:

let
  storeClipboard = pkgs.writeShellApplication {
    name = "niri-clipboard-store";

    runtimeInputs = [
      pkgs.coreutils
      pkgs.util-linux
      pkgs.cliphist
    ];

    text = builtins.readFile ./store.sh;
  };

  mkClipboardWatcher = type: {
    Unit = {
      Description = "Niri ${type} clipboard history";
      PartOf = [ "niri.service" ];
      BindsTo = [ "niri.service" ];
      After = [ "niri.service" ];
      ConditionPathExists = "!%t/niri-clipboard/paused";
      StartLimitIntervalSec = 30;
      StartLimitBurst = 5;
    };

    Service = {
      ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --type ${type} --watch ${storeClipboard}/bin/niri-clipboard-store";
      Restart = "on-failure";
      RestartSec = 2;
    };

    Install.WantedBy = [ "niri.service" ];
  };
in
{
  home.packages = [
    pkgs.cliphist

    (pkgs.writeShellApplication {
      name = "niri-clipboard";

      runtimeInputs = [
        pkgs.coreutils
        pkgs.util-linux
        pkgs.systemd
        pkgs.libnotify
        pkgs.cliphist
        pkgs.fuzzel
        pkgs.wl-clipboard
      ];

      text = builtins.readFile ./clipboard.sh;
    })
  ];

  systemd.user.services = {
    niri-clipboard-text = mkClipboardWatcher "text";
    niri-clipboard-image = mkClipboardWatcher "image";
  };
}
