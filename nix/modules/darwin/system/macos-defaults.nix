{ config, ... }:
let
  user = config.system.primaryUser;
  home = config.users.users.${user}.home;
  screenshots = "${home}/Desktop/Screenshots";
in
{
  system = {
    defaults = {
      NSGlobalDomain = {
        AppleInterfaceStyleSwitchesAutomatically = true;
        # Tab moves focus between all controls, not just text fields.
        AppleKeyboardUIMode = 3;
        AppleMeasurementUnits = "Centimeters";
        AppleMetricUnits = 1;
        AppleShowAllExtensions = true;
        AppleTemperatureUnit = "Celsius";
        InitialKeyRepeat = 15;
        KeyRepeat = 2;
        NSAutomaticSpellingCorrectionEnabled = false;
        "com.apple.springing.delay" = 0.0;
        "com.apple.springing.enabled" = true;
        "com.apple.trackpad.forceClick" = true;
        "com.apple.trackpad.scaling" = 1.5;
      };

      WindowManager = {
        # Stage Manager on, desktop icons hidden until clicked through to.
        GloballyEnabled = true;
        AppWindowGroupingBehavior = true;
        AutoHide = false;
        HideDesktop = true;
        StageManagerHideWidgets = false;
        StandardHideWidgets = false;
      };

      dock = {
        autohide = false;
        largesize = 96;
        magnification = true;
        minimize-to-application = false;
        orientation = "bottom";
        show-recents = false;
        tilesize = 65;
        # Bottom-right hot corner: Quick Note.
        wvous-br-corner = 14;

        persistent-apps = [
          "/System/Applications/Apps.app"
          "/System/Applications/Mail.app"
          "/System/Applications/Messages.app"
          "/Applications/Safari.app"
          "/System/Applications/Calendar.app"
          "/System/Applications/Notes.app"
          "/System/Applications/Music.app"
          "/System/Applications/App Store.app"
          "/System/Applications/Siri AI.app"
          "/System/Applications/System Settings.app"
          "/System/Applications/TextEdit.app"
          "/System/Applications/Preview.app"
          # homebrew.caskArgs.appdir puts casks in ~/Applications.
          "${home}/Applications/Ghostty.app"
        ];
        persistent-others = [ ];
      };

      finder = {
        AppleShowAllExtensions = true;
        FXPreferredViewStyle = "Nlsv";
        FXRemoveOldTrashItems = true;
        NewWindowTarget = "iCloud Drive";
        ShowExternalHardDrivesOnDesktop = true;
        ShowHardDrivesOnDesktop = false;
        ShowMountedServersOnDesktop = true;
        ShowPathbar = true;
        ShowRemovableMediaOnDesktop = true;
        ShowStatusBar = true;
        _FXSortFoldersFirstOnDesktop = true;
      };

      hitoolbox.AppleFnUsageType = "Show Emoji & Symbols";

      iCal = {
        "TimeZone support enabled" = true;
        "first day of week" = "Monday";
      };
      menuExtraClock = {
        FlashDateSeparators = true;
        IsAnalog = false;
        Show24Hour = true;
        ShowDate = 0;
        ShowDayOfMonth = true;
        ShowDayOfWeek = true;
        ShowSeconds = true;
      };
      screencapture = {
        location = screenshots;
        target = "file";
      };
      trackpad = {
        # Silent clicking.
        ActuationStrength = 0;
        Clicking = true;
        # Tap-to-drag, with drag lock: the drag continues after lifting until
        # the next tap.
        DragLock = true;
        Dragging = true;
        FirstClickThreshold = 1;
        SecondClickThreshold = 1;
        TrackpadRightClick = true;
        TrackpadThreeFingerDrag = false;
        TrackpadThreeFingerTapGesture = 0;
      };

      CustomUserPreferences =
        let
          # Three-finger swipe between spaces. macOS gives the three-finger
          # gesture to drag or to swipe, not both, so TrackpadThreeFingerDrag is
          # off above. Set on both trackpad domains; nix-darwin has no option
          # for these keys.
          swipe = {
            TrackpadThreeFingerHorizSwipeGesture = 2;
            TrackpadFourFingerHorizSwipeGesture = 0;
          };
        in
        {
          "com.apple.AppleMultitouchTrackpad" = swipe;
          "com.apple.driver.AppleBluetoothMultitouch.trackpad" = swipe;

          NSGlobalDomain = {
            AppleLanguages = [
              "en-ZA"
              "en-GB"
            ];
            AppleLocale = "en_ZA";
            WebAutomaticSpellingCorrectionEnabled = false;
          };

          # No .DS_Store litter on network shares or USB drives.
          "com.apple.desktopservices" = {
            DSDontWriteNetworkStores = true;
            DSDontWriteUSBStores = true;
          };

          # Untick "Reopen windows when logging back in" by default.
          "com.apple.loginwindow".TALLogoutSavesState = false;

          "com.apple.TextEdit" = {
            CheckGrammarWithSpelling = true;
            CorrectSpellingAutomatically = false;
            # Show HTML and RTF files as source rather than rendering them.
            IgnoreHTML = true;
            IgnoreRichText = true;
          };
        };
    };

    keyboard = {
      enableKeyMapping = false;
      swapLeftCtrlAndFn = false;
    };

    startup.chime = false;

    # Free ^Space and ^⌥Space (switch input source, shortcuts 60 and 61) for
    # tmux and nvim. Written with -dict-add because CustomUserPreferences would
    # replace the whole AppleSymbolicHotKeys dict and reset every other
    # shortcut to its default.
    activationScripts.postActivation.text = ''
      # macOS saves to the desktop when the folder set above is missing.
      sudo --user=${user} -- mkdir -p '${screenshots}'

      echo "disabling input-source shortcuts..." >&2
      sudo --user=${user} -- defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add \
        60 '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>262144</integer></array><key>type</key><string>standard</string></dict></dict>' \
        61 '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>786432</integer></array><key>type</key><string>standard</string></dict></dict>'
      sudo --user=${user} -- /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    '';
  };
}
