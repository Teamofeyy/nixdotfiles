{lib, pkgs, ...}: {
  imports = [
    ../../modules/home-manager/users/tim
    ../../modules/home-manager/features/desktop/noctalia-university-schedule
    ../../modules/home-manager/features/desktop/session-restore.nix
  ];

  home.packages = with pkgs; [
    docker-compose
    onlyoffice-desktopeditors
  ];

  xdg.mimeApps = {
    defaultApplicationPackages = [pkgs.onlyoffice-desktopeditors];
    defaultApplications."text/plain" = lib.mkBefore ["onlyoffice-desktopeditors.desktop"];
  };

  programs.yazi.settings = {
    opener.onlyoffice = [
      {
        run = "${lib.getExe pkgs.onlyoffice-desktopeditors} %s";
        desc = "ONLYOFFICE";
        orphan = true;
      }
    ];

    open.prepend_rules = [
      {
        # MIME detection can see zipped office documents as archives.
        url = "*.{${lib.concatStringsSep "," [
          "doc,docm,docx,dotm,dotx,fodt,odt,ott,pages,rtf,stw,sxw,wps,wpt"
          "csv,et,ett,fods,numbers,ods,ots,sxc,tsv,xls,xlsb,xlsm,xlsx,xlt,xltm,xltx"
          "dps,dpt,fodp,odg,odp,otp,potm,potx,pps,ppsm,ppsx,ppt,pptm,pptx,sxi"
          "djv,djvu,epub,fb2,hwp,markdown,md,mkd,oxps,pdf,txt,vsdm,vsdx,vssm,vssx,vstm,vstx,xps"
        ]}}";
        use = ["onlyoffice" "reveal"];
      }
      {
        mime = "application/{msword-template,vnd.apple.keynote,vnd.ms-powerpoint}";
        use = ["onlyoffice" "reveal"];
      }
    ];
  };
}
