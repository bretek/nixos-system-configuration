{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    brillo
    cliphist
    # wayprompt
    dunst
    grimblast
    hypridle
    hyprlock
    hyprpaper
    hyprshutdown
    hyprtoolkit
    libnotify
    pinentry-dmenu
    playerctl
    rofi
    swayimg
    waybar
    wayland-pipewire-idle-inhibit
    wdisplays
    wf-recorder
    wl-clipboard
    wlogout
    xdg-user-dirs
  ];

  hardware.brillo.enable = true;

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
  };
}
