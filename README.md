# claude-primer

A drop-in file-based memory system for Claude Code projects. One command installs a CLAUDE.md, session state, an indexed memory layer, and three hooks that turn determinism into something you don't have to think about.

Built so that every Claude Code session starts already oriented - no re-explaining who you are, what you're building, or where you left off.

## What you get

After install, your project has:

```
your-project/
├── CLAUDE.md                     orientation: who, what, capture rules
└── .claude/
    ├── SESSION.md                gitignored: last-touched, in-flight, next
    ├── MEMORY.md                 index of curated memories (auto-populated)
    ├── memory/                   one short file per memory
    ├── settings.json             three hooks (SessionStart, PostToolUse, Stop)
    └── hooks/
        ├── check-size.sh         enforces memory file size caps
        └── session-checkpoint.sh reminds to update SESSION.md before exit
```

Four context files, three hooks, ~50 lines of CLAUDE.md. That's the whole system.

## Install

```bash
# Clone somewhere stable (your dotfiles repo, ~/.claude, wherever)
git clone https://github.com/<you>/claude-primer.git ~/dev/claude-primer

# Drop it into any project
cd ~/Projects/your-thing
~/dev/claude-primer/scripts/install.sh "your-thing" "What it does in one sentence"
```

Optional zsh alias for convenience:

```bash
echo "alias claude-init='~/dev/claude-primer/scripts/install.sh'" >> ~/.zshrc
```

Then:

```bash
cd ~/Projects/next-thing
claude-init "next-thing" "An experimental thing for X"
```

The installer is idempotent - re-running skips files that already exist. Safe to run on a project that's been partially set up.

## How it works

**CLAUDE.md** is the entry point. Claude reads it on every session start. It explains the session continuity model, the auto-capture rules (decisions, feedback, gotchas), the size caps you must enforce when writing, and what NOT to capture.

**SESSION.md** holds the running state: what you last touched, what's in flight, what's next. It's gitignored so it doesn't churn your commits or expose work-in-progress thinking.

**MEMORY.md + memory/** is a tiered store. The index lives in MEMORY.md (always loaded). Individual memory files load on demand when their index entry matches the current task - keeps the always-on context small even as the memory grows.

**Three hooks** make the system deterministic instead of trust-Claude-to-remember:

- `SessionStart` cats SESSION.md and MEMORY.md into the session context before the first turn. No "Claude must remember to read X" dependency.
- `PostToolUse` runs `check-size.sh` after any Edit/Write. Warns to stderr if SESSION.md, MEMORY.md, or any memory file exceeds its line cap.
- `Stop` runs `session-checkpoint.sh` on session exit. Nags if you did real work without checkpointing SESSION.md.

## Why this design

Three principles drove the shape:

1. **Tiered loading.** Only CLAUDE.md + SESSION.md + MEMORY.md load every session. Individual memory files load on demand. The memory layer scales without burning context.
2. **Hooks for the things that must be reliable.** Recognising what counts as a decision is judgement (CLAUDE.md instruction). Injecting context on session start is deterministic (hook). Don't blur the two.
3. **One file per concern.** No megafile of "everything Claude should know." Each memory is one short file with one rule, one why, one how-to-apply.

## When not to use it

- For a one-off script or throwaway prototype - the install takes 5 seconds but the maintenance is real.
- If you already have a memory system that works for you - this opinionatedly replaces SESSION/MEMORY conventions.
- If you don't use Claude Code regularly enough for context loss to actually cost you time.

## Verify a fresh install

```bash
TESTDIR=$(mktemp -d) && cd "$TESTDIR"
~/dev/claude-primer/scripts/install.sh "smoke-test" "End-to-end install check"
find . -type f | sort
cd / && rm -rf "$TESTDIR"
```

Expected output: 6 files (CLAUDE.md + the five under `.claude/`).

## Run the tests

```bash
bash ~/dev/claude-primer/scripts/test-install.sh
```

Expected: `PASS: all scaffold scenarios` + `PASS: special characters handled safely`.

## License

MIT
