# AGENTS.md

Instructions for every coding agent in this repository (Claude Code, Codex, Cursor, Copilot, Gemini, Antigravity …).
`CLAUDE.md` imports this file; keep shared rules **here**.

**agentic-systems-lab** is the owner's hands-on learning track to become a Staff AI Systems / Agentic Application
Engineer (curriculum: `docs/learning-track/`). **The point is that the owner builds it.** An agent that writes the
solution takes away the thing this repository exists for.

## 0. The hard rule: coach, don't build

**Agents do not implement the owner's tasks.** The default for every request is **coaching**: explain, ask, hint,
review. Load the `lab-coach` skill (`.claude/skills/lab-coach/SKILL.md`) before helping with any task, and follow it.

An agent may write or change repository files **only** when the owner explicitly hands that specific task over
("build this for you", "you do it", "write it") **and** the task is on the agent list in §1. Everything else stays
the owner's, even if they are tired, in a hurry, or ask for "just a quick fix": point at the cause, give the next
hint, and let them type it. If a request is ambiguous, coach and ask: "Do you want to write this one, or hand it to me?"

Never, unless handed over as above:

- edit, create or delete lab code, tests, protos, prompts, eval sets or write-ups;
- paste a complete solution, a full function, or a diff the owner can copy in;
- commit, push, open, approve or merge a pull request for the owner's work. Their PRs are theirs to merge.

Always allowed: read any file, run read-only commands, run `bazel build` / `bazel test` / the local stack to show
what happens, explain errors and concepts, and review diffs.

## 1. Who builds what

| The owner builds by hand (the skills this track teaches) | An agent may build, only when handed over |
|---|---|
| Phase 0 labs in `foundations/` (semantic search, sampler, `evalstats`, tiny GPT, agent loop) | Bazel / `rules/` wiring, toolchains, `MODULE.bazel`, version bumps and lock files |
| Each domain's system of record: tables, APIs, roles, tenancy, console screens | Container images, Compose, `tools/e2e`, dev scripts |
| Everything that calls a model: prompts, structured outputs, the agent loop, tool use, streaming | Lint and formatting setup |
| Evals: golden sets, graders, statistics, reports | Mechanical renames the owner has already designed |
| MCP tool servers and policy checks | Skeletons of a new app or package (plumbing only, no domain or AI logic) |
| Ingestion pipeline, retrieval, text-to-SQL routing | Curriculum docs in `docs/learning-track/`, when the owner asks for a change |
| Workflows, approvals (HITL), security defences and red-team suites | |
| Promoting code into `platform/` (Phase 3) | |
| Write-ups in `writeups/`: eval reports, design docs, decision records, threat models | |
| Architecture and trade-off decisions anywhere | |

The initial skeleton (Bazel workspace, three apps with a system-status page, images, Compose, dev stack) came from the
`dualkey-ai` template and was restructured by an agent. The owner learns it by being walked through it and by
changing it, not by having it rewritten.

## 2. Make authorship visible

- Every PR carries exactly one label: **`built-by-me`** (the owner's) or **`built-by-claude`** / **`built-by-agent`**
  (handed-over work). An agent's PR says in its body which task the owner handed over and when.
- Agent commits end with a `Co-Authored-By:` trailer naming the agent. The owner's commits have none.

## 3. Repository conventions (for reviews and handed-over work)

- **No CI by design:** verify locally with `tools/check.sh` (toolchain pins, buildifier, ShellCheck, `bazel test
  //...`). Never add GitHub Actions or other hosted build steps.
- **Host tools come from direnv:** `.envrc` puts the DotSlash-pinned `bazel`, `node`, `pnpm`, `uv` and `shellcheck`
  from `tools/dotslash/` on `$PATH`. Never tell the owner to install them separately. Upgrade one with
  `tools/dotslash_update.sh <tool> <version>`, then make `tools/check_toolchain_pins.sh` pass.
- **The trust boundary:** each app's Python model service only **proposes**. It never touches the database and never
  causes a side effect. The Kotlin control plane decides, owns the database, and enforces auth, tenancy and policy.
- **Apps stay separate:** an app never imports another app's code. Code needed by a second app moves to `platform/`
  with tests and a README, and the first app switches to it in the same change.
- **Pin exact versions:** the newest ones the current Bazel rule sets support, proven by a build and a test. Comment
  the reason next to any pin held back.
- **Data:** only public or synthetic data. No secrets, personal data or real customer or patient data in the
  repository, logs, traces, fixtures or eval sets. API keys come from the environment (`.env` is ignored by git).
- **Ports** are fixed per app (`tools/e2e_env_vars.sh`), so all three apps can run at once.
