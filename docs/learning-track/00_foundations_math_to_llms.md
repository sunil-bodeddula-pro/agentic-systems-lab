# Phase 0 — Foundations: From Math to LLMs to Agents
## Just Enough Math, Statistics & Model Internals for an AI Systems / Agentic Application Engineer

> **Read this first.** This is the first phase of the learning track. The other docs build on it:
> `01_ai_systems_agentic_security_engineer_plan.md` (role and plan), `02_topic_basics_and_domain_projects.md`
> (topic basics and domain projects), `03_agentic_ai_curriculum_and_labs.md` (datasets and labs).
>
> **Length:** ~5 weeks at 8–10 hours/week. **Output:** five small hand-built labs in one `foundations/` folder of your
> learning repo, plus a one-page "explain it" note for each week.

---

## 1. The Whole Track at a Glance

| Phase | What | Where | Length |
|---|---|---|---|
| **Phase 0 — Foundations** | Math, statistics and model internals **to the depth the role needs** | this doc | ~5 weeks |
| **Phase 1 — Core Agentic Engineering** | Domain base app (Week 0), then structured outputs, evals, MCP tools, RAG, workflows, HITL, streaming UX | `01` Part 1, `02` Part 1, `03` Part 1 | Week 0 + 12 weeks |
| **Phase 2 — Security Track** | Tool authorization, prompt injection, tenant isolation, PII, red-team CI | `01` Part 2, `02` Part 2, `03` Part 2 | 4 weeks |
| **Phase 3 — Domains 2 & 3** | Rebuild the flow for the other two domain apps, promoting shared parts into `platform/` | `01` §5b | ~3 weeks per domain |
| **Phase 4 — Staff Deep-Dives** | Fine-tuning vs RAG vs prompting, self-hosted serving and cost, LLMOps, reading papers, electives | §7 of this doc + `01` §10 | ongoing, ~1 module/month |

```
 Vectors ──► Embeddings ──────────────────────────────────────► RAG / retrieval (Phase 1, Modules 4A–4B)
 Probability ──► Softmax & sampling ──► Next-token prediction ─► Temperature, logprobs, structured outputs
 Statistics ──────────────────────────────────────────────────► Evals: is B really better than A? (Module 2)
 Gradients ──► Neural nets ──► Attention ──► Transformer ──► LLM (pretrain → SFT → RLHF/RL) ──► Tool calling ──► AGENTS
                                                              │
                                                              └─► Inference: prefill/decode, KV cache ─► latency & cost
```

**Generative AI** is the umbrella term for models that *produce* content (text, images, audio, code). LLMs are the
text (and increasingly multimodal) branch of it. An **agent** is an LLM placed in a loop with tools, memory and an
environment, where your software decides what is allowed and when to stop.

### One request, end to end — where tokens, embeddings and the LLM each fit

The most common confusion: **you do not store tokens in a vector database.** These are three different things:

| Thing | What it is | Where it lives | Made by |
|---|---|---|---|
| **Token** | A sub-word ID the LLM reads and writes (`"refund"` → `[19421]`) | Only inside one model call; never stored | The model's **tokenizer** |
| **Embedding (vector)** | A list of ~768–3072 numbers that captures a text's meaning | Stored in the vector index, next to the original text | An **embedding model**, a different model from the chat LLM |
| **Prompt** | Plain text: instructions + retrieved chunk text + the user's question | Built fresh for every request | **Your code** |

```
OFFLINE (ingestion pipeline, once per document or change)
  raw document ─► parse ─► clean ─► chunk ─► EMBEDDING MODEL ─► vector ─► store {chunk text, vector, metadata}
                                              (tokenizes internally; tokens are thrown away)

ONLINE (every user request)
  question ─► EMBEDDING MODEL ─► query vector ─► nearest chunk vectors ─► their TEXT
          ─► your code builds the prompt (instructions + chunk text + question)
          ─► LLM TOKENIZER ─► tokens ─► LLM (prefill, then decode token by token) ─► answer text / tool call
          ─► your code validates it, runs tools, cites sources, streams to the UI
```

The LLM **never sees vectors**. Retrieval decides *which text* goes into the prompt; the LLM only ever reads text
as tokens. Each of the five weeks below explains one part of this picture. Phase 1 Modules 4A–4B build it for real,
including the data pipeline that keeps the index correct as documents change.

---

## 2. Do You Need This for the Role? — The Depth Rule

You build the **software around the model**, not the model. So for every topic, ask: **does it change a decision I make
or a bug I debug?** Learn it to that depth and no deeper.

| Topic | Depth | The question it lets you answer at work |
|---|---|---|
| **Statistics** | **Deep — the most important** | "Model B scored 84% vs A's 81% on 100 cases — is that real or noise? How many cases do I need?" |
| **Probability** | Medium | "Why does `temperature=0` still vary? Why does a 10-step agent fail so often? Can I use logprobs as confidence?" |
| **Vectors / linear algebra** | Light — intuition | "Why did retrieval miss this document? Should I normalize embeddings? Cosine or dot product?" |
| **Information theory** | Light | "What do cross-entropy loss and perplexity mean on a model card?" |
| **Calculus** | Gradient intuition only | "What does training actually do to the weights?" — you never compute a gradient by hand at work |
| **Neural networks** | Conceptual + one tiny build | "What is fine-tuning changing? Why does overfitting happen?" |
| **Transformers → LLMs** | Conceptual but solid | "Why do models hallucinate, lose track in long contexts, or follow injected instructions?" |
| **Inference** | Medium | "Why is TTFT slow on a long prompt? Why does prompt caching save money? Self-host or API?" |
| **Fine-tuning (LoRA)** | Do it once (Phase 4) | "Fine-tune, RAG, or better prompting?" — answered from experience |

### Explicitly skip (not needed for this role)
- Proofs, eigen-decomposition by hand, measure-theoretic probability, multivariable calculus exercises.
- Deriving backprop for every layer type, CUDA kernels, distributed training, training foundation models.
- CNNs, RNN/LSTM details, GANs, diffusion math (a one-paragraph understanding is enough — Week 5).

> **Staff reality check:** nobody asks a Staff AI engineer to prove a theorem. They ask you to **defend an eval result,
> a model choice, or a cost estimate** in writing. Phase 0 gives you exactly the background those defences need.

---

## 3. Study Rules

1. **Build it with your own hands.** Every lab is small, around 100–300 lines. Write it yourself. Use AI to explain
   things or review your code, not to write the lab for you.
2. **Python for Phase 0.** Python + NumPy (+ PyTorch in Week 4). This is the language of every tutorial, paper and
   notebook. Phase 0 labs live in `foundations/` as plain Python, outside Bazel. Phase 1 moves to the repo's
   Kotlin control planes, Python model services and React consoles.
3. **Intuition first, formula second.** Watch the visual explanation, then implement it, then read the formula.
4. **One-page "explain it" note per week:** explain the week's ideas to a smart engineer who has never studied ML. If
   you can't write it, re-do the lab.
5. **Timebox.** If a topic goes deeper than the "Depth" column in §2, park it in a `later.md` file and move on.

### Setup (Day 1, ~1 hour)
- Python 3.12+ with `uv` or `venv`; `numpy`, `matplotlib`, `scipy`, `scikit-learn`, `jupyter`, `torch`,
  `sentence-transformers`, `tiktoken`.
- **Ollama** for running small local models (Week 5).
- A free GPU notebook (Google Colab or Kaggle) is enough for anything that needs a GPU. No paid hardware needed.

---

## 4. The 5-Week Plan

### Week 1 — Vectors, Embeddings & Python/NumPy Toolkit

**Learn**
- Vectors as lists of numbers *and* as arrows; length (norm); **dot product** as "how aligned are two arrows".
- **Cosine similarity** = dot product of normalized vectors; why normalized vectors make dot product = cosine.
- Matrices as functions that transform vectors; **matrix multiply and shapes** (`(B, T, D) @ (D, V)`) — reading shapes
  is 80% of reading model code.
- **Embeddings:** a model maps text → a fixed-length vector so that similar meaning ≈ nearby vectors. High-dimensional
  intuition: "nearby" in 768–3072 dimensions; why exact IDs/codes don't embed well (→ hybrid search later).
- **Tokens vs embeddings:** a token is the unit an LLM reads; an embedding is one vector for a whole chunk of text,
  made by a separate embedding model. You store embeddings plus the original text, never tokens (see §1).
- **Exact vs approximate search:** comparing a query with every vector is exact but slow at millions of rows;
  vector indexes (e.g., HNSW) trade a little recall for speed. Phase 1 Module 4B measures that trade-off.
- Dimensionality reduction (PCA) as a way to *look* at embeddings — use it, don't derive it.
- NumPy essentials: arrays, broadcasting, `@`, `argsort`, vectorized ops instead of loops.

**Why it matters later:** RAG retrieval, semantic caching, reranking, dedup, clustering of failure cases.

**Resources:** 3Blue1Brown *Essence of Linear Algebra* (chapters 1–4, 7, 9) · Jay Alammar *The Illustrated Word2vec* ·
NumPy "absolute beginners" guide.

**Lab F1 — Hand-built semantic search**
- Embed ~200 short texts (e.g., CFPB complaint snippets or MTSamples sentences) with `sentence-transformers`.
- Write cosine similarity and top-k search **yourself in NumPy** (no vector DB), then verify against
  `sklearn`'s `cosine_similarity`.
- Plot the embeddings in 2D with PCA and colour them by category; find one query where search fails because it
  depends on an exact code or number.
- *Done when:* your search returns the same top-5 as the library, and your note explains why the failure happened.

---

### Week 2 — Probability, Sampling & How Language Models Generate

**Learn**
- Random variables, distributions (Bernoulli, categorical, Gaussian), expectation, **conditional probability**, Bayes.
- **Chain rule of probability:** `P(w1..wn) = Π P(wi | w1..wi-1)` — this *is* an autoregressive language model.
- **Softmax** turns scores (logits) into a probability distribution; **temperature** divides logits before softmax;
  **top-k / top-p** cut the tail before sampling.
- **Log-probabilities** and why models work in log space; logprobs as a (weak) confidence signal.
- Light information theory: **entropy** (uncertainty), **cross-entropy** (the training loss of every LLM),
  **perplexity** = `exp(cross-entropy)`.
- **Compounding error:** if each step succeeds with probability `p`, `n` independent steps succeed with `p^n`
  (0.95^10 ≈ 0.60). This is the core reason to prefer deterministic workflows over long agent loops.
- Why `temperature=0` is not fully deterministic across API calls (batching, floating point, hardware).

**Why it matters later:** inference parameters, structured outputs, confidence and abstention, agent step budgets.

**Resources:** Seeing Theory (Brown University, interactive) chapters 1–3 · StatQuest videos on probability,
Bayes and entropy · Karpathy *makemore* part 1 (bigram model).

**Lab F2 — Bigram language model and sampler**
- Train a character-level **bigram model** on a small text corpus with plain counts in NumPy.
- Implement sampling with **temperature, top-k and top-p** yourself; generate text at temperature 0.2 / 1.0 / 1.5.
- Compute the model's **cross-entropy and perplexity** on held-out text.
- Simulate a 10-step agent where each step succeeds with p = 0.90/0.95/0.99 and plot end-to-end success.
- *Done when:* you can predict what each sampling knob will do before you run it.

---

### Week 3 — Statistics for Evals (the most important week)

**Learn**
- Mean, variance, standard deviation; percentiles (**p50 / p95 / p99** latency).
- Sampling and the **Central Limit Theorem** — why an eval score on 50 cases is an *estimate*, not the truth.
- **Standard error and 95% confidence intervals** for a pass rate (normal and Wilson intervals); **bootstrap**
  intervals for any metric.
- **Paired comparisons:** when two models run on the *same* cases, compare them case by case (paired bootstrap or
  McNemar's test), not by comparing two averages.
- **Sample size:** how many cases you need to detect a 3-point improvement; why 50 cases is a starting golden set,
  not a final verdict.
- Multiple comparisons: trying 20 prompts and picking the best one overfits your eval set.
- Classification metrics: **precision, recall, F1**, confusion matrix, threshold trade-offs; when a 0% false-negative
  target matters (allergies, fraud).
- **Calibration:** does "high confidence" really mean more often correct?
- **Inter-rater agreement (Cohen's kappa):** validating an LLM-as-a-judge against human labels before trusting it.

**Why it matters later:** the whole of Phase 1 Module 2 (evals), model comparison reports, regression gates in CI,
and every "is this better?" argument at Staff level.

**Resources:** StatQuest (statistics playlist) · Allen Downey *Think Stats* (free) chapters on estimation and
hypothesis testing · Evan Miller (Anthropic), *Adding Error Bars to Evals* (2024) · Hamel Husain's eval posts.

**Lab F3 — Eval statistics toolkit (`evalstats.py`)**
- Input: a CSV of per-case results `(case_id, model, passed, latency_ms, judge_label, human_label)` — simulate it
  first, then reuse it with real results in Phase 1.
- Implement: pass rate with **95% CI** (Wilson + bootstrap), **paired bootstrap** difference between two models,
  **McNemar's test**, p50/p95 latency, precision/recall/F1, and **Cohen's kappa** between judge and human labels.
- Add a `required_sample_size(baseline, min_detectable_lift)` helper.
- *Done when:* given "A = 81%, B = 84% on 100 cases", your tool says whether B is really better, and you can explain
  why in two sentences.

> You will reuse `evalstats.py` directly in Phase 1 Module 2 (`03`) — it becomes part of your CI eval harness.

---

### Week 4 — Neural Networks → Attention → Transformer (build a tiny GPT)

**Learn**
- **Gradient intuition:** a gradient tells each weight which way to move to reduce the loss; the **chain rule** passes
  that signal backward through layers (**backpropagation**). Watch it, don't derive it.
- Training loop: forward pass → loss → backward pass → optimizer step; learning rate, mini-batches, epochs.
- **Overfitting**, train/validation/test splits, data leakage — the same discipline applies to eval sets.
- Neural network = stacked layers of matrix multiplies + non-linearities; an **embedding layer** is a lookup table
  of learned vectors.
- **Attention as a soft lookup:** each token builds a Query, compares it to every token's Key (dot products!),
  softmaxes the scores (probability!) and takes a weighted mix of Values. Week 1 + Week 2 meet here.
- The **Transformer block:** multi-head attention + MLP + residual connections + layer norm; **causal mask** for
  generation; positional information (RoPE); stacking many blocks.
- **Tokenization (BPE):** text → sub-word tokens; why JSON, code and non-Latin scripts (e.g., Indic languages) cost
  more tokens; why models struggle with counting letters.
- **Context window:** attention cost grows with sequence length; why long prompts are slower and costlier and why
  relevant info can get "lost in the middle".

**Why it matters later:** context engineering, token budgets, cost per request, understanding model behaviour.

**Resources:** 3Blue1Brown *Neural Networks* series (incl. the chapters on transformers and attention) · Karpathy
*Neural Networks: Zero to Hero* — *micrograd* (optional), *Let's build GPT*, *Let's build the GPT Tokenizer* ·
Jay Alammar *The Illustrated Transformer* · *Attention Is All You Need* (2017) — read after the build, not before.

**Lab F4 — Tiny GPT from scratch**
- Follow *Let's build GPT* **by typing it yourself** in PyTorch: a character-level GPT on a small corpus (a few MB),
  trained on a free Colab/Kaggle GPU or CPU.
- Plot training vs validation loss and spot overfitting; print an attention-weight heatmap for one sentence.
- Use `tiktoken` to compare token counts of the same sentence in English, JSON, code and a non-Latin language.
- *Done when:* you can draw the transformer block from memory and explain the Q/K/V lookup in your own words.

---

### Week 5 — From Transformer to LLM to GenAI to Agents

**Learn**
- **Pretraining:** next-token prediction on trillions of tokens; scaling laws (more data + params + compute → lower
  loss); in-context learning emerges from scale.
- **Post-training:** supervised fine-tuning on instructions (**SFT**), preference tuning (**RLHF**, **DPO**,
  constitutional/AI feedback), and **reinforcement learning on verifiable tasks** that produces *reasoning models*
  (more "thinking" tokens at inference = test-time compute).
- **Tool calling is learned behaviour:** the model was trained to emit a structured tool-call message; your code
  executes it. This is the bridge from LLM to agent.
- **Why models hallucinate:** they are trained to produce plausible continuations, not to look things up → grounding
  (RAG), citations and abstention are *your* job.
- **Why prompt injection works:** instructions and data share one token stream; the model cannot reliably tell them
  apart → security is enforced in code (Phase 2).
- **Inference mechanics:** **prefill** (process the prompt, sets TTFT) vs **decode** (one token at a time, sets
  tokens/sec); the **KV cache** (why prompt caching saves money and latency); batching; **quantization** (smaller,
  faster, slightly less accurate); **constrained decoding** (masking invalid tokens is how strict JSON output works).
- **Wider GenAI map (one paragraph each):** vision-language models (image → tokens), CLIP-style image/text
  embeddings, diffusion models (images by step-by-step denoising), speech-to-text and text-to-speech. Know what
  each is good for; don't study the math.
- **Choosing a model deliberately:** closed API models vs **open-weight** models you can run yourself; what a
  **model card** tells you (context length, training cut-off, licence, intended use) and why public benchmarks rarely
  predict your task; a provider's **data-retention and region terms** matter as much as its scores in regulated
  domains. Your own eval (Module 2) is the only benchmark that decides.
- **Agent = LLM + loop + tools + memory + stop rules.** Your software owns the loop, the permissions and the stopping.

**Why it matters later:** every Phase 1 module; latency/cost optimisation; explaining model behaviour to stakeholders.

**Resources:** Karpathy *Deep Dive into LLMs like ChatGPT* (2025) and *Intro to Large Language Models* · Chip Huyen
*AI Engineering* (O'Reilly, 2025) chapters 1–2 · Jay Alammar & Maarten Grootendorst *Hands-On Large Language Models* ·
Anthropic *Building Effective Agents*.

**Lab F5 — Local model benchmark + a raw agent loop**
1. Run 2 small open models locally with **Ollama** (or two quantization levels of one model). Measure **TTFT and
   tokens/sec** for a short vs a long prompt; explain the difference with prefill vs decode.
2. Write a **~100-line agent loop in plain Python** (no framework) against a local model or one API: 2 tools
   (`calculator`, `lookup_fact` from a dict), a `max_steps` cap, duplicate-call detection, and a structured final
   answer. Log every step.
3. Run it on 20 tasks and score it with your `evalstats.py`: pass rate with CI, average steps, failures by bucket.
- *Done when:* the loop never hangs, you can show which failures came from the model vs from your tools, and you
  can explain each line of the loop.

> This loop is the hand-off to Phase 1: Module 0 in `03` rebuilds it properly in your primary app's Python model
> service (under Bazel), with retries, timeouts
> and two providers.

---

## 5. Phase 0 Exit Check (before starting Phase 1)

Answer each in 2–4 sentences, without notes. If you can't, revisit the week shown in brackets.

1. Why is cosine similarity used for embeddings, and when does keyword search beat it? *(W1)*
2. What exactly do temperature and top-p change, and why can `temperature=0` still vary? *(W2)*
3. A 6-step workflow has 97% success per step — what is end-to-end success, and what would you change? *(W2)*
4. Model B beats A by 3 points on 100 shared cases — how do you decide if it is real? *(W3)*
5. How do you know your LLM-as-a-judge can be trusted? *(W3)*
6. Explain attention as a lookup, using the words query, key and value. *(W4)*
7. Why does the same text cost more tokens in JSON or in a non-Latin script? *(W4)*
8. What do SFT, RLHF/DPO and RL on verifiable tasks each add to a base model? *(W5)*
9. Why do LLMs hallucinate and fall for prompt injection, and which part of *your* system addresses each? *(W5)*
10. Why is a long prompt slow to first token, and how does prompt caching help? *(W5)*
11. In a RAG system, what is stored in the vector index, what goes into the prompt, and where do tokens appear? *(§1, W1)*

---

## 6. Where Each Topic Goes Deeper Later

You don't finish these topics in Phase 0. Each one comes back, in more depth, when a module needs it:

| Topic | Deeper in | What you add there |
|---|---|---|
| Eval statistics | `03` Module 2, `02` Topic 2 | CIs and paired tests in the CI gate; judge–human agreement; error-bucket analysis |
| Embeddings, data pipelines & retrieval | `03` Modules 4A–4B, `02` Topic 4 | Ingestion pipeline (parse, chunk, embed, re-index), bi-encoder vs cross-encoder rerankers, hybrid BM25 + vector + RRF, retrieval metrics (recall@k, MRR), text-to-SQL |
| Sampling, logprobs, constrained decoding | `03` Module 1, `02` Topic 1 | Structured outputs, per-field confidence, abstention |
| Inference & cost | `03` Module 7, `01` Week 12 | Model routing, prompt caching, latency budgets |
| Compounding error, loops | `03` Module 5, `02` Topic 5 | Workflows vs bounded agents, step caps, circuit breakers |
| Injection & data/instruction mixing | Phase 2 Security Track | CaMeL pattern, argument allowlists, red-team CI |
| Fine-tuning, serving, LLMOps, papers, electives | §7 below | Staff deep-dives |

---

## 7. Phase 4 — Staff Deep-Dives (after the core track, ~1 per month; can overlap Phase 3)

These turn "I read about it" into "I've measured it". That's what you need to make, and defend, platform-level decisions.

### S-D1 — Fine-tune vs RAG vs Prompting (decision lab)
- LoRA fine-tune a small open model (~0.5–3B parameters) on your domain extraction task with Hugging Face `peft` +
  `trl` on a free GPU notebook.
- Compare against few-shot prompting and against RAG on **the same golden set**, using `evalstats.py`: accuracy with
  CIs, latency, cost per 1,000 requests, effort to update.
- *Output:* a 2-page **decision record**: when your team should fine-tune, when to use RAG, when prompting is enough.
- *Read:* LoRA paper (Hu et al., 2021); Hugging Face LLM Course (fine-tuning chapters).

### S-D2 — Self-Hosted Serving & Cost Model
- Serve an open model with **vLLM** (or llama.cpp/Ollama); load-test concurrency; measure throughput, TTFT, p95 latency
  and GPU memory (KV cache) at 1 / 8 / 32 concurrent users.
- Build a spreadsheet cost model: API price per 1M tokens vs GPU-hour cost at your measured throughput.
- *Output:* a **"self-host or API?" RFC** with the break-even point and the operational costs nobody counts (on-call,
  upgrades, evals on every model change).
- *Read:* vLLM / PagedAttention paper (Kwon et al., 2023).

### S-D3 — Paper-Reading Habit
- One paper or technical report per month, plus a one-page summary: *what problem it solves, what changes in my system,
  how I would test it*.
- Start with: *Attention Is All You Need* (2017), InstructGPT (2022), Chinchilla scaling laws (2022), DPO (2023),
  a recent reasoning-model report (e.g., DeepSeek-R1, 2025), and a model card + system card from a frontier lab.

### S-D4 — LLM Platform Operations (LLMOps)
- Put an **LLM gateway** in front of every model call (your own service or an open-source proxy such as LiteLLM):
  one place for keys, routing, fallbacks, rate limits and **per-tenant cost accounting**.
- **Online monitoring:** track quality signals in production (edit distance, acceptance rate, refusal rate, user
  feedback) and input drift (new document types, languages, question topics) next to latency and cost.
- **Model upgrade playbook:** when a provider ships or deprecates a model, re-run the full eval suite, shadow the new
  model, canary it, then switch. Write it down so any team can follow it.
- *Output:* a gateway in your capstone + a **one-page model upgrade runbook**.

### S-D5 — Electives (pick when a real project needs one)
- **Multi-agent systems:** orchestrator + specialist agents, handoffs, and agent-to-agent protocols (e.g., A2A). Know
  when one agent with good tools is simpler and more reliable.
- **Computer-use / browser agents:** agents that operate UIs; sandboxing and approval are mandatory.
- **Voice / realtime agents:** speech-to-text → LLM → text-to-speech, latency budgets under a second, interruptions.
- **GraphRAG / knowledge graphs:** for questions about relationships across many documents (who, linked to what, when).
- **Fine-tuning data pipelines:** collecting, cleaning and versioning training data from production feedback (builds
  on S-D1).

### Optional deeper references (only when a real question needs them)
- *Mathematics for Machine Learning* (Deisenroth, Faisal, Ong — free PDF).
- *Understanding Deep Learning* (Simon Prince — free PDF) or *Dive into Deep Learning* (d2l.ai).
- Sebastian Raschka, *Build a Large Language Model (From Scratch)*.
- Stanford CS224N (NLP) and CS336 (Language Modeling from Scratch) lectures.
