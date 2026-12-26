# Compaction

The compaction options in `programs.claude.settings` are opt-in and default to
`null`, so Claude Code keeps its upstream behavior until a value is set.

| Option                        | Type                                             | Upstream default when unset     |
| ----------------------------- | ------------------------------------------------ | ------------------------------- |
| `autoCompactEnabled`          | bool                                             | `true`                          |
| `autoCompactThresholdPercent` | int (1-100), env variable                        | unset                           |
| `autoCompactWindow`           | int or digit string; JSON number                 | unset (model-tuned window)      |
| `modelSettings`               | attrset by model; typed effort and window fields | unset                           |
| `idleCompaction`              | bool                                             | `true` for eligible sessions    |
| `precomputeCompactionEnabled` | bool                                             | unset (enabled where available) |
| `idleCompactMinTokens`        | positive int, env variable                       | 200000                          |

`modelSettings.<model>` accepts `effortLevel` (`"low"`, `"medium"`, `"high"`,
or `"xhigh"`), `maxEffortLevel` (the same values plus `"max"`), and
`autoCompactWindow` (an integer of at least `100000` or `"auto"`). Additional
fields pass through. Null fields and entries left empty are omitted.

`autoCompactWindow` requires at least `100000` tokens. The previous digit-string
form remains accepted and is written as a JSON number. To use
`CLAUDE_CODE_AUTO_COMPACT_WINDOW` for scripts or cloud environments, set it
directly in `programs.claude.settings.env`; it takes precedence over the native
setting, `/autocompact`, `--autocompact`, and per-model windows.
