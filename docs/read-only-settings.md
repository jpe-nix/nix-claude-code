# Read-only `settings.json` (opt-in)

`programs.claude.readOnlySettings.enable` (default `false`) links the Nix render
at `settings.json` instead of merging it into a writable file. Claude Code
[supports this](https://code.claude.com/docs/en/settings):

- Claude Code
  [cannot save a choice into the file](https://code.claude.com/docs/en/settings#a-change-you-made-in-claude-code-is-lost-in-new-sessions).
  `/model` and `/effort` changes apply to the current session only.
  `/autocompact <size>` reports that it could not save the value. Set a lasting
  value in Nix.
- `claude plugin install` and `claude plugin marketplace add` fail at user scope.
  Declare plugins in Nix; session start loads them, and `claude plugin update`
  still works.
- Keys that only the writable file held are not carried over. Copy that file,
  then move it aside before the first switch.
- If you leave the file in place, a configured backup setting decides what
  happens to it. Without one, Home Manager stops when the file differs from the
  render. When the two match byte for byte, it keeps your file, which stays
  writable.

The link stops Claude Code from saving. It is not a security boundary: a process
running as you can replace the link until the next switch.
`~/.claude.json`, Claude Code's own state file, stays writable.
