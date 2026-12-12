{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.niri.homeModules.config
    inputs.zen-browser.homeModules.default
    inputs.noctalia.homeModules.default
    inputs.luciole.homeModules.default
    ./font.nix
    ./herdr.nix
    ./pavucontrol.nix
    ./playerctl.nix
    ./alacritty.nix
    ./niri
    ./zen-browser.nix
    ./vicinae.nix
    ./noctalia.nix
    ./luciole.nix
    ./zed.nix
    ./telegram.nix
    ./tmux.nix
    ./obsidian.nix
    ./anki.nix
    ./readest.nix
    #./opencodecl
  ];
  xdg = {
    mimeApps = {
      enable = true;

      defaultApplications = {
        "inode/directory" = ["dev.noctalia.luciole.desktop"];
      };

      associations.added = {
        "inode/directory" = ["dev.noctalia.luciole.desktop"];
      };
    };
    mime.enable = true;

    terminal-exec = {
      enable = true;

      settings = {
        default = [
          "alacritty.desktop"
        ];
      };
    };

    portal = {
      xdgOpenUsePortal = true;
      enable = true;
      extraPortals = [pkgs.xdg-desktop-portal-gnome]; # or whatever you use
      config = {
        niri = {
          default = [
            "gnome"
            "gtk"
          ];
        };
        common = {
          default = ["gtk"];
        };
      };
    };
  };

  home.packages = with pkgs; [
    wf-recorder
    wl-clipboard
    typst
  ];
}
