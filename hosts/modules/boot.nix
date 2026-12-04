{
  config,
  lib,
  pkgs,
  ...
}:
let
  toml = pkgs.formats.toml { };
  tuigreetCfg = toml.generate "config.toml" {
    display = {
      show_time = true;
      issue = true;
    };

    user_menu = {
      enabled = true;
    };

    secret = {
      mode = "hidden";
    };

    sessions = {
      sessions_dirs = [ "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions" ];
      xsessions_dirs = [ "${config.services.displayManager.sessionData.desktops}/share/xsessions" ];
    };
  };
in
{
  boot.loader = {
    limine = {
      enable = true;
      maxGenerations = 10;
      enrollConfig = true;
      validateChecksums = true;
      panicOnChecksumMismatch = true;

      secureBoot.enable = true;
    };

    timeout = 60;
    efi.canTouchEfiVariables = true;
  };

  environment.systemPackages = [ pkgs.sbctl ];

  services.greetd = {
    settings = {
      default_session = {
        command = "${lib.getExe' pkgs.tuigreet "tuigreet"} --config ${tuigreetCfg}";
        user = "greeter";
      };
    };
    useTextGreeter = true;
    enable = true;
  };
}
