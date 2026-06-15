# Lorefall

[![ci](https://github.com/2nd-Bird/lorefall/actions/workflows/ci.yml/badge.svg)](https://github.com/2nd-Bird/lorefall/actions/workflows/ci.yml)

**You already pay for two strong coding agents. Make them disagree before you commit to a plan.**

Lorefall is a [Claude Code](https://claude.com/claude-code) skill for the **high‑stakes calls** of a
project — planning, analysis, audits, hard decisions, merge reviews. You fire it explicitly with
**`/lorefall <your task>`**; it takes that one hard task, fans it out to **Opus 4.8 and GPT‑5.5 (via the
Codex CLI) in parallel** — each working the problem independently, with web search and a shell, neither
seeing the other's work — then has Opus **judge** both attempts into one executable artifact, grounded in
where they agreed, where they clashed, what only one of them saw, and what they both missed.

It **never auto‑triggers** and you **never pick a mode**: a panel costs N× the tokens of a single answer, so
*when* to spend it is your call (like deliberately choosing the top‑tier model), and the judge infers the
mode from your task (defaulting to `plan`). Planning is the default and the main use; the other modes are
there when you need them.

The name is the whole idea: *lore* — the way Claude **Fable 5** (the Mythos‑tier model that sits *above*
Opus) *judges* — *falls* out of the tier you can't run and into the **Claude + Codex subscriptions you
already pay for**. Concretely, the judge wears a short **distillation of Fable 5's own system prompt** — just
its judgment posture (evidence over assertion, blind‑spot hunting, stable judgment), none of the product
machinery. No extra API bill, no higher tier: two coding agents you already have, plus a Mythos‑tier *way of
judging* on top.

```
  /lorefall <one task>
          │                  ┌──────────────┐
          │            ┌───▶ │  Opus 4.8    │ ──┐   (web + shell, independent, blind)
          ▼            │     └──────────────┘   │    ┌──────────────┐
        fan out ───────┤                         ├─▶ │   Opus 4.8   │ ──▶ one executable artifact
                       │     ┌──────────────┐   │    │  (judge +    │     (mode-shaped) + audit trail
                       └───▶ │  GPT‑5.5      │ ──┘    │  synthesize) │     (consensus · contradictions ·
                             │  (Codex CLI) │        └──────────────┘      partial · unique · blind spots)
                             └──────────────┘
```

## Why this exists

A single model planning your work is *confidently wrong* in ways you can't see from one answer. Run the same
task independently twice and the reasoning paths, tool calls, and sources diverge — even for the *same*
model. Synthesizing two independent attempts beats running one. Lorefall harvests that divergence instead of
manufacturing it: **no "skeptic" / "optimizer" personas** — every panelist gets your task verbatim and
answers it straight. The judge is where the answers meet.

## How it's different from `fusion-fable`

Lorefall is a focused **fork** of the excellent
[`fusion-fable`](https://github.com/duolahypercho/fusion-fable) (general‑purpose panel→judge), tuned for
deliberate, file‑producing judgment work. The differences are deliberate:

- **Explicit‑only, cost‑aware.** fusion‑fable can auto‑trigger on intent; Lorefall fires *only* when you run
  `/lorefall`, so you decide when to spend a panel — its whole reason for existing is keeping that cost
  under your control.
- **The result is a file**, not a chat message — for `plan` that's `Context / files to change / steps /
  existing code to reuse / risks / how to verify`, at a granularity you can start from immediately. Chat
  gets a concise Fable‑voice synthesis and the path.
- **An audit trail you can trust the artifact by**: a Decision‑provenance table plus the five‑section audit
  trail live in the file, every decision attributed to the panelist that raised it.
- **Modes without the prompt**: `plan` (default) / `analysis` / `audit` / `hard-decision` /
  `merge-judgment`, inferred from your task — all non‑mutating.
- **Graceful downgrade**: no Codex CLI? It falls back to two independent Opus 4.8 runs (`opus4.8-4.8`).

## The panels

| Slug | Panel | Requires |
| --- | --- | --- |
| `opus4.8-gpt5.5` | Opus 4.8 + **GPT‑5.5** (Codex CLI) in parallel → Opus judges | the `codex` CLI (default) |
| `opus4.8-4.8` | the **same prompt run twice** as two independent Opus 4.8 panelists → Opus judges | nothing |

## Requirements

Lorefall is **standalone** — it does *not* depend on any other skill. The GPT‑5.5 panelist is invoked by
the bundled `scripts/run_codex.sh`, which calls `codex exec` directly.

- **[Claude Code](https://claude.com/claude-code)** (the CLI), with the session model set to **Opus 4.8**.
  The panelist subagents and the judge inherit the session model, so on another model the slug is nominal,
  not literal. Lorefall uses Claude Code's subagents and local shell — see *Where it runs* below.
- A **shell**: macOS, Linux, or **Windows via WSL** (the scripts are bash; Windows users run Claude Code +
  Codex inside WSL).
- **For the default `opus4.8-gpt5.5` panel — the [Codex CLI](https://github.com/openai/codex):**
  - the binary must be named **`codex`** and be **on `PATH`** (the script runs `command -v codex`; if it's
    missing, Lorefall automatically drops to the `opus4.8-4.8` panel — it never hard‑fails).
  - **logged in / authenticated**: either a ChatGPT plan with GPT‑5.5 access (`codex login`) **or** an
    `OPENAI_API_KEY` — whichever you already use. Lorefall does not configure auth; it uses your existing
    Codex setup, so it runs **inside your subscription**.
  - a recent **`codex exec`** that accepts `--cd`, `-s workspace-write`, `-c tools.web_search=true`,
    `-c model_reasoning_effort=…`, and `-o` (tested against `codex-cli` **0.139**; older builds may differ).
  - the **model is taken from your Codex config** (`~/.codex/config.toml`) — `run_codex.sh` passes no `-m`,
    so it uses whatever default *you* have set. If your default isn't GPT‑5.5, that's the model that
    answers; edit your config or the script if you want to pin one.
- The **`opus4.8-4.8` panel needs nothing** beyond Claude Code on Opus — zero external setup.

### Where it runs

This is a **Claude Code skill** (directory‑based, runs with your local permissions). It needs your machine's
shell and your locally‑installed, logged‑in `codex` — and it uses Claude Code subagents to run the panel.

**It does not run in Claude Desktop or the claude.ai web app.** Those run skills as zipped uploads inside a
managed sandbox that has neither your local Codex login nor subagents, so the panel can't be assembled there.
If you only use Claude Desktop/web, this skill isn't for your setup (yet).

## Install

```bash
git clone https://github.com/2nd-Bird/lorefall.git
cd lorefall
./install.sh
```

Installs the skill to `~/.claude/skills/lorefall` and the command to `~/.claude/commands/lorefall.md`.
Restart Claude Code (or `/reload-skills`).

## Use it

Lorefall is **explicit‑invocation only** — you fire it, it never auto‑triggers on a "plan this" / "analyze
this" intent. A panel is N× the tokens of a single answer, so *when* to spend it is your call, the same way
you'd deliberately pick the top‑tier model. And you **never pick a mode**: give it the task and the judge
infers the mode (defaulting to `plan`); the `<mode> --` form is an optional override, not a step you have to
think about.

```bash
/lorefall <your task>                 # mode inferred from the task; defaults to plan
/lorefall audit -- <your task>        # optional: force a mode
```

Every run writes the artifact to a single file — the body (for `plan`: the plan itself), a **Decision
provenance** table, and the five‑section audit trail (**Consensus / Contradictions / Partial coverage /
Unique insights / Blind spots**), each point attributed to the panelist that raised it. In chat you get back
a **concise, Fable‑voice synthesis** — the decision, the few choices that matter, any unresolved high‑impact
conflict in one line, and the path to the file — not the full report.

## The Fable persona

The judge wears the **[Fable persona](skills/lorefall/references/fable_persona.md)** — the judgment posture
of Claude Fable 5, the Mythos‑tier model that sits above Opus. We distilled it from Fable 5's own system
prompt down to the part that matters for judging: not its product machinery (tools, citations, artifacts,
safety), but its *way of judging* — evidence over assertion, effort proportional to difficulty, active
blind‑spot hunting, stable judgment over long inputs.

**The full original prompt is not bundled here** — the judge reads only the short distilled persona, which is
all the judging behavior needs. That's the whole pitch: *lore falls* — the Mythos‑tier way of judging,
distilled into the Opus + Codex subscriptions you already pay for.

## Modes

Planning is the default and the main use, but the same panel→judge engine drives other high‑stakes,
**non‑mutating** judgment work — it investigates and produces a file, it never changes your code or merges
anything:

```
/lorefall <task>                # mode inferred from the task (defaults to plan)
/lorefall <mode> -- <task>      # optional: pin the mode explicitly
```

| Mode | Produces |
| --- | --- |
| `plan` (default) | an executable implementation PLAN |
| `analysis` | an analysis + recommendation |
| `audit` | severity‑tagged findings |
| `hard-decision` | an ADR‑style decision |
| `merge-judgment` | a merge verdict + integration plan (it does **not** perform the merge) |

Each mode keeps the same independence, evidence‑first judging, five‑section audit trail, and concise
Fable‑voice chat reply; only the deliverable shape changes. See
[`skills/lorefall/references/modes.md`](skills/lorefall/references/modes.md).

## Cost & latency

A panel costs roughly N× a single answer in tokens and runs as slow as its slowest panelist. That's the
trade: spend more to stop being confidently wrong where a bad plan is expensive. It runs inside your existing
Claude Code + Codex subscriptions — but it does **not** bypass their usage limits, and we make no guarantee
about quotas or extra API charges. For quick, low‑stakes planning, just ask one model.

## Development

```bash
bash tests/smoke.sh        # existence + unit + integration + shellcheck (skipped if not installed)
LF_REQUIRE_SHELLCHECK=1 bash tests/smoke.sh   # as CI runs it (shellcheck mandatory)
bash tests/e2e_manual.sh   # optional: real codex, read-only, asserts worktree is unchanged
```

CI (`.github/workflows/ci.yml`) runs the smoke suite + ShellCheck on **Ubuntu and macOS** for every push
and PR — the macOS leg deliberately exercises the `gtimeout`/bash watchdog fallback (no GNU `timeout` there).
The real‑codex E2E is **not** a CI gate (it needs your Codex auth); run `tests/e2e_manual.sh` locally instead.

**Maintainers — branch protection for `main`** (GitHub → Settings → Rules/Branches): require a PR, require
status checks `ci / smoke (ubuntu-latest)` and `ci / smoke (macos-latest)` to pass, require conversation
resolution, and disallow force‑push/deletion. Set this only after the `ci` workflow has run once so the
check names are registered.

## Disclaimer

Not affiliated with or endorsed by Anthropic or OpenAI. *Claude*, *Opus*, *Fable*, and *Codex* are
trademarks of their respective owners and are used here only descriptively, to say what this tool is
compatible with. This project does not redistribute Anthropic's system prompt.

## License

MIT — see [LICENSE](LICENSE). Derived from `fusion-fable` (MIT); see [NOTICE.md](NOTICE.md).
