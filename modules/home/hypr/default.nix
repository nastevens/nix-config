{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    dunst
    eww
    hyprshutdown
    pamixer
    playerctl
    shotman
    wl-clipboard
    xdg-desktop-portal-hyprland
  ];

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.openzone-cursors;
    name = "OpenZone_Black";
    size = 16;
  };

  gtk = {
    enable = true;

    theme = {
      package = pkgs.flat-remix-gtk;
      name = "Flat-Remix-GTK-Grey-Dark";
    };

    iconTheme = {
      package = pkgs.flat-remix-icon-theme;
      name = "Flat-Remix-Blue-Dark";
    };

    font = {
      name = "Sans";
      size = 11;
    };

    gtk4.theme = config.gtk.theme;
  };

  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = true;
    # TODO: can be changed to "lua" with config update
    configType = "hyprlang";
    extraConfig = builtins.readFile ./hyprland.conf;
  };

  services.hypridle = {
    enable = true;
    settings.listener = [
      {
        timeout = 600;
        on-timeout = "hyprctl dispatch dpms off";
        on-resume = "hyprctl dispatch dpms on";
      }
    ];
  };

  services.hyprpaper = {
    enable = true;
    settings =
      let
        wallpaper = ./milky_way.jpg;
      in
      {
        wallpaper = {
          monitor = "";
          path = "${wallpaper}";
        };
        splash = false;
      };
  };
}
