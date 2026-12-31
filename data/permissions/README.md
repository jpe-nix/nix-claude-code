# Permission Data

Shared permission lists exposed through `lib.mkDefaultPermissions`.

## Default Claude Code modules use auto mode

Tools without their own permission classifier can use this data through
`lib.mkDefaultPermissions`, including Codex and Gemini.

The Claude Code home-manager module renders `permissions.allow`,
`.ask`, and `.deny` as empty lists and set `permissions.defaultMode = "auto"`,
so its auto-mode classifier evaluates every call in context. A prefix list can
only match a command string; the classifier reads the conversation, the working
repo, and CLAUDE.md. To steer it, use `programs.claude.autoMode` (prose rules)
rather than adding entries here. See
[docs/settings.md](../../docs/settings.md#permissions-full-trust-auto-mode).

## Format rules

- Entries are bare commands with **no trailing `*` wildcard**. The per-tool
  formatters append it (`"git"` → Claude's `Bash(git *)`). A trailing `*`
  in the data would render an invalid double wildcard (`Bash(git * *)`).
- The generated space-wildcard enforces a word boundary: `Bash(nix *)`
  matches `nix search` but not `nix-env` (a separate binary, listed
  separately).

## Precedence model

Consumers resolve Deny > Ask > Allow — a stricter level always wins,
regardless of pattern specificity. That ordering still holds, so a coarse
allow (`git`, `docker`, `aws`) is safely re-gated by a specific deny
(`aws ec2 terminate-instances`). What changed is that the middle level is
now always empty.

### Two tiers only — there is no ASK

`ask.nix` stays empty because an `ask` entry stops the
agent and waits for the operator; in a scheduled run, CI job, container, or
overnight session no operator arrives, so the run stalls until timeout and the
session goal is abandoned. A prompt nobody can answer is an outage, not a
control.

Every command is therefore either:

- **deny** — potentially catastrophic: real money, or permanent destruction
  of something that cannot be rebuilt or restored.
- **allow** — everything else, including destructive-but-reversible work.

Situational judgment belongs in each consumer. These lists cannot weigh a
command by its intent or repository context.

Package install commands are denied, because Nix, Homebrew and bun define the
environments and an ad-hoc install changes state that Nix manages. `npx` and
`pnpx` are denied for the same reason; `bunx` and `uvx` run a package once.

## Consumers compose the data

`lib.mkDefaultPermissions` adds per-tool `allow`, `ask`, and `deny` entries to
the shared lists. It does not remove shared entries.

Never remove an entry here to satisfy one consumer. Trim in that consumer
instead.
