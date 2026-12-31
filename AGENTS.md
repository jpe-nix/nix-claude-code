---
skill-groups: [core, nix]
---

# nix-claude-code - AI Agent Instructions

## Critical Constraints

1. **Flakes-only**: Use only flake commands in this repository; pinned inputs keep evaluations reproducible.
2. **Module args injection**: All flake inputs reach modules via `_module.args`,
   not function parameters.
3. **Worktrees required**: Start a worktree with `git town hack` before changing files.
   This keeps edits off the default branch.
4. **No direct commits to `main` or `develop`**: Open a ready PR from a feature branch, never a draft
   ([PR rules](https://github.com/jpe-ai-agents/ai-llm-prompts/blob/main/auto-ai-agent/instructions/agentsmd/projects-brief.md)).
5. **Anthropic spec compliance**: Plugin and marketplace formats follow the
   [official spec](https://code.claude.com/docs/en/plugins-reference) verbatim;
   no proprietary extensions.
6. **`doppler secrets set` only with `--silent`**: without it, the command
   echoes the new value to stdout and the transcript. Pass the value through
   a variable (`doppler secrets set NAME="$VALUE" --silent`), never a literal
   on the command line.

## Validation

Run `nix flake check` for static validation.

For changes to plugins, hooks, settings, activations, or MCP servers, build the consuming configuration and try the
change in a fresh Claude Code session. Evaluation alone does not prove runtime behavior.

```bash
darwin-rebuild build --flake "<nix-darwin-checkout>#<host>" \
  --override-input nix-ai/nix-claude-code "<this-worktree>" \
  --override-input nix-ai/nix-claude-code/fabric-src "github:danielmiessler/fabric/<tag>"
```

- Override `nix-ai/nix-claude-code`: this repository arrives through `nix-ai`. For a wrong name Nix prints
  `does not match any input`, builds the pinned revision and exits 0, so search the output for that text.
- Pass the `fabric-src` tag that `nix-ai` pins. The override drops the `follows` of `nix-ai`, and another revision
  does not match its `vendorHash`.

## Separation Guidelines

### What belongs here (nix-claude-code)

- Claude Code itself (the binary, `settings.json`, permission rules)
- Plugin / marketplace / skill / agent / hook discovery and wiring
- Statusline themes
- MCP server _option_ surface — data only; runtime implementations live elsewhere
- Pure lib functions parsing Anthropic plugin-spec data

### What does NOT belong here

- MCP server _implementations_ and runtimes — those live in nix-ai
- Non-Claude AI tools (Gemini, Copilot, Codex) — those live in nix-ai
- Permission rule sources — defined in `data/permissions/*`; shared instructions live in the
  `jpe-ai-agents/ai-llm-prompts` catalog.

### nix-ai vs nix-claude-code boundary

`nix-claude-code` = the Claude Code option schema (incl. `rules.fromFlakeInputs`),
the `settings.json` renderer, permission data (`data/permissions/*`), and the
marketplace catalog (the "what the config looks like"). `nix-ai` = discovery,
consumption, MCP, plugin tiers, MLX, and the glue that feeds
shared instruction content from `jpe-ai-agents/ai-llm-prompts` through this repo's options (the "what content
flows and how"). Tiered rule delivery — top-level `agentsmd/rules/*.md` delivered,
`on-demand/` not — is a property of nix-ai's discovery (`discoverMarkdownFiles`),
using this repo's `rules` option verbatim. Mirror in
[nix-ai `CLAUDE.md`](https://github.com/jpe-nix/nix-ai/blob/main/CLAUDE.md).

### Test ownership follows the same boundary

A regression test that proves one of this repo's own declared defaults
holds — "X stays null/absent unless a consumer overrides it," "the runtime
merge doesn't resurrect a stale value" — belongs here, in this repo's own
test suite (`flake/checks.nix`), never duplicated in a consumer. A
consumer's own checks (e.g. nix-ai's `lib/checks/claude.nix`) should only
assert values that consumer itself deliberately sets.

### Package placement

Where a package belongs across the nix repos is documented in
[Nix package placement][nix-pkg-placement].

[nix-pkg-placement]: https://docs.jacobpevans.com/nix/package-placement

## Related Repos

- [jpe-nix/nix-ai](https://github.com/jpe-nix/nix-ai) — multi-tool AI workspace that consumes this flake
- [dryvist/nix-home](https://github.com/dryvist/nix-home) — user dev environment in Nix
- [jpe-nix/nix-devenv](https://github.com/jpe-nix/nix-devenv) — reusable dev shells
- [jpe-ai-agents/ai-llm-prompts](https://github.com/jpe-ai-agents/ai-llm-prompts) — shared agent instructions
  and prompts
- [JacobPEvans-ai/claude-code-plugins](https://github.com/JacobPEvans-ai/claude-code-plugins) —
  custom marketplace consumed via the `jacobpevans-cc-plugins` input
