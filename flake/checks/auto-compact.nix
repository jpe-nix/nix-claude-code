{ pkgs, mkActivation }:
let
  compactionSettingsSet = mkActivation {
    programs.claude = {
      enable = true;
      package = null;
      settings = {
        autoCompactEnabled = false;
        autoCompactThresholdPercent = 65;
        autoCompactWindow = 500000;
        modelSettings = {
          sonnet = {
            effortLevel = "medium";
            maxEffortLevel = "xhigh";
            autoCompactWindow = 400000;
            extraField = "retained";
            nullField = null;
          };
          haiku.autoCompactWindow = "auto";
          unused = { };
        };
        maxEffortLevel = "max";
        idleCompaction = false;
        precomputeCompactionEnabled = false;
        idleCompactMinTokens = 150000;
      };
    };
  };

  compactionSettingsUnset = mkActivation {
    programs.claude = {
      enable = true;
      package = null;
    };
  };

  autoCompactWindowString = mkActivation {
    programs.claude = {
      enable = true;
      package = null;
      settings.autoCompactWindow = "500000";
    };
  };
in
{
  claude-auto-compact-window-render =
    pkgs.runCommand "claude-auto-compact-window-render-test" { nativeBuildInputs = [ pkgs.jq ]; }
      ''
        set -euo pipefail
        settings_json() {
          grep -o '/nix/store/[a-z0-9]*-claude-settings\.json' "$1/activate" | head -1
        }
        set_json=$(settings_json ${compactionSettingsSet})
        unset_json=$(settings_json ${compactionSettingsUnset})
        string_json=$(settings_json ${autoCompactWindowString})

        jq -e '
          .autoCompactEnabled == false
          and .autoCompactWindow == 500000
          and ((.autoCompactWindow | type) == "number")
          and .modelSettings.sonnet.effortLevel == "medium"
          and .modelSettings.sonnet.maxEffortLevel == "xhigh"
          and .modelSettings.sonnet.autoCompactWindow == 400000
          and ((.modelSettings.sonnet.autoCompactWindow | type) == "number")
          and .modelSettings.sonnet.extraField == "retained"
          and ((.modelSettings.sonnet | has("nullField")) | not)
          and .modelSettings.haiku.autoCompactWindow == "auto"
          and ((.modelSettings | has("unused")) | not)
          and .maxEffortLevel == "max"
          and ((.maxEffortLevel | type) == "string")
          and .idleCompaction == false
          and ((.idleCompaction | type) == "boolean")
          and .precomputeCompactionEnabled == false
          and ((.precomputeCompactionEnabled | type) == "boolean")
          and .env.CLAUDE_AUTOCOMPACT_PCT_OVERRIDE == "65"
          and .env.CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS == "150000"
          and ((.env // {}) | has("CLAUDE_CODE_AUTO_COMPACT_WINDOW") | not)
        ' "$set_json" > /dev/null

        jq -e '
          (has("autoCompactEnabled") | not)
          and (has("autoCompactWindow") | not)
          and (has("modelSettings") | not)
          and (has("maxEffortLevel") | not)
          and (has("idleCompaction") | not)
          and (has("precomputeCompactionEnabled") | not)
          and (has("idleCompactMinTokens") | not)
          and ((.env // {}) | has("CLAUDE_AUTOCOMPACT_PCT_OVERRIDE") | not)
          and ((.env // {}) | has("CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS") | not)
          and ((.env // {}) | has("CLAUDE_CODE_AUTO_COMPACT_WINDOW") | not)
        ' "$unset_json" > /dev/null

        jq -e '.autoCompactWindow == 500000 and ((.autoCompactWindow | type) == "number")' "$string_json" > /dev/null
        echo ok > $out
      '';
}
