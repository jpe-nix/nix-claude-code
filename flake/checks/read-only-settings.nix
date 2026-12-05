# `programs.claude.readOnlySettings` render checks for nix-claude-code.
# Kept in its own file, with its own mkActivation copy, so
# ./activation.nix stays under the 12KB per-file size gate.
{
  inputs,
  self,
  pkgs,
  ...
}:
let
  mkActivation =
    extraModule:
    (inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules = [
        self.homeModules.default
        {
          home = {
            username = "ci-tester";
            homeDirectory = "/tmp/ci-tester-home";
            stateVersion = "25.11";
          };
        }
        extraModule
      ];
    }).activationPackage;

  writable = mkActivation {
    programs.claude = {
      enable = true;
      package = null;
    };
  };

  readOnly = mkActivation {
    programs.claude = {
      enable = true;
      package = null;
      model = "sonnet";
      readOnlySettings.enable = true;
      validateSettings.enable = true;
    };
  };
in
{
  claude-read-only-settings =
    pkgs.runCommand "claude-read-only-settings-test" { nativeBuildInputs = [ pkgs.jq ]; }
      ''
        set -euo pipefail
        fail() {
          echo "$1" >&2
          exit 1
        }
        line_of() {
          grep -n "Activating %s\" \"$1\"" ${readOnly}/activate | cut -d: -f1
        }

        # Default: the activation merge writes the file; nothing links it.
        grep -q '"claudeSettingsMerge"' ${writable}/activate || fail "default lost the activation merge"
        [[ ! -e ${writable}/home-files/.claude/settings.json ]] || fail "default links settings.json"

        # Read-only: Home Manager links the render and nothing else writes it.
        jq -e '.model == "sonnet"' ${readOnly}/home-files/.claude/settings.json > /dev/null
        if grep -q '"claudeSettingsMerge"' ${readOnly}/activate; then
          fail "read-only still runs the activation merge"
        fi

        # The schema check validates the linked file, so it runs after linking.
        (( $(line_of validateClaudeSettings) > $(line_of linkGeneration) )) ||
          fail "schema check runs before the file is linked"
        echo ok > $out
      '';
}
