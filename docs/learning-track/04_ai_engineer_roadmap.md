# 04 — The Lab Roadmap: Staff AI Systems / Agentic Application Engineer

One page that shows the whole track as stages you **build through**. Each stage names its skills, the lab that proves
them, and where the curriculum (`00`–`03`) teaches it. A stage is done when its proof exists in this repo, not when
the reading is finished.

> **Provenance.** This roadmap was written for this repository from its own curriculum (`00`–`03`) and its stack
> decisions (`docs/decisions/0001`). Its stages, order, wording and proofs are original. Skill names such as
> "RAG", "embeddings" or "MCP" are ordinary industry terms. No text, diagram, layout or ordering was copied from any
> third-party roadmap. When you add to it, write in your own words and cite primary sources (papers, official SDK and
> protocol docs).

**Legend:** ✅ covered by a lab · 📖 concept only (read, no lab) · 🎯 elective (only when a real project needs it)

---

## The stages at a glance

| Stage | Theme | Phase | Proof (the thing that exists when you are done) |
|---|---|---|---|
| **S0** | The machine underneath | 0 | 5 foundation labs F1–F5 in `foundations/` |
| **S1** | A real system first (no AI) | 1 · Week 0 | Your primary domain's system of record, with tenancy and roles |
| **S2** | Talking to models well | 1 · Weeks 1–2 | Structured-output extraction with confidence, across 2 providers |
| **S3** | Knowing whether it works | 1 · Weeks 3–4 | Golden set, graders, eval report with confidence intervals, tracing |
| **S4** | Giving models hands | 1 · Weeks 5–6 | MCP tool server in the control plane, policy-checked |
| **S5** | Giving models knowledge | 1 · Weeks 7–8 | Ingestion pipeline + hybrid retrieval with cited answers |
| **S6** | Agents that can be trusted | 1 · Weeks 9–12 | Bounded agent + durable HITL workflow + streaming console |
| **S7** | Attacking your own system | 2 | Red-team suite in the local check, threat model write-up |
| **S8** | One platform, three domains | 3 | Shared parts in `platform/`, measured reuse across domains |
| **S9** | Staff-level judgement | 4 | Decision records: fine-tune vs RAG, self-host vs API, LLMOps |

---

## S0 — The machine underneath (Phase 0, ~5 weeks)

Learn just enough to reason about cost, latency, failure and measurement. Skip what does not change a decision
(`00` §2, the depth rule).

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Vectors, dot product, cosine similarity, what an embedding is | ✅ | `00` W1 | F1 semantic search |
| Probability, softmax, temperature / top-p / top-k, why errors compound over steps | ✅ | `00` W2 | F2 sampler |
| Statistics for evals: confidence intervals, paired tests, sample size, precision/recall, agreement | ✅ | `00` W3 | F3 `evalstats` |
| Training loop, attention, transformer block, tokenization | ✅ | `00` W4 | F4 tiny GPT |
| Pretraining → instruction tuning → preference tuning → reasoning models; why hallucination and injection happen | ✅ | `00` W5 | F5 |
| Inference: prefill vs decode, KV cache, quantization, constrained decoding, why prompt caching is cheap | ✅ | `00` W5 | F5 (local models via Ollama) |
| Choosing a model: closed APIs vs open-weight models; reading a model card; licence and data-retention terms | ✅ | `00` W5 | `03` Lab 0 model-choice note |
| Vision-language, image generation, speech (what each is and costs) | 📖 | `00` W5 | — |

**Exit:** `00` §5 exit check passes.

## S1 — A real system first, no AI (Week 0)

Agents are only useful against a real system of record. Build it before any model call (`02` T0, `03` Module 0B).

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Domain tables, APIs, roles, tenancy, audit trail | ✅ | `02` T0 | `03` 0B |
| Security baseline from day one: identity, tenant isolation, no personal data in traces, model output is untrusted | ✅ | `02` Security Baseline | every later stage |
| The trust boundary: Kotlin control plane acts, Python model service only proposes | ✅ | `01` §4 | the repo layout |

## S2 — Talking to models well (Weeks 1–2)

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Provider SDKs called directly; retries, timeouts, token and cost logging | ✅ | `03` Module 0 | Lab 0 |
| Prompt structure: system instructions, examples, role, reasoning prompts, delimiting untrusted input | ✅ | `02` T1 | `03` Module 1 |
| Context engineering: what goes in the window, in what order, and what stays out | ✅ | `02` T1 | `03` Module 1 |
| Context failure modes: too long, poisoned, distracted, conflicting; compaction and isolation for long runs | ✅ | `02` T1 | `03` Lab 2 step 6 |
| Structured outputs validated by schema; confidence and abstain paths | ✅ | `02` T1 | `03` Module 1 |
| Multimodal input: images and PDF pages next to text | ✅ | `01` Week 2 | `03` Module 1 |
| Prompt caching and choosing a cheaper model per step | ✅ | `01` Pillar 1 | `03` Module 7 |

## S3 — Knowing whether it works (Weeks 3–4)

The senior-to-Staff differentiator: every change is measured.

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Golden sets, code-based graders, model-as-judge graders calibrated against your own labels | ✅ | `02` T2 | `03` Module 2 |
| Regression evals: every production failure becomes a permanent test | ✅ | `01` Week 4 | `03` Module 2 |
| Tracing every model and tool call; prompt and model versioning | ✅ | `02` T2 | `03` Module 2 (Langfuse) |
| Synthetic eval data and its limits | ✅ | `02` T2 | `03` Module 2 |
| Feedback from real use: edit distance on suggestions, accept/reject rates | ✅ | `01` Pillar 4 | `03` Module 7 |

## S4 — Giving models hands (Weeks 5–6)

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Tool design: narrow, typed, idempotent, with errors the model can act on | ✅ | `02` T3 | `03` Module 3 |
| MCP: hosts, clients, servers, transports; server in Kotlin, client in Python | ✅ | `02` T3 | `03` Module 3 |
| Policy checks before every side effect | ✅ | `02` T3 | `03` Module 3 → S7 |
| Framework literacy: read an agent framework well enough to judge what it hides and when it earns its place | ✅ | `02` T3 | `03` Lab 3 step 4 |

## S5 — Giving models knowledge (Weeks 7–8)

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Ingestion: parsing and OCR, cleaning, chunking, batch embedding, incremental re-index, deletes, re-embedding | ✅ | `02` T4 A | `03` Module 4A |
| Vector indexes (HNSW), hybrid keyword + vector search, reranking, retrieval metrics | ✅ | `02` T4 B | `03` Module 4B |
| When Postgres + `pgvector` stops being enough, and what a dedicated vector store changes | ✅ | `02` T4 B | `03` Lab 4B step 6 |
| Text-to-SQL on read-only views; routing a question to documents or data | ✅ | `02` T4 B | `03` Module 4B |
| Grounded answers with citations; refusing when nothing is found | ✅ | `02` T4 B | `03` Module 4B |
| Agent memory: short-term state vs long-term memory, and what must never be remembered | ✅ | `02` T4 | `03` Modules 4B / 6 |

## S6 — Agents that can be trusted (Weeks 9–12)

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Workflow patterns (chain, route, fan-out, evaluator loop) before autonomy | ✅ | `02` T5 | `03` Module 5 |
| Bounded agent loops: step budget, cost budget, stop conditions | ✅ | `02` T5 | `03` Module 5 |
| Durable execution and human approval pauses | ✅ | `02` T6 | `03` Module 6 |
| Streaming UX, partial results, graceful degradation when a model or tool fails | ✅ | `02` T7 | `03` Module 7 |
| Releasing AI changes: eval gate → shadow → canary → rollout | ✅ | `03` Module 7 | Lab 7 |
| Building with AI coding agents: using them well, and what makes a codebase easy for them | ✅ | `03` §0 B | `03` Lab 7 step 8 |

## S7 — Attacking your own system (Phase 2, 4 weeks)

Theory and depth come from the companion **AI security track** (`AI_workspace/ai-security/`, modules M01–M22);
each S-module in `03` names the modules to read first.

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Tool authorization, least privilege, sandboxing (the confused deputy) | ✅ | `02` Sec 1 | `03` S1 |
| Direct and indirect prompt injection; exfiltration paths | ✅ | `02` Sec 2 | `03` S2 |
| Multi-tenant retrieval and cache isolation | ✅ | `02` Sec 3 | `03` S3 |
| Personal and health data minimization, governance, data classification | ✅ | `02` Sec 4 | `03` S4 |
| Red-team suites, input/output guardrails (incl. moderation classifiers), audit trails | ✅ | `02` Sec 5 | `03` S5 |
| Fairness in decisions about people (credit, claims, care) | ✅ | `02` Sec 4 | `03` Lab S4 fairness eval |

## S8 — One platform, three domains (Phase 3, ~3 weeks per domain)

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Promote shared parts into `platform/` only when a second domain needs them | ✅ | `01` §5b | Phase 3 |
| Measure leverage: how much faster domain 3 was than domain 1, and why | ✅ | `01` §5b | Phase 3 write-up |

## S9 — Staff-level judgement (Phase 4, ~1 per month)

| Skill | Status | Learn | Prove |
|---|---|---|---|
| Fine-tune vs RAG vs prompting, decided by evals | ✅ | `00` S-D1 | decision record |
| Self-hosted serving and a cost model | ✅ | `00` S-D2 | load-test report |
| LLM gateway, per-tenant cost, online monitoring, drift, model upgrades | ✅ | `00` S-D4 | design doc |
| Paper-reading habit | ✅ | `00` S-D3 | reading notes |
| Multi-agent and agent-to-agent protocols, computer use, voice agents, graph retrieval | 🎯 | `00` S-D5 | when a project needs one |

---

## How to use this page

- Find your current stage; the curriculum doc in the **Learn** column is what to study, the **Prove** column is what to
  build.
- A new skill goes into the curriculum section where you will meet it (basics in `00`/`02`, lab in `03`), then gets a
  row here and in the concept map in `README.md` — never a separate section.
- Keep this page short: details belong in `00`–`03`.
