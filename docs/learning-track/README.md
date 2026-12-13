# AI Engineer Learning Track — Fullstack Lead → Staff AI Systems / Agentic Application Engineer

Read in order:

| # | Doc | What it gives you | Phase |
|---|---|---|---|
| 00 | [`00_foundations_math_to_llms.md`](00_foundations_math_to_llms.md) | Just-enough math, **statistics for evals**, and how neural nets → transformers → LLMs → GenAI → agents fit together; the depth rule (what to learn, what to skip); 5 hand-built labs; Staff deep-dives | Phase 0 (~5 wks) + Phase 4 |
| 01 | [`01_ai_systems_agentic_security_engineer_plan.md`](01_ai_systems_agentic_security_engineer_plan.md) | The role, the 5 pillars, the Week 0 base app + 12-week core plan, the 4-week security track, career positioning, path to Staff | Overview of all phases |
| 02 | [`02_topic_basics_and_domain_projects.md`](02_topic_basics_and_domain_projects.md) | Day-one security baseline, the domain base app (T0), basics per topic in build order (T1–T7) + Fintech / Insurance / Healthcare project ideas and the unified capstone | Phases 1–2 |
| 03 | [`03_agentic_ai_curriculum_and_labs.md`](03_agentic_ai_curriculum_and_labs.md) | Open datasets, modules 0, 0B (domain base app), 1–7 (4A data pipeline, 4B retrieval) and S1–S5 with concrete labs and done criteria | Phases 1–2 |
| 04 | [`04_ai_engineer_roadmap.md`](04_ai_engineer_roadmap.md) | The whole track on one page as stages S0–S9: skills, where each is learned, and the proof that ends each stage | All phases |

**Timeline:** Phase 0 Foundations (~5 weeks) → Phase 1 Core Agentic on your primary domain (Week 0 base app +
12 weeks) → Phase 2 Security (4 weeks) → Phase 3 the other two domains on the shared platform (~3 weeks each) →
Phase 4 Staff deep-dives (ongoing, ~1 per month; can overlap Phase 3). At 8–10 hours/week, Phases 0–2 take about
5 months and Phase 3 about 1.5 more.

**Companion track — AI security:** the full AI security roadmap and material (security basics for AI, attacks on
models, LLM and agent security, AI infrastructure, governance; modules M01–M22) lives outside this repo in
`AI_workspace/ai-security/` (moving to `engineering-notebook/ai-security/`). Phase 2's S1–S5 below are the hands-on
application of it; each S-module in `03` names the modules to read first.

**One rule throughout:** build every lab with your own hands, in one repo, and write a short note on what you learned.

## Concept Map — Where Each Concept Is Learned

Use this to check coverage. If a concept you meet at work is missing here, add a row before studying it.

| Area | Concept | Learn (basics) | Build (lab) |
|---|---|---|---|
| **Math & stats** | Vectors, dot product, cosine similarity | `00` W1 | F1 |
| | Probability, softmax, sampling (temperature/top-p), compounding error | `00` W2 | F2 |
| | Statistics for evals: CIs, paired tests, sample size, precision/recall, kappa | `00` W3 | F3 → `03` Module 2 |
| | Entropy, cross-entropy, perplexity | `00` W2 | F2 |
| **Models** | Gradients, training loop, overfitting | `00` W4 | F4 |
| | Attention, transformer block, tokenization (BPE) | `00` W4 | F4 |
| | Pretraining → SFT → RLHF/DPO → RL reasoning models; why hallucination & injection happen | `00` W5 | F5 |
| | Inference: prefill/decode, KV cache, quantization, constrained decoding | `00` W5 | F5 |
| | GenAI landscape: vision-language, CLIP, diffusion, speech | `00` W5 | — (concept only) |
| | Choosing a model: closed vs open-weight, model cards, licence and data-retention terms | `00` W5 | `03` Lab 0 |
| **How it connects** | Tokens vs embeddings vs prompt; one request end to end | `00` §1 | `03` 4A–4B |
| **Application** | Domain system of record (the app agents integrate with) | `02` T0 | `03` 0B |
| | Provider SDKs, retries, timeouts, token/cost logging | `03` Module 0 | Lab 0 |
| | Context engineering, structured outputs, confidence | `02` T1 | `03` Module 1 |
| | Context failure modes (too long, poisoned, distracted, conflicting) | `02` T1 | `03` Module 2 |
| | Evals, tracing, prompt/model versioning, synthetic eval data | `02` T2 | `03` Module 2 |
| | Tool design, MCP servers & clients | `02` T3 | `03` Module 3 |
| | Agent framework literacy (without lock-in) | `02` T3 | `03` Module 3 |
| | Working with AI coding agents | `03` §0 B | `03` Module 7 |
| **Data** | Ingestion pipeline: parsing/OCR, cleaning, chunking, batch embedding, queues, incremental re-index, deletes, re-embedding, outbox sync | `02` T4 Part A | `03` Module 4A |
| | Vector indexes (HNSW), hybrid search, reranking, retrieval metrics | `02` T4 Part B | `03` Module 4B |
| | When `pgvector` stops being enough | `02` T4 Part B | `03` Module 4B |
| | Structured data: text-to-SQL on read-only views, question routing | `02` T4 Part B | `03` Module 4B |
| | Agent memory (short-term vs long-term) | `02` T4 | `03` Module 4B / 6 |
| **Agents** | Workflow patterns vs bounded agent loops | `02` T5 | `03` Module 5 |
| | Durable execution, human-in-the-loop approvals | `02` T6 | `03` Module 6 |
| | Streaming UX, graceful degradation | `02` T7 | `03` Module 7 |
| **Platform** | Shared parts promoted into `platform/`; leverage measured across domains | `01` §5b | Phase 3 |
| **Production** | Model routing, caching, cost/latency | `01` Week 12 | `03` Module 7 |
| | Releasing AI changes: eval gate → shadow → canary → rollout | `03` Module 7 | Lab 7 |
| | LLM gateway, per-tenant cost, online monitoring, drift, model upgrades | `00` S-D4 | Staff |
| | Fine-tune vs RAG vs prompting; self-host vs API | `00` S-D1, S-D2 | Staff |
| **Security** | Day-one baseline (identity, tenancy, no PII in traces, untrusted output) | `02` Security Baseline | every module |
| | Tool authorization, prompt injection, tenant isolation, PII, red-team CI | `02` Part 2; AI security track M03–M20 | `03` S1–S5 |
| | Fairness in decisions about people | `02` Security Topic 4 | `03` S4 |
| **Electives** | Multi-agent / A2A, computer-use, voice agents, GraphRAG, fine-tuning data pipelines | `00` S-D5 | when needed |
