{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  niriComputerUse = inputs.niri-computer-use.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or []) ++ [pkgs.makeWrapper];
    postFixup =
      (old.postFixup or "")
      + ''
        wrapProgram "$out/bin/niri-computer-use" --prefix PATH : ${lib.makeBinPath [pkgs.grim pkgs.libnotify]}
      '';
  });
  codex = lib.getExe pkgs.unstablePkgs.codex;
in {
  imports = [
    ../../modules/home-manager/users/tim
    ../../modules/home-manager/features/desktop/noctalia-university-schedule
    ../../modules/home-manager/features/desktop/session-restore.nix
  ];

  home.packages = with pkgs; [
    docker-compose
    niriComputerUse
    onlyoffice-desktopeditors
  ];

  home.activation.registerNiriComputerUse = lib.hm.dag.entryAfter ["installPackages"] ''
    if ! ${codex} mcp get niri-computer-use >/dev/null 2>&1; then
      run ${codex} mcp add niri-computer-use -- ${lib.escapeShellArg "${config.home.profileDirectory}/bin/niri-computer-use"} serve
    fi
  '';

  home.file.".agents/skills/niri-computer-use".source = "${niriComputerUse}/share/niri-computer-use/skills/niri-computer-use";

  programs.niri.settings.binds."Mod+Shift+Escape" = {
    allow-inhibiting = false;
    allow-when-locked = true;
    repeat = false;
    hotkey-overlay.title = "Stop niri-computer-use";
    action.spawn = [(lib.getExe niriComputerUse) "stop"];
  };

  xdg = {
    configFile."niri-computer-use/policy.toml".text = ''
      [[preset]]
      name = "zen"
      argv = [${builtins.toJSON (lib.getExe config.programs.zen-browser.package)}]
      app_id = "zen-beta"
    '';

    dataFile."applications/extract-zip-here.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Extract ZIP Here
      Exec=${lib.getExe pkgs.file-roller} --extract-here %U
      MimeType=application/zip;
      NoDisplay=true
    '';

    mimeApps = {
      defaultApplicationPackages = [pkgs.onlyoffice-desktopeditors];
      defaultApplications = {
        "application/zip" = ["extract-zip-here.desktop"];
        "text/plain" = lib.mkBefore ["onlyoffice-desktopeditors.desktop"];
      };
    };
  };
}
