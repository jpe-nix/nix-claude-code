# Curated catalog of documented settings.json keys with no typed home
# elsewhere in this module set. Imported by the `settings` submodule in
# `options-settings.nix`. All default to `null` (omitted from the generated
# settings.json — see `freeformSettings` in `./settings.nix`) so setting one
# is opt-in and leaves Claude's own upstream default untouched until a
# caller overrides it.
# See: https://code.claude.com/docs/en/settings
{ lib, ... }:
let
  autoCompactWindowType = lib.types.addCheck lib.types.int (n: n >= 100000);
  effortLevels = [
    "low"
    "medium"
    "high"
    "xhigh"
  ];
  maxEffortLevels = effortLevels ++ [ "max" ];
in
{
  options = {
    autoCompactEnabled = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = ''
        Automatically compact the conversation as context approaches
        the limit. null = upstream default (`true`).
      '';
    };

    # Not a settings.json key (Claude Code exposes no such key — see
    # https://github.com/anthropics/claude-code/issues/46695). Rides the
    # curated catalog for discoverability/validation, but is consumed by
    # ./settings.nix into the CLAUDE_AUTOCOMPACT_PCT_OVERRIDE env var
    # rather than emitted as a top-level JSON key (see knownSettingsKeys
    # in ./settings.nix).
    autoCompactThresholdPercent = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = null;
      example = 60;
      description = ''
        Percent of the auto-compact window at which auto-compaction
        fires. null = omit, so Claude Code uses its `auto` window, tuned
        per model. A value without `autoCompactWindow` makes the window
        1M on native-1M models, so the percentage is taken of 1M.

        Emitted as the `CLAUDE_AUTOCOMPACT_PCT_OVERRIDE` environment
        variable in the `env` block — setting
        `env.CLAUDE_AUTOCOMPACT_PCT_OVERRIDE` directly overrides this
        option. Only applies when `autoCompactEnabled` is not `false`.
      '';
    };

    autoCompactWindow = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.coercedTo (lib.types.strMatching "[0-9]+") lib.toInt autoCompactWindowType
      );
      default = null;
      example = 500000;
      description = ''
        Auto-compact window in tokens; must be at least 100000. Emitted as
        the native `autoCompactWindow` number. A string of digits is accepted
        for compatibility and converted to a number. null = unset (Claude
        Code's model-tuned default).

        `env.CLAUDE_CODE_AUTO_COMPACT_WINDOW` remains available for scripts
        or cloud environments. That variable takes precedence over this
        option, `/autocompact`, `--autocompact`, and per-model windows.
      '';
    };

    modelSettings = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.attrsOf (
          lib.types.submodule {
            freeformType = lib.types.attrs;
            options = {
              effortLevel = lib.mkOption {
                type = lib.types.nullOr (lib.types.enum effortLevels);
                default = null;
                description = "Saved reasoning effort for this model.";
              };
              maxEffortLevel = lib.mkOption {
                type = lib.types.nullOr (lib.types.enum maxEffortLevels);
                default = null;
                description = "Highest effort level this model may use; `max` sets no cap.";
              };
              autoCompactWindow = lib.mkOption {
                type = lib.types.nullOr (lib.types.either autoCompactWindowType (lib.types.enum [ "auto" ]));
                default = null;
                description = "Auto-compact window in tokens for this model, or `auto`.";
              };
            };
          }
        )
      );
      apply =
        modelSettings:
        if modelSettings == null then
          null
        else
          let
            filtered = lib.filterAttrs (_: model: model != { }) (
              lib.mapAttrs (_: model: lib.filterAttrs (_: value: value != null) model) modelSettings
            );
          in
          if filtered == { } then null else filtered;
      default = null;
      example = {
        sonnet.effortLevel = "medium";
      };
      description = ''
        Per-model settings. Each model can set `effortLevel`,
        `maxEffortLevel`, and `autoCompactWindow`; extra fields pass through
        unchanged. Null fields and entries with no remaining fields are
        omitted from `settings.json`.
      '';
    };

    maxEffortLevel = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum maxEffortLevels);
      default = null;
      description = ''
        Highest effort level any model may use; `max` sets no cap. null =
        upstream default (no cap).
      '';
    };

    idleCompaction = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = ''
        Compact eligible conversations after they have been idle. null =
        upstream default (`true` when the session meets the documented
        conditions).
      '';
    };

    precomputeCompactionEnabled = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = ''
        Summarize conversations in the background before automatic
        compaction where available. null = upstream default (enabled on
        supported plans and sessions).
      '';
    };

    idleCompactMinTokens = lib.mkOption {
      type = lib.types.nullOr lib.types.ints.positive;
      default = null;
      example = 150000;
      description = ''
        Context size in tokens at which idle compaction applies. Emitted as
        `CLAUDE_CODE_IDLE_COMPACT_MIN_TOKENS` in the `env` block. null =
        unset (upstream default: 200000); values below 100000 are raised by
        Claude Code to 100000.
      '';
    };

    # Also settable via the top-level `programs.claude.effortLevel`
    # (./options-runtime.nix); this option wins when both are set, matching
    # `outputStyle`. "max" is session-only — Claude Code does not accept it
    # in settings.json (per-session override: the /effort command).
    effortLevel = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "low"
          "medium"
          "high"
          "xhigh"
        ]
      );
      default = null;
      example = "medium";
      description = ''
        Adaptive reasoning effort persisted across sessions. null =
        upstream default (varies by model; see /effort docs).
        See: https://code.claude.com/docs/en/model-config
      '';
    };

    outputStyle = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        Output style adjusting Claude's system prompt (e.g.
        "Explanatory", "Learning"). null = upstream default (unset).
      '';
    };

    includeCoAuthoredBy = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = ''
        Include Claude co-author trailers in git commits. null =
        upstream default (`true`). See also `programs.claude.attribution`
        for the free-form commit/PR trailer strings.
      '';
    };

    enableAllProjectMcpServers = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = ''
        Automatically approve all MCP servers declared in project
        `.mcp.json` files, skipping the per-server approval prompt.
        null = upstream default (`false`).
      '';
    };

    editorMode = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "normal"
          "vim"
        ]
      );
      default = null;
      description = ''
        Key-binding mode for the input prompt. null = upstream default
        (`"normal"`).
      '';
    };

    includeGitInstructions = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = ''
        Include the built-in commit/PR workflow instructions and git
        status snapshot in the system prompt. null = upstream default
        (`true`).
      '';
    };

    fileCheckpointingEnabled = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = ''
        Snapshot files before each edit so `/rewind` can restore them.
        null = upstream default (`true`).
      '';
    };

    plansDirectory = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        Directory where plan-mode files are stored. null = upstream
        default (`~/.claude/plans`).
      '';
    };

    language = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        Claude's preferred response language; also sets voice dictation
        and auto-title language. null = upstream default (unset,
        follows conversation language).
      '';
    };

    fallbackModel = lib.mkOption {
      type = lib.types.nullOr (lib.types.listOf lib.types.str);
      default = null;
      description = ''
        Fallback model(s) tried in order when the primary model is
        overloaded (capped at 3 upstream). null = upstream default
        (unset, no fallback).
      '';
    };
  };
}
