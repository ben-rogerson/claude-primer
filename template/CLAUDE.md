# {{PROJECT_NAME}} - Claude project context

{{ONE_LINER}}

## Read these on demand
- **README.md** - tech setup and scripts
- (add other project-specific docs as they exist - e.g., PRODUCT.md, DESIGN.md)

(Do not read on every session - load only when the task matches.)

## Session continuity
- `.claude/SESSION.md` is injected at session start by the SessionStart hook.
  It contains: last-touched, in-flight, next.
- `.claude/MEMORY.md` is injected with it - it's the index. Read individual
  `memory/*.md` files on demand when an index entry matches the current task.

## Auto-capture rules
Capture these without asking, as kebab-case files in `.claude/memory/`:

| Trigger | File prefix | Example |
|---|---|---|
| Decision made in chat | `decision-` | `decision-gitignore-session.md` |
| Correction or non-obvious feedback | `feedback-` | `feedback-no-emojis.md` |
| Gotcha or workaround | `gotcha-` | `gotcha-r3f-astro-tsnocheck.md` |

For project state (deadlines, in-flight work), update `.claude/SESSION.md` instead.

## Capture protocol
1. Before writing, grep MEMORY.md for the topic. If an entry exists, **update** it.
   If a prior memory is now superseded, **delete** it.
2. Each memory file: frontmatter (name, description, type, last_used) + body
   under 50 lines. Body structure: rule/fact + **Why:** + **How to apply:**.
3. Always add a one-line index entry to MEMORY.md: `- [title](memory/file.md) - hook`.

## Memory lookup
For narrow queries ("did we decide anything about X?"), prefer
`grep -r .claude/memory/` over loading MEMORY.md plus a file - cheaper and
naturally filters to relevance. Use the MEMORY.md index for broad orientation.

## Size caps (you must enforce when writing)
- SESSION.md: 30 lines max
- MEMORY.md: 100 lines max
- memory/*.md: 50 lines max each

## Don't capture
- Code patterns visible in the repo
- Git history (use `git log`)
- Anything already in this CLAUDE.md or other project docs
- Ephemeral task state
