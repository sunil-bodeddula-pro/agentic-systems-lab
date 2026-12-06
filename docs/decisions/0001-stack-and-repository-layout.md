# 0001 — Stack and repository layout

- **Status:** Accepted
- **Date:** 2026-12-06

## Context

This repository is a learning track: Phase 0 foundations, then agentic engineering and agent security, across three
domains (fintech, insurance, healthcare). It should look and behave like a production system, because the target
role is about turning LLM prototypes into reliable products. An earlier repository (`dualkey-ai`, a Forward Deployed
Engineering capstone) already had a working multi-language build skeleton. The FDE route was dropped in favour of the
more technical AI Systems / Agentic Application Engineer route, but the skeleton fits this track well.

## Decision

1. **Reuse the dualkey-ai skeleton:** one **Bazel** monorepo (Bzlmod) with Kotlin, Python, TypeScript and protobuf in
   one graph, pinned toolchains and locked dependencies, `rules_oci` images, Docker Compose, and a hot-reload dev stack.
2. **Three separate apps** under `apps/<domain>/`. Each has its own protos (`proto/lab/<domain>/`), Kotlin control
   plane, Python model service, React console, images, Compose stack, smoke test and fixed ports, so each can be
   built, run and demoed alone, and all three can run at once.
3. **The language boundary is the trust boundary.** The Kotlin control plane owns the database and every side effect.
   The Python model service is the only code that calls a model, never touches the database, and returns typed
   proposals over gRPC. The React console talks only to the control plane.
4. **Shared code is earned.** `platform/` stays empty until a second app needs a part (Phase 3). Then it moves there
   with tests, and the first app switches to it in the same change.
5. **Phase 0 stays outside Bazel.** `foundations/` is plain Python with `uv` (NumPy, PyTorch, notebooks), ignored by
   Bazel in `REPO.bazel`, because those labs are about the math, not the build.
6. **No hosted CI.** Everything is verified locally (`bazel test //...`, buildifier, ShellCheck).

## Consequences

- The curriculum's examples move from TypeScript/Node (Zod, Vercel AI SDK) to this stack. Pydantic for structured
  outputs; the official provider SDKs in Python; MCP servers in Kotlin and the MCP client in Python; streaming as
  gRPC → SSE → React. `docs/learning-track/` was updated to match.
- The two-language split costs some speed at the start, but it puts the Security Track's main lesson (models propose,
  code decides) into the architecture from Week 0, and it mirrors how production AI platforms are built.
- Bazel adds learning overhead. That is accepted: it is the same build the owner already uses at work, and the agent
  may handle Bazel plumbing when it is handed over (`AGENTS.md` §1).
- Three skeletons duplicate about 400 lines of plumbing. That is accepted until Phase 3, when promoting shared code
  is itself part of what the track teaches.
