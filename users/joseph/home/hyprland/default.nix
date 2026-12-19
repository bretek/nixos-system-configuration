{
  pkgs,
  lib,
  osConfig,
  ...
}:
let
  inherit (lib.generators) mkLuaInline;
  monitorParts = lib.splitString ", " osConfig.system-options.monitors;
in
{
  imports = [
    ./dunst.nix
    ./hypridle.nix
    ./hyprlock.nix
    ./hyprpaper.nix
    ./hyprtoolkit.nix
    ./rofi.nix
    ./waybar
    ./wl-kbptr.nix
    ./wlogout
  ];

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };
  gtk = {
    enable = true;
    theme.name = "Orchis-Dark";
    theme.package = pkgs.orchis-theme;
    iconTheme = {
      name = "Vimix";
      package = pkgs.vimix-icon-theme;
    };
    gtk3 = {
      extraConfig.gtk-application-prefer-dark-theme = true;
    };
    gtk4.theme = null;
  };
  home.pointerCursor = {
    gtk.enable = true;
    name = "Vimix-cursors";
    package = pkgs.vimix-cursors;
    size = 16;
  };
  dconf = {
    enable = true;
    settings = {
      "org/gnome/desktop/interface" = {
        gtk-theme = "Orchis-Dark";
        color-scheme = "prefer-dark";
      };
    };
  };

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    xwayland.enable = true;

    plugins = [
      pkgs.hyprlandPlugins.hyprbars
    ];

    systemd.enable = false;
    settings = {
      mainMod = {
        _var = "SUPER";
      };
      terminal = {
        _var = "kitty";
      };

      monitor = {
        output = builtins.elemAt monitorParts 0;
        mode = builtins.elemAt monitorParts 1;
        position = builtins.elemAt monitorParts 2;
        scale = builtins.elemAt monitorParts 3;
      };

      device = {
        name = "at-translated-set-2-keyboard";
        kb_layout = "gb,gb";
        kb_variant = ",colemak";
      };

      config = {
        input = {
          kb_layout = "us,us";
          kb_variant = ",colemak";
          kb_options = "caps:backspace";
          repeat_delay = 250;
          repeat_rate = 30;

          touchpad = {
            disable_while_typing = true;
            natural_scroll = true;
            clickfinger_behavior = false;
            middle_button_emulation = false;
            tap_to_click = true;
            drag_lock = false;
          };
        };

        general = {
          layout = "dwindle";
          resize_on_border = true;
        };

        dwindle = {
          preserve_split = true;
        };

        misc = {
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          mouse_move_enables_dpms = true;
          key_press_enables_dpms = true;
          vrr = 1;
          initial_workspace_tracking = 0;
          middle_click_paste = false;
          enable_anr_dialog = true; # Application not Responding (ANR)
          anr_missed_pings = 15; # ANR Threshold default 1 is too low
        };

        binds = {
          workspace_back_and_forth = true;
          allow_workspace_cycles = true;
        };

        xwayland = {
          enabled = true;
        };

        plugin = {
          hyprbars = {
            bar_height = 40;
            bar_text_size = 15;
            "hyprbars-button" = [
              "rgb(ff605c), 20, , hyprctl dispatch 'hl.dsp.window.close()'"
              "rgb(ffbd44), 20, , hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = \"maximized\", action = \"toggle\" })'"
            ];
          };
        };

        cursor = {
          no_hardware_cursors = 2; # change to 1 if want to disable
          enable_hyprcursor = true;
          warp_on_change_workspace = 2;
          no_warps = true;
        };
      };

      gesture = {
        fingers = 3;
        direction = "horizontal";
        action = "workspace";
      };

      workspace_rule = [
        {
          workspace = "w[t1]";
          gaps_out = 0;
        }
        {
          workspace = "w[t1]";
          no_border = true;
        }
      ];

      on = [
        {
          _args = [
            "hyprland.start"
            (mkLuaInline ''
              function()
                hl.exec_cmd("${lib.getExe pkgs.hypridle}")
                hl.exec_cmd("${lib.getExe pkgs.waybar}")
                hl.exec_cmd("${lib.getExe pkgs.dunst}")
                hl.exec_cmd("${lib.getExe pkgs.wayland-pipewire-idle-inhibit}")
                hl.exec_cmd("wl-paste --type text --watch ${lib.getExe pkgs.cliphist} store")
                hl.exec_cmd("wl-paste --type image --watch ${lib.getExe pkgs.cliphist} store")
              end
            '')
          ];
        }
      ];

      bind = [
        # Session
        { _args = [ "CTRL + ALT + Delete" (mkLuaInline "hl.dsp.exit()") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + Q"'') (mkLuaInline "hl.dsp.window.close()") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + L"'') (mkLuaInline ''hl.dsp.exec_cmd("loginctl lock-session")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + Backspace"'') (mkLuaInline ''hl.dsp.exec_cmd("${./scripts/Wlogout.sh}")'') ]; }

        # Programs
        { _args = [ (mkLuaInline ''mainMod .. " + RETURN"'') (mkLuaInline "hl.dsp.exec_cmd(terminal)") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + D"'') (mkLuaInline ''hl.dsp.exec_cmd("rofi -show drun")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + E"'') (mkLuaInline ''hl.dsp.exec_cmd("rofi -show emoji")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + N"'') (mkLuaInline ''hl.dsp.exec_cmd("rofi-network-manager")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + V"'') (mkLuaInline ''hl.dsp.exec_cmd("${./scripts/RofiVpn.sh}")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + B"'') (mkLuaInline ''hl.dsp.exec_cmd("rofi-bluetooth")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + P"'') (mkLuaInline ''hl.dsp.exec_cmd("rofi-rbw")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + K"'') (mkLuaInline ''hl.dsp.exec_cmd("hyprctl switchxkblayout at-translated-set-2-keyboard next")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + S"'') (mkLuaInline ''hl.dsp.exec_cmd("${./scripts/RofiSearch.sh}")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + H"'') (mkLuaInline ''hl.dsp.exec_cmd("${./scripts/RofiKeyBinds.sh}")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + V"'') (mkLuaInline ''hl.dsp.exec_cmd("${./scripts/ClipManager.sh}")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + M"'') (mkLuaInline ''hl.dsp.exec_cmd("wl-kbptr")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + S"'') (mkLuaInline ''hl.dsp.exec_cmd("${./scripts/Screenshot.sh}")'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + R"'') (mkLuaInline ''hl.dsp.exec_cmd("${./scripts/ScreenRecord.sh}")'') ]; }

        # Windowing
        { _args = [ (mkLuaInline ''mainMod .. " + SPACE"'') (mkLuaInline "hl.dsp.window.float({ action = \"toggle\" })") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + F"'') (mkLuaInline "hl.dsp.window.fullscreen({ mode = \"fullscreen\" })") ]; }
        { _args = [ "ALT + tab" (mkLuaInline ''function() hl.dispatch(hl.dsp.window.cycle_next({})) hl.dispatch(hl.dsp.window.bring_to_top()) end'') ]; }

        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + I"'') (mkLuaInline "hl.dsp.layout(\"togglesplit\")") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + T"'') (mkLuaInline "hl.dsp.window.pseudo()") ]; }

        # Navigation
        { _args = [ (mkLuaInline ''mainMod .. " + LEFT"'') (mkLuaInline ''hl.dsp.focus({ direction = "left" })'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + RIGHT"'') (mkLuaInline ''hl.dsp.focus({ direction = "right" })'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + UP"'') (mkLuaInline ''hl.dsp.focus({ direction = "up" })'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + DOWN"'') (mkLuaInline ''hl.dsp.focus({ direction = "down" })'') ]; }

        { _args = [ (mkLuaInline ''mainMod .. " + CTRL + LEFT"'') (mkLuaInline ''hl.dsp.window.move({ direction = "left" })'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + CTRL + RIGHT"'') (mkLuaInline ''hl.dsp.window.move({ direction = "right" })'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + CTRL + UP"'') (mkLuaInline ''hl.dsp.window.move({ direction = "up" })'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + CTRL + DOWN"'') (mkLuaInline ''hl.dsp.window.move({ direction = "down" })'') ]; }

        { _args = [ (mkLuaInline ''mainMod .. " + ALT + LEFT"'') (mkLuaInline ''hl.dsp.window.swap({ direction = "left" })'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + RIGHT"'') (mkLuaInline ''hl.dsp.window.swap({ direction = "right" })'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + UP"'') (mkLuaInline ''hl.dsp.window.swap({ direction = "up" })'') ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + ALT + DOWN"'') (mkLuaInline ''hl.dsp.window.swap({ direction = "down" })'') ]; }

        { _args = [ (mkLuaInline ''mainMod .. " + 1"'') (mkLuaInline "hl.dsp.focus({ workspace = 1 })") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + 2"'') (mkLuaInline "hl.dsp.focus({ workspace = 2 })") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + 3"'') (mkLuaInline "hl.dsp.focus({ workspace = 3 })") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + 4"'') (mkLuaInline "hl.dsp.focus({ workspace = 4 })") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + 5"'') (mkLuaInline "hl.dsp.focus({ workspace = 5 })") ]; }

        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + 1"'') (mkLuaInline "hl.dsp.window.move({ workspace = 1 })") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + 2"'') (mkLuaInline "hl.dsp.window.move({ workspace = 2 })") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + 3"'') (mkLuaInline "hl.dsp.window.move({ workspace = 3 })") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + 4"'') (mkLuaInline "hl.dsp.window.move({ workspace = 4 })") ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + 5"'') (mkLuaInline "hl.dsp.window.move({ workspace = 5 })") ]; }

        # Mouse
        { _args = [ (mkLuaInline ''mainMod .. " + mouse:272"'') (mkLuaInline "hl.dsp.window.drag()") { mouse = true; } ]; }

        # Resize (repeating)
        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + LEFT"'') (mkLuaInline "hl.dsp.window.resize({ x = -50, y = 0, relative = true })") { repeating = true; } ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + RIGHT"'') (mkLuaInline "hl.dsp.window.resize({ x = 50, y = 0, relative = true })") { repeating = true; } ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + UP"'') (mkLuaInline "hl.dsp.window.resize({ x = 0, y = -50, relative = true })") { repeating = true; } ]; }
        { _args = [ (mkLuaInline ''mainMod .. " + SHIFT + DOWN"'') (mkLuaInline "hl.dsp.window.resize({ x = 0, y = 50, relative = true })") { repeating = true; } ]; }
        { _args = [ "XF86MonBrightnessUp" (mkLuaInline ''hl.dsp.exec_cmd("brillo -q -A 5")'') { repeating = true; } ]; }
        { _args = [ "XF86MonBrightnessDown" (mkLuaInline ''hl.dsp.exec_cmd("brillo -q -U 5")'') { repeating = true; } ]; }

        # Volume (locked + repeating)
        { _args = [ "XF86AudioRaiseVolume" (mkLuaInline ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SINK@ 0.05+")'') { locked = true; repeating = true; } ]; }
        { _args = [ "XF86AudioLowerVolume" (mkLuaInline ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SINK@ 0.05-")'') { locked = true; repeating = true; } ]; }

        # Media (locked)
        { _args = [ "XF86AudioMicMute" (mkLuaInline ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")'') { locked = true; } ]; }
        { _args = [ "XF86AudioMute" (mkLuaInline ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'') { locked = true; } ]; }
        { _args = [ "XF86AudioPlay" (mkLuaInline ''hl.dsp.exec_cmd("playerctl play-pause")'') { locked = true; } ]; }
        { _args = [ "XF86AudioNext" (mkLuaInline ''hl.dsp.exec_cmd("playerctl next")'') { locked = true; } ]; }
        { _args = [ "XF86AudioPrev" (mkLuaInline ''hl.dsp.exec_cmd("playerctl previous")'') { locked = true; } ]; }
      ];

      window_rule = {
        name = "no-bars-on-floating";
        match = {
          float = false;
        };
        "hyprbars:no_bar" = true;
      };

      env = [
        # /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  #
        # Environment variables. See https://wiki.hyprland.org/Configuring/Environment-variables/

        # Set your defaults editor through ENV in ~/.config/hypr/UserConfigs/01-UserDefaults.conf

        # environment-variables
        # Toolkit Backend Variables
        { _args = [ "GDK_BACKEND" "wayland,x11,*" ]; }
        { _args = [ "QT_QPA_PLATFORM" "wayland;xcb" ]; }
        { _args = [ "CLUTTER_BACKEND" "wayland" ]; }

        #Run SDL2 applications on Wayland.
        #Remove or set to x11 if games that provide older versions of SDL cause compatibility issues
        { _args = [ "SDL_VIDEODRIVER" "wayland" ]; }

        # xdg Specifications
        { _args = [ "XDG_CURRENT_DESKTOP" "Hyprland" ]; }
        { _args = [ "XDG_SESSION_DESKTOP" "Hyprland" ]; }
        { _args = [ "XDG_SESSION_TYPE" "wayland" ]; }

        # QT Variables
        { _args = [ "QT_AUTO_SCREEN_SCALE_FACTOR" "1" ]; }
        { _args = [ "QT_WAYLAND_DISABLE_WINDOWDECORATION" "1" ]; }
        { _args = [ "QT_QPA_PLATFORMTHEME" "qt5ct" ]; }
        { _args = [ "QT_QPA_PLATFORMTHEME" "qt6ct" ]; }

        # hyprland-qt-support
        { _args = [ "QT_QUICK_CONTROLS_STYLE" "org.hyprland.style" ]; }

        # xwayland apps scale fix (useful if you are use monitor scaling).
        # Set same value if you use scaling in Monitors.conf
        # 1 is 100% 1.5 is 150%
        # see https://wiki.hyprland.org/Configuring/XWayland/
        { _args = [ "GDK_SCALE" "1" ]; }
        { _args = [ "QT_SCALE_FACTOR" "1" ]; }

        # firefox
        { _args = [ "MOZ_ENABLE_WAYLAND" "1" ]; }

        # electron >28 apps (may help) ##
        # https://www.electronjs.org/docs/latest/api/environment-variables
        { _args = [ "ELECTRON_OZONE_PLATFORM_HINT" "auto" ]; }
      ];
    };
  };
}
