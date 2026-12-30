{
  config,
  lib,
  pkgs,
  ...
}: let
  normalExtension = slug: {
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
    installation_mode = "normal_installed";
  };
in {
  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = lib.mkDefault true;
    nativeMessagingHosts = [pkgs.kdePackages.plasma-browser-integration];

    # These are defaults, not locked preferences. Changes made in Zen take
    # precedence and survive future Home Manager activations.
    extraPrefs = ''
      defaultPref("zen.workspaces.continue-where-left-off", true);
      defaultPref("zen.urlbar.behavior", "float");
      defaultPref("zen.welcome-screen.seen", true);
      defaultPref("browser.startup.homepage", "about:blank");
      defaultPref("browser.newtabpage.enabled", false);
      defaultPref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
      defaultPref("media.ffmpeg.vaapi.enabled", true);
      defaultPref("gfx.webrender.all", true);
      defaultPref("widget.wayland.fractional-scale.enabled", true);
    '';

    policies = {
      DisableAppUpdate = true;
      DisableTelemetry = true;
      DisablePocket = true;
      ExtensionSettings = {
        "plasma-browser-integration@kde.org" = normalExtension "plasma-integration";
        "jid1-MnnxcxisBPnSXQ@jetpack" = normalExtension "privacy-badger17";
        "clipper@obsidian.md" = normalExtension "web-clipper-obsidian";
        "@testpilot-containers" = normalExtension "multi-account-containers";
        "uBlock0@raymondhill.net" = normalExtension "ublock-origin";
        "@zen-auto-close-tabs" = normalExtension "zen-auto-close-tabs"; 
      };
    };

    profiles.${config.home.username} = {
      isDefault = true;

      pins = {
        "Gmail" = {
          url = "https://mail.google.com/mail/u/0/#inbox";
          position = 101;
          isEssential = true;
        };
        "GitLab" = {
          url = "https://gitlab.internal.madrigal.ru/";
          position = 102;
          isEssential = true;
        };
        "ChatGPT" = {
          url = "https://chatgpt.com";
          position = 105;
          isEssential = true;
        }; 
        "Github" = {
          url = "https://github.com/Teamofeyy?tab=repositories";
          position = 106;
          isEssential = true;
        }; 
        "DeepSeek" = {
          url = "https://chat.deepseek.com";
          position = 107;
          isEssential = true;
        }; 
        
      };

      mods = [
        "72f8f48d-86b9-4487-acea-eb4977b18f21" #  Better Ctrl+Tab panel
        "253a3a74-0cc4-47b7-8b82-996a64f030d5" # Floating History
      ];

      #      containersForce = true; # Delete containers not declared here
      #spacesForce = true; # Delete spaces not declared here
      #TODO: fix
      # spaces = {
      #   "Personal" = {
      #     id = "c6de089c-410d-4206-961d-ab11f988d40a";
      #     position = 1000;
      #     icon = "🏠";
      #   };
      #   "Work" = {
      #     id = "cdd10fab-4fc5-494b-9041-325e5759195b";
      #     position = 2000;
      #     icon = "💼";
      #     theme = {
      #       type = "gradient";
      #       colors = [
      #         {
      #           red = 100;
      #           green = 150;
      #           blue = 200;
      #           algorithm = "floating";
      #           type = "explicit-lightness";
      #           lightness = 50;
      #         }
      #       ];
      #       opacity = 0.8;
      #       texture = 0.5;
      #     };
      #   };
      #   "Shopping" = {
      #     id = "78aabdad-8aae-4fe0-8ff0-2a0c6c4ccc24";
      #     position = 3000;
      #     icon = "💸";
      #   };
      # };
    };
  };
}
