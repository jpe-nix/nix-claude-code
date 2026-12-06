# The Remote Control service defines a launchd agent, which exists only on
# Darwin, so these checks are defined on Darwin only.
{
  pkgs,
  lib,
  mkHomeConfiguration,
}:
let
  enabledConfig = mkHomeConfiguration {
    programs.claude = {
      enable = true;
      remoteControl.service = {
        enable = true;
        workingDirectory = "/example/work";
        name = "check-service";
      };
    };
  };

  agent = enabledConfig.config.launchd.agents.claude-remote-control.config;
  program = builtins.elemAt agent.ProgramArguments 2;

  disabledConfig = mkHomeConfiguration {
    programs.claude = {
      enable = true;
      package = null;
    };
  };

  # The service must not run while Claude Code itself is disabled.
  withoutClaudeConfig = mkHomeConfiguration {
    programs.claude.remoteControl.service = {
      enable = true;
      workingDirectory = "/example/work";
    };
  };
in
lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
  remote-control-service =
    assert lib.assertMsg (
      enabledConfig.config.launchd.agents ? claude-remote-control
    ) "enabled Remote Control service did not define its launchd agent";
    assert lib.assertMsg (
      agent.WorkingDirectory == "/example/work"
    ) "Remote Control launchd agent has the wrong WorkingDirectory";
    assert lib.assertMsg (
      lib.hasInfix enabledConfig.config.programs.claude.binaryPath program
      && lib.hasInfix "remote-control" program
      && lib.hasInfix "--name" program
      && lib.hasInfix "check-service" program
    ) "Remote Control launchd agent is missing its command or name argument";
    assert lib.assertMsg (
      !(agent.EnvironmentVariables ? ANTHROPIC_BASE_URL)
    ) "Remote Control launchd agent must not set ANTHROPIC_BASE_URL";
    assert lib.assertMsg (
      !(disabledConfig.config.launchd.agents ? claude-remote-control)
    ) "disabled Remote Control service unexpectedly defined its launchd agent";
    assert lib.assertMsg (
      !(builtins.tryEval withoutClaudeConfig.activationPackage.drvPath).success
    ) "Remote Control service must fail evaluation without programs.claude.enable";
    pkgs.runCommand "remote-control-service-check" { } "echo ok > $out";
}
