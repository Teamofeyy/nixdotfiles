{ pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/common
    ../../modules/nixos/desktop
    ../../modules/nixos/physical.nix
    ../../modules/nixos/users/tim
    ../../modules/nixos/optional/systemd-boot.nix
    ../../modules/nixos/optional/docker.nix
    ../../modules/nixos/optional/throne.nix
  ];

  home-manager.users = {
    tim = import ./home.nix;
  };

  nixpkgs.config.allowUnfree = true;

  hardware.graphics.enable = true;

  networking = {
    hostName = "mdr-teamofey";

    extraHosts = ''
      127.0.0.1 example.com
    '';
  };

  security.krb5 = {
    enable = true;
    settings = {
      libdefaults = {
        default_realm = "MDRGL.OIS";
        dns_lookup_kdc = true;
        rdns = false;
      };
    };
  };

  environment.systemPackages = with pkgs; [
    samba
    glib.bin
  ];

  system.stateVersion = "25.05";
}
