{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.claude;
  serviceCfg = cfg.remoteControl.service;
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;

  serviceArgs = [
    "remote-control"
  ]
  ++ lib.optionals (serviceCfg.name != null) [
    "--name"
    serviceCfg.name
  ]
  ++ serviceCfg.extraArgs;

  agentPath = lib.concatStringsSep ":" [
    config.home.profileDirectory
    "/etc/profiles/per-user/${config.home.username}/bin"
    "/run/current-system/sw/bin"
    "/nix/var/nix/profiles/default/bin"
    "/usr/local/bin"
    "/usr/bin"
    "/bin"
    "/usr/sbin"
    "/sbin"
  ];
in
{
  options.programs.claude.remoteControl.service = {
    enable = lib.mkEnableOption "Claude Code Remote Control as a launchd agent";

    workingDirectory = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/path/to/project";
      description = "Absolute working directory for the Remote Control session.";
    };

    name = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional display name passed to `claude remote-control`.";
    };

    extraArgs = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Additional arguments passed to `claude remote-control`.";
    };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !serviceCfg.enable || cfg.enable;
          message = "programs.claude.remoteControl.service requires programs.claude.enable.";
        }
        {
          assertion =
            !serviceCfg.enable
            || (
              serviceCfg.workingDirectory != null
              && serviceCfg.workingDirectory != ""
              && lib.hasPrefix "/" serviceCfg.workingDirectory
            );
          message = "programs.claude.remoteControl.service.workingDirectory must be a non-empty absolute path when the service is enabled.";
        }
        {
          assertion = !serviceCfg.enable || cfg.package != null;
          message = "programs.claude.package must be non-null when programs.claude.remoteControl.service is enabled.";
        }
        {
          assertion = !serviceCfg.enable || isDarwin;
          message = "programs.claude.remoteControl.service is only supported on macOS (it defines a launchd agent).";
        }
      ];
    }
    (lib.mkIf (cfg.enable && serviceCfg.enable && isDarwin) {
      home.file."Library/Logs/claude-remote-control/.keep".text = "";

      launchd.agents.claude-remote-control = {
        enable = true;
        config = {
          Label = "com.claude-code.remote-control";
          ProgramArguments = [
            "/bin/sh"
            "-c"
            "/bin/wait4path /nix/store && exec ${
              lib.escapeShellArgs ([ (lib.getExe cfg.package) ] ++ serviceArgs)
            }"
          ];
          WorkingDirectory = serviceCfg.workingDirectory;
          RunAtLoad = true;
          KeepAlive = true;
          ThrottleInterval = 30;
          ProcessType = "Background";
          EnvironmentVariables = {
            HOME = config.home.homeDirectory;
            PATH = agentPath;
          }
          // lib.optionalAttrs (cfg.configDir != ".claude") {
            CLAUDE_CONFIG_DIR = cfg.configDirAbs;
          };
          StandardOutPath = "${config.home.homeDirectory}/Library/Logs/claude-remote-control/rc.log";
          StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/claude-remote-control/rc.err.log";
        };
      };
    })
  ];
}
