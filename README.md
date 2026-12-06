# agentic-systems-lab

**From math foundations to Staff-level agentic AI engineering:** statistics, transformers and LLMs, then production
agents (evals, MCP tools, RAG pipelines, human-in-the-loop approvals) and agent security, all hand-built as three domain
applications on one shared platform.

> **Status:** Phase 0 (foundations) is next. The three apps run end to end as a **build skeleton**: each console shows
> whether its control plane and model service are up. There is no domain or AI code yet. Every result in this README
> will link to the eval run that produced it, with its sample size.

---

## What this repository is

A learning track for a fullstack lead becoming a **Staff AI Systems / Agentic Application Engineer**: the engineer who
builds the software *around* the model so that probabilistic LLM output becomes reliable, observable, secure product
features. It does not cover training foundation models or customer-facing field work.

Everything in `foundations/` and `apps/` is **built by hand by the owner** as the track progresses (see
[AGENTS.md](AGENTS.md)). The build plumbing (Bazel, images, dev stack) came from a template and is labelled as such.

| Phase | What | Length |
|---|---|---|
| **0 — Foundations** | Vectors, probability, **statistics for evals**, neural nets → transformers → LLMs → agents, to the depth the role needs | ~5 weeks |
| **1 — Core agentic engineering** | On the **primary** domain app: base app (no AI) → structured outputs → evals → MCP tools → data pipeline & RAG → workflows → HITL → streaming UX | Week 0 + 12 weeks |
| **2 — Security track** | Tool authorization, prompt-injection defences, tenant isolation, PII, red-team tests | 4 weeks |
| **3 — Domains 2 & 3** | The other two apps on a shared `platform/`, with the time saved measured | ~3 weeks each |
| **4 — Staff deep-dives** | Fine-tune vs RAG vs prompting, self-host vs API, LLMOps, papers | ongoing |

The full curriculum, with every lab and its done criteria, is in [`docs/learning-track/`](docs/learning-track/README.md).

## The three domain apps

| App | System of record (Week 0, no AI) | Agentic capstone |
|---|---|---|
| [`apps/fintech`](apps/fintech/README.md) | Payments & disputes back office | Dispute & treasury copilot |
| [`apps/insurance`](apps/insurance/README.md) | Policy & claims system | Claims triage & settlement copilot |
| [`apps/healthcare`](apps/healthcare/README.md) | Clinic scheduling & prior authorization (synthetic data) | Prior-auth & clinical intake copilot |

Each app is a separate application with its own protos, services, console, images and ports. Code that a second app
needs moves into [`platform/`](platform/README.md); nothing is shared before then.

## Architecture: the language boundary is the trust boundary

```mermaid
flowchart LR
    User["Operator<br/>(analyst, adjuster, clinician)"] --> Console["Console<br/>React + TypeScript"]
    Console -->|"REST + SSE"| CP

    subgraph CP["Control plane — Kotlin (decides and acts)"]
        API["System of record · auth · tenancy · audit"]
        WF["Workflows · approvals (HITL)"]
        Tools["MCP tool servers · policy checks"]
        Ret["Tenant-filtered hybrid retrieval"]
    end

    CP -->|"gRPC: context already filtered"| MS
    MS -->|"typed proposals only"| CP

    subgraph MS["Model service — Python (proposes only)"]
        LLM["LLM client · structured outputs"]
        Agent["Bounded agent loop (MCP client)"]
        Pipe["Parse · chunk · embed"]
        Ev["Evals"]
    end

    LLM --> Models["Frontier · fast · local (Ollama)"]
    CP --- DB[("PostgreSQL + pgvector")]
```

- The **control plane** (Kotlin) owns the database and every side effect. Auth, tenancy and policy are enforced in code.
- The **model service** (Python) is the only code that calls a model. It never touches the database and can only
  return a typed **proposal**.
- If the model is fooled (for example, by prompt injection in a document), the worst it can produce is a bad proposal that
  the control plane rejects.

The decision record: [docs/decisions/0001-stack-and-repository-layout.md](docs/decisions/0001-stack-and-repository-layout.md).

## Getting started

**Needs:** [direnv](https://direnv.net/) (hooked into your shell) and Docker. Nothing else to install.

```bash
direnv allow                                       # once after cloning (and when .envrc changes)
cp .env.example .env                               # when you need API keys (Phase 1); .env is git-ignored
```

On every `cd` into the repository, direnv puts **pinned** `bazel`, `node`, `pnpm`, `uv` and `shellcheck` first on your
`PATH` (DotSlash files in `tools/dotslash/`, downloaded and checksum-verified once) and loads your keys from `.env`.
Bazel then fetches everything the build needs (JDK 25, Kotlin, Python, Node and every library), pinned and locked.
Inside `foundations/`, direnv also activates the Phase 0 Python environment.

```bash
tools/check.sh                                     # every local check: pins, Bazel format, ShellCheck, all tests
tools/check.sh --fast                              # the same without the tests
bazel test //apps/fintech/...                      # one app's tests
./tools/e2e/run.sh fintech                         # one app from source with hot reload (console: http://127.0.0.1:5191)
./tools/e2e/kill.sh fintech                        # stop a stack left running

bazel run //apps/fintech/deploy:load_images        # or: production images for one app
docker compose -f apps/fintech/deploy/compose.yaml up -d   # console: http://localhost:8291
```

| App | Dev console | Control plane (dev) | Model service (dev) | Image-based console |
|---|---|---|---|---|
| fintech | 5191 | 8191 | 50071 | 8291 |
| insurance | 5192 | 8192 | 50072 | 8292 |
| healthcare | 5193 | 8193 | 50073 | 8293 |

All three can run at the same time. Phase 0 runs outside Bazel: see [`foundations/README.md`](foundations/README.md).

## Repository layout

| Path | What lives there |
|---|---|
| `docs/learning-track/` | The curriculum: foundations, role plan, topic basics, labs, concept map |
| `docs/decisions/` | Architecture decision records |
| `foundations/` | Phase 0 labs F1–F5 (plain Python + `uv`, outside Bazel) |
| `apps/<domain>/control_plane/` | Kotlin control plane (decides and acts) |
| `apps/<domain>/model_service/` | Python model service (proposes only) |
| `apps/<domain>/console/` | React console |
| `apps/<domain>/deploy/`, `apps/<domain>/smoke/` | Compose stack of the app's images; smoke test of the real binaries |
| `proto/lab/<domain>/` | gRPC contracts between each app's control plane and model service |
| `platform/` | Parts shared by more than one app, promoted in Phase 3 |
| `writeups/` | Staff artifacts: eval reports, design docs, decision records, threat models |
| `rules/`, `tools/`, `docker/` | Bazel macros, local dev stack, dev images |
| `.envrc`, `tools/dotslash/` | direnv setup and pinned host tools (upgrade: `tools/dotslash_update.sh <tool> <version>`, then `tools/check_toolchain_pins.sh`) |

## Results

Filled in only once measured, each linked to the run that produced it.

| Metric | Target | Measured |
|---|---|---|
| Extraction accuracy vs baseline (95% CI, n) | report | — |
| Retrieval recall@5, hybrid vs vector-only | report | — |
| Refusal accuracy on unanswerable questions | ≥ 90% | — |
| Unauthorized tool calls executed under prompt injection | 0 | — |
| Cross-tenant leaks in retrieval and caches | 0 | — |
| Time per case, before vs after AI (Week 0 baseline) | report | — |
| Days per module, domain 2 vs domain 1 (platform leverage) | report | — |

## Data

Only public or synthetic data (PaySim, CFPB complaints, CORD, Texas DOI specimen policies, Synthea, MTSamples,
OpenFDA …). Never real customer or patient data.

## License

[MIT](LICENSE).
