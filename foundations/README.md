# foundations/ — Phase 0 labs

Five weeks of just-enough math, statistics and model internals, each with one hand-built lab. The plan, the depth
rule (what to learn, what to skip) and the exit check are in
[`docs/learning-track/00_foundations_math_to_llms.md`](../docs/learning-track/00_foundations_math_to_llms.md).

| Week | Lab | Folder |
|---|---|---|
| 1 | Hand-built semantic search | [`f1_semantic_search/`](f1_semantic_search/README.md) |
| 2 | Bigram language model and sampler | [`f2_sampling/`](f2_sampling/README.md) |
| 3 | Eval statistics toolkit (`evalstats.py`) | [`f3_evalstats/`](f3_evalstats/README.md) |
| 4 | Tiny GPT from scratch | [`f4_tiny_gpt/`](f4_tiny_gpt/README.md) |
| 5 | Local model benchmark + raw agent loop | [`f5_agent_loop/`](f5_agent_loop/README.md) |

## Setup

Plain Python with `uv` (pinned by the repository's direnv setup), **outside Bazel** (`REPO.bazel` ignores this
folder): these labs are about the math, not the build. Versions are pinned in `pyproject.toml` and locked in
`uv.lock`. PyTorch is the CPU build; use a free Colab or Kaggle GPU notebook if a lab needs more.

```bash
cd foundations
direnv allow                 # once: this folder's .envrc adds the venv on top of the repository's tools
uv sync                      # once: creates .venv with the locked versions (PyTorch CPU, ~200 MB)
jupyter lab                  # notebooks — direnv has the venv on PATH, no `uv run` or activate needed
python f2_sampling/bigram.py # scripts
```

Week 5 also needs [Ollama](https://ollama.com) for local models.

## Rules

1. **Build it yourself.** Each lab is 100–300 lines. Use AI to explain or review, not to write it.
2. **Intuition, then code, then formula.**
3. **One-page "explain it" note per week** in the lab's `NOTES.md`. If you can't write it, redo the lab.
4. **Timebox.** Anything deeper than the depth rule goes into `later.md`.
5. **Data:** public or synthetic only. Downloaded datasets go in `foundations/data/` (git-ignored), never in commits.
