# Curated catalog of documented settings.json keys with no typed home
# elsewhere in this module set. Imported by the `settings` submodule in
# `options-settings.nix`. All default to `null` (omitted from the generated
# settings.json — see `freeformSettings` in `./settings.nix`) so setting one
# is opt-in and leaves Claude's own upstream default untouched until a
# caller overrides it.
# See: https://code.claude.com/docs/en/settings
{ lib, ... }:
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

    # Emitted as an env var rather than the `autoCompactWindow` settings
    # key. null leaves Claude Code's own default in effect.
    autoCompactWindow = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "500000";
      description = ''
        Auto-compact window in tokens. Emitted as
        `CLAUDE_CODE_AUTO_COMPACT_WINDOW` in the `env` block, where it
        outranks `/autocompact`, `--autocompact` and saved per-model
        windows. null = unset (Claude Code's own default).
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
