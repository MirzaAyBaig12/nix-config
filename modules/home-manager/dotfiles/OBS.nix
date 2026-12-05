# OBS Studio -- declarative settings captured from ~/.config/obs-studio.
#
# xdg.configFile entries are symlinks into the Nix store, so OBS cannot persist
# changes made in its UI. Edit this file and rebuild instead; OBS picks the new
# values up on the next launch.
{
  config,
  pkgs,
  ...
}:

let
  home = config.home.homeDirectory;
  configHome = config.xdg.configHome;
in
{
  # Installed through Home Manager so catppuccin.obs.enable activates. The
  # package is the VA-API/QSV-wrapped build from the flake overlay.
  programs.obs-studio = {
    enable = true;
    package = pkgs.obs-studio;
  };

  xdg.configFile = {
    "obs-studio/global.ini".text = ''
      [General]
      MaxLogs=10
      InfoIncrement=-1
      ProcessPriority=Normal
      EnableAutoUpdates=true
      BrowserHWAccel=true
      LastVersion=553648131

      [Video]
      Renderer=OpenGL

      [Locations]
      Configuration=${configHome}
      SceneCollections=${configHome}
      Profiles=${configHome}
      PluginManagerSettings=${configHome}

      [PropertiesWindow]
      cx=720
      cy=580
    '';

    "obs-studio/user.ini".text = ''
      [General]
      Pre19Defaults=false
      Pre21Defaults=false
      Pre23Defaults=false
      Pre24.1Defaults=false
      ConfirmOnExit=true
      HotkeyFocusType=NeverDisableHotkeys
      FirstRun=true

      [BasicWindow]
      PreviewEnabled=true
      PreviewProgramMode=false
      SceneDuplicationMode=true
      SwapScenesMode=true
      SnappingEnabled=true
      ScreenSnapping=true
      SourceSnapping=true
      CenterSnapping=false
      SnapDistance=5
      SpacingHelpersEnabled=true
      RecordWhenStreaming=false
      KeepRecordingWhenStreamStops=false
      SysTrayEnabled=true
      SysTrayWhenStarted=false
      SaveProjectors=false
      ShowTransitions=true
      ShowListboxToolbars=true
      ShowStatusBar=true
      ShowSourceIcons=true
      ShowContextToolbars=true
      StudioModeLabels=true
      SideDocks=true
      VerticalVolumeControl=true
      MultiviewMouseSwitch=true
      MultiviewDrawNames=true
      MultiviewDrawAreas=true
      MediaControlsCountdownTimer=true
      MixerShowInactive=false
      MixerKeepInactiveLast=false
      MixerShowHidden=false
      MixerKeepHiddenLast=false
      geometry=AdnQywADAAAAAAAAAAAAAAAAA7MAAAP0AAAAAAAAAAAAAAOzAAAD9AAAAAAAAAAAB4AAAAAAAAAAAAAAA7MAAAP0
      DockState=AAAA/wAAAAD9AAAAAgAAAAAAAAEYAAADufwCAAAAAvsAAAAUAHMAYwBlAG4AZQBzAEQAbwBjAGsBAAAAGgAAAdsAAACFAP////sAAAAWAHMAbwB1AHIAYwBlAHMARABvAGMAawEAAAH5AAAB2gAAAIUA////AAAAAwAAApgAAAEC/AEAAAAE+wAAABIAbQBpAHgAZQByAEQAbwBjAGsBAAABHAAAATIAAADwAP////sAAAAeAHQAcgBhAG4AcwBpAHQAaQBvAG4AcwBEAG8AYwBrAQAAAlIAAAC8AAAAhwD////7AAAAGABjAG8AbgB0AHIAbwBsAHMARABvAGMAawEAAAMSAAAAogAAAKIA////+wAAABIAcwB0AGEAdABzAEQAbwBjAGsCAAACYgAAAbgAAAK8AAAAyAAAApgAAAKzAAAAAQAAAAIAAAABAAAAAvwAAAAA
      AlwaysOnTop=false
      EditPropertiesMode=false
      DocksLocked=false

      [Appearance]
      FontScale=10
      Density=-4
      Theme=com.obsproject.Catppuccin.Mocha

      [Basic]
      Profile=Untitled
      ProfileDir=Untitled
      SceneCollection=Untitled
      SceneCollectionFile=Untitled.json
      ConfigOnNewProfile=true

      [Accessibility]
      SelectRed=255
      SelectGreen=65280
      SelectBlue=16744192
      MixerGreen=2522918
      MixerYellow=2523007
      MixerRed=2500223
      MixerGreenActive=5046092
      MixerYellowActive=5046271
      MixerRedActive=5000447
    '';

    "obs-studio/basic/profiles/Untitled/basic.ini".text = ''
      [General]
      Name=Untitled

      [Output]
      Mode=Simple
      FilenameFormatting=%CCYY-%MM-%DD %hh-%mm-%ss
      DelayEnable=false
      DelaySec=20
      DelayPreserve=true
      Reconnect=true
      RetryDelay=2
      MaxRetries=25
      BindIP=default
      IPFamily=IPv4+IPv6
      NewSocketLoopEnable=false
      LowLatencyEnable=false

      [Stream1]
      IgnoreRecommended=false
      EnableMultitrackVideo=false
      MultitrackVideoMaximumAggregateBitrateAuto=true
      MultitrackVideoMaximumVideoTracksAuto=true

      [SimpleOutput]
      FilePath=${home}/Videos/Recordings
      RecFormat2=hybrid_mp4
      VBitrate=6000
      ABitrate=160
      UseAdvanced=false
      Preset=veryfast
      NVENCPreset2=p5
      RecQuality=Small
      RecRB=false
      RecRBTime=20
      RecRBSize=512
      RecRBPrefix=Replay
      StreamAudioEncoder=aac
      RecAudioEncoder=aac
      RecTracks=1
      StreamEncoder=x264
      RecEncoder=qsv

      [AdvOut]
      ApplyServiceSettings=true
      UseRescale=false
      TrackIndex=1
      VodTrackIndex=2
      Encoder=obs_x264
      RecType=Standard
      RecFilePath=${home}
      RecFormat2=hybrid_mp4
      RecUseRescale=false
      RecTracks=1
      RecEncoder=none
      FLVTrack=1
      StreamMultiTrackAudioMixes=1
      FFOutputToFile=true
      FFFilePath=${home}
      FFVBitrate=6000
      FFVGOPSize=250
      FFUseRescale=false
      FFIgnoreCompat=false
      FFABitrate=160
      FFAudioMixes=1
      Track1Bitrate=160
      Track2Bitrate=160
      Track3Bitrate=160
      Track4Bitrate=160
      Track5Bitrate=160
      Track6Bitrate=160
      RecSplitFileTime=15
      RecSplitFileSize=2048
      RecRB=false
      RecRBTime=20
      RecRBSize=512
      AudioEncoder=libfdk_aac
      RecAudioEncoder=libfdk_aac
      RecSplitFileType=Time
      FFFormat=
      FFFormatMimeType=
      FFVEncoderId=0
      FFVEncoder=
      FFAEncoderId=0
      FFAEncoder=
      FFExtension=mp4

      [Video]
      BaseCX=1920
      BaseCY=1080
      OutputCX=1920
      OutputCY=1080
      FPSType=0
      FPSCommon=60
      FPSInt=30
      FPSNum=30
      FPSDen=1
      ScaleType=bicubic
      ColorFormat=NV12
      ColorSpace=709
      ColorRange=Partial
      SdrWhiteLevel=300
      HdrNominalPeakLevel=1000

      [Audio]
      MonitoringDeviceId=default
      MonitoringDeviceName=Default
      SampleRate=48000
      ChannelSetup=Stereo
      MeterDecayRate=23.53
      PeakMeterType=0

      [Panels]
      CookieId=6158C60AAAC97918

      [Hotkeys]
      OBSBasic.SaveReplayBuffer={"bindings":[]}
    '';

    "obs-studio/basic/scenes/Untitled.json".text = ''
      {
          "name": "Untitled",
          "DesktopAudioDevice1": {
              "prev_ver": 553648131,
              "name": "Desktop Audio",
              "uuid": "fb98c619-1f96-4f6b-b72d-80416ea14a65",
              "id": "pulse_output_capture",
              "versioned_id": "pulse_output_capture",
              "settings": {
                  "device_id": "default"
              },
              "mixers": 255,
              "sync": 0,
              "flags": 0,
              "volume": 1.0,
              "balance": 0.5,
              "enabled": true,
              "muted": false,
              "push-to-mute": false,
              "push-to-mute-delay": 0,
              "push-to-talk": false,
              "push-to-talk-delay": 0,
              "hotkeys": {
                  "libobs.mute": [],
                  "libobs.unmute": [],
                  "libobs.monitor-on": [],
                  "libobs.monitor-off": [],
                  "libobs.push-to-mute": [],
                  "libobs.push-to-talk": []
              },
              "deinterlace_mode": 0,
              "deinterlace_field_order": 0,
              "monitoring_type": 0,
              "monitoring_enabled": false,
              "private_settings": {}
          },
          "AuxAudioDevice1": {
              "prev_ver": 553648131,
              "name": "Mic/Aux",
              "uuid": "4cea150b-207d-41e4-a68f-1f52fe9fe78e",
              "id": "pulse_input_capture",
              "versioned_id": "pulse_input_capture",
              "settings": {
                  "device_id": "default"
              },
              "mixers": 255,
              "sync": 0,
              "flags": 0,
              "volume": 1.0,
              "balance": 0.5,
              "enabled": true,
              "muted": false,
              "push-to-mute": false,
              "push-to-mute-delay": 0,
              "push-to-talk": false,
              "push-to-talk-delay": 0,
              "hotkeys": {
                  "libobs.mute": [],
                  "libobs.unmute": [],
                  "libobs.monitor-on": [],
                  "libobs.monitor-off": [],
                  "libobs.push-to-mute": [],
                  "libobs.push-to-talk": []
              },
              "deinterlace_mode": 0,
              "deinterlace_field_order": 0,
              "monitoring_type": 0,
              "monitoring_enabled": false,
              "private_settings": {}
          },
          "sources": [
              {
                  "prev_ver": 553648131,
                  "name": "Screen Capture (PipeWire)",
                  "uuid": "9c045222-cc46-4bad-89b4-10177c31133d",
                  "id": "pipewire-screen-capture-source",
                  "versioned_id": "pipewire-screen-capture-source",
                  "settings": {
                      "RestoreToken": "rNxk85dU13wi_NwTeUSfvA"
                  },
                  "mixers": 0,
                  "sync": 0,
                  "flags": 0,
                  "volume": 1.0,
                  "balance": 0.5,
                  "enabled": true,
                  "muted": false,
                  "push-to-mute": false,
                  "push-to-mute-delay": 0,
                  "push-to-talk": false,
                  "push-to-talk-delay": 0,
                  "hotkeys": {},
                  "deinterlace_mode": 0,
                  "deinterlace_field_order": 0,
                  "monitoring_type": 0,
                  "monitoring_enabled": false,
                  "private_settings": {}
              },
              {
                  "prev_ver": 553648131,
                  "name": "Scene",
                  "uuid": "dc813005-1041-4dba-a393-0a8ed2b3264e",
                  "id": "scene",
                  "versioned_id": "scene",
                  "settings": {
                      "id_counter": 1,
                      "custom_size": false,
                      "items": [
                          {
                              "name": "Screen Capture (PipeWire)",
                              "source_uuid": "9c045222-cc46-4bad-89b4-10177c31133d",
                              "visible": true,
                              "locked": false,
                              "rot": 0.0,
                              "scale_ref": {
                                  "x": 1920.0,
                                  "y": 1080.0
                              },
                              "align": 5,
                              "bounds_type": 0,
                              "bounds_align": 0,
                              "bounds_crop": false,
                              "crop_left": 0,
                              "crop_top": 0,
                              "crop_right": 0,
                              "crop_bottom": 0,
                              "id": 1,
                              "group_item_backup": false,
                              "pos": {
                                  "x": 0.0,
                                  "y": 0.0
                              },
                              "pos_rel": {
                                  "x": -1.7777777910232544,
                                  "y": -1.0
                              },
                              "scale": {
                                  "x": 1.0,
                                  "y": 1.0
                              },
                              "scale_rel": {
                                  "x": 1.0,
                                  "y": 1.0
                              },
                              "bounds": {
                                  "x": 0.0,
                                  "y": 0.0
                              },
                              "bounds_rel": {
                                  "x": 0.0,
                                  "y": 0.0
                              },
                              "scale_filter": "disable",
                              "blend_method": "default",
                              "blend_type": "normal",
                              "show_transition": {
                                  "duration": 300
                              },
                              "hide_transition": {
                                  "duration": 300
                              },
                              "private_settings": {}
                          }
                      ]
                  },
                  "mixers": 0,
                  "sync": 0,
                  "flags": 0,
                  "volume": 1.0,
                  "balance": 0.5,
                  "enabled": true,
                  "muted": false,
                  "push-to-mute": false,
                  "push-to-mute-delay": 0,
                  "push-to-talk": false,
                  "push-to-talk-delay": 0,
                  "hotkeys": {
                      "OBSBasic.SelectScene": [],
                      "libobs.show_scene_item.1": [],
                      "libobs.hide_scene_item.1": []
                  },
                  "deinterlace_mode": 0,
                  "deinterlace_field_order": 0,
                  "monitoring_type": 0,
                  "monitoring_enabled": false,
                  "canvas_uuid": "6c69626f-6273-4c00-9d88-c5136d61696e",
                  "private_settings": {}
              }
          ],
          "groups": [],
          "scene_order": [
              {
                  "name": "Scene"
              }
          ],
          "current_scene": "Scene",
          "current_program_scene": "Scene",
          "canvases": [],
          "current_transition": "Fade",
          "transition_duration": 300,
          "transitions": [],
          "quick_transitions": [
              {
                  "name": "Cut",
                  "duration": 300,
                  "hotkeys": [],
                  "id": 1,
                  "fade_to_black": false
              },
              {
                  "name": "Fade",
                  "duration": 300,
                  "hotkeys": [],
                  "id": 2,
                  "fade_to_black": false
              },
              {
                  "name": "Fade",
                  "duration": 300,
                  "hotkeys": [],
                  "id": 3,
                  "fade_to_black": true
              }
          ],
          "saved_projectors": [],
          "preview_locked": false,
          "scaling_enabled": false,
          "scaling_level": -17,
          "scaling_off_x": 0.0,
          "scaling_off_y": 0.0,
          "modules": {
              "scripts-tool": [],
              "output-timer": {
                  "streamTimerHours": 0,
                  "streamTimerMinutes": 0,
                  "streamTimerSeconds": 30,
                  "recordTimerHours": 0,
                  "recordTimerMinutes": 0,
                  "recordTimerSeconds": 30,
                  "autoStartStreamTimer": false,
                  "autoStartRecordTimer": false,
                  "pauseRecordTimer": true
              }
          },
          "resolution": {
              "x": 1920,
              "y": 1080
          },
          "version": 2
      }
    '';

    # The obs-websocket password is intentionally not stored here (Nix store is
    # world-readable). It is disabled, so this only records the rest of the
    # config; set a password separately if you ever enable the server.
    "obs-studio/plugin_config/obs-websocket/config.json".text = builtins.toJSON {
      alerts_enabled = false;
      auth_required = true;
      first_load = false;
      server_enabled = false;
      server_password = "";
      server_port = 4455;
    };
  };
}
