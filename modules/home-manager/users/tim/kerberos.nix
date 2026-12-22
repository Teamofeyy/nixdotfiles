{config, pkgs, ...}: let
  password = config.sops.secrets.kerberos-password.path;
in {
  sops.secrets.kerberos-password.mode = "0400";

  systemd.user.services.kerberos-ticket = {
    Unit = {
      Description = "Get an MDRGL Kerberos ticket";
      After = ["sops-nix.service"];
      ConditionFileNotEmpty = password;
    };
    Service = {
      Type = "oneshot";
      StandardInput = "file:${password}";
      ExecStart = "${pkgs.krb5}/bin/kinit t.marchenko@MDRGL.OIS";
    };
  };

  systemd.user.timers.kerberos-ticket = {
    Unit.Description = "Refresh the MDRGL ticket at login and every 12 hours";
    Timer = {
      OnStartupSec = "1min";
      OnCalendar = "*-*-* 06,18:00:00";
      Persistent = true;
    };
    Install.WantedBy = ["timers.target"];
  };
}
