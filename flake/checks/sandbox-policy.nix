{ pkgs, mkActivation }:
let
  # Sets sandbox sub-keys and policy keys.
  sandboxPolicyActivation = mkActivation {
    programs.claude = {
      enable = true;
      package = null;
      settings = {
        sandbox = {
          enabled = true;
          network = {
            allowUnixSockets = [ "/tmp/example.sock" ];
          };
          filesystem = {
            allowWritePaths = [ "/tmp/example" ];
          };
          failIfUnavailable = true;
        };
        disableSkillShellExecution = true;
        minimumVersion = "2.1.251";
        deniedMcpServers = [
          { serverUrl = "https://mcp.example.com/*"; }
          { serverName = "example"; }
        ];
      };
    };
  };
in
{
  # Every sandbox sub-key a caller sets must reach settings.json. `sandbox` is in
  # settings.nix's `knownSettingsKeys`, so the freeform passthrough skips it and
  # the renderer has to emit the whole attrset.
  sandbox-policy-render =
    pkgs.runCommand "sandbox-policy-render-test" { nativeBuildInputs = [ pkgs.jq ]; }
      ''
        set -euo pipefail
        settings_json=$(grep -o '/nix/store/[a-z0-9]*-claude-settings\.json' \
          ${sandboxPolicyActivation}/activate | head -1)

        expect() {
          local filter="$1" want="$2" got
          got=$(jq -c "$filter" "$settings_json")
          [[ "$got" == "$want" ]] || {
            echo "$filter: expected $want, got $got" >&2
            exit 1
          }
        }

        expect '.sandbox.enabled' 'true'
        expect '.sandbox.autoAllowBashIfSandboxed' 'true'
        expect '.sandbox.failIfUnavailable' 'true'
        expect '.sandbox.network.allowUnixSockets' '["/tmp/example.sock"]'
        expect '.sandbox.filesystem.allowWritePaths' '["/tmp/example"]'
        # Unset sub-keys stay absent rather than emitting an explicit null.
        expect '.sandbox | has("ignoreViolations")' 'false'
        expect '.sandbox | has("excludedCommands")' 'false'
        # Policy keys render at the top level.
        expect '.disableSkillShellExecution' 'true'
        expect '.minimumVersion' '"2.1.251"'
        expect '.deniedMcpServers' '[{"serverUrl":"https://mcp.example.com/*"},{"serverName":"example"}]'
        echo ok > $out
      '';
}
