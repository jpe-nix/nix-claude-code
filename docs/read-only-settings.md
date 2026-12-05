# Read-only `settings.json` (opt-in)

`programs.claude.readOnlySettings.enable` (default `false`) links the Nix render
at `settings.json` instead of merging it into a writable file. Claude Code
[supports this](https://code.claude.com/docs/en/settings):

- `/model`, `/effort`, `/autocompact` and `/config` changes apply to the current
  session only. Set a lasting value in Nix.
- `claude plugin install` and `claude plugin marketplace add` fail at user scope.
  Declare plugins in Nix; session start loads them, and `claude plugin update`
  still works.
- Keys that only the writable file held are not carried over. Home Manager's
  backup settings decide what happens to that file on the first switch, so copy
  it first.

The link stops Claude Code from saving. It is not a security boundary: a process
running as you can replace the link until the next switch.
`~/.claude.json`, Claude Code's own state file, stays writable.
