# Fintech — Payments & Disputes Back Office

A back office where analysts review transactions, open disputes and draft refunds, and managers approve refunds above their limit.

> **Status:** build skeleton only. The console shows whether the control plane and model service are up. The system
> of record is the owner's Week 0 work (`docs/learning-track/02_topic_basics_and_domain_projects.md`, Topic 0;
> `03_agentic_ai_curriculum_and_labs.md`, Module 0B).

## The system of record (Week 0, no AI)

| | |
|---|---|
| **Core entities** | `accounts`, `transactions`, `disputes`, `refunds`, `vendors` |
| **Roles** | **analyst** (read, draft disputes and refunds) · **manager** (approves refunds above the analyst limit) · **admin** |
| **Endpoints the agent will call later** | list/get transactions · open dispute · draft and submit refund (idempotent) · vendor master lookup |
| **Seed data** (public / synthetic only) | [PaySim](https://www.kaggle.com/datasets/ealaxi/paysim1) (transactions), [CFPB complaints](https://www.consumerfinance.gov/data-research/consumer-complaints/), [CORD](https://huggingface.co/datasets/naver-clova-ix/cord-v2) receipts, SEC EDGAR filings and card-network dispute rules (RAG) |

Thin on purpose: about 5 tables with `tenant_id` on each, about 8 endpoints, 3 roles, 2 tenants, an audit table, and
a list → detail → approve console. Record the **"before AI" baseline** (time per case, fields typed by hand). The
capstone report compares against it.

## The agentic capstone

**Dispute & treasury copilot:** invoice/statement extraction → disputes eval suite → banking & dispute MCP tools → rulebook RAG with citations → KYC/dispute workflow with a bounded investigator → manager approval of refunds → streaming UI → RBAC policy gateway, invoice injection defence, PII proxy, red-team tests.

## Layout

| Path | Language | Role |
|---|---|---|
| `control_plane/` | Kotlin | Decides and acts: system of record, auth, tenancy, workflows, approvals, MCP tool servers, retrieval |
| `model_service/` | Python | Proposes only: every model call, structured outputs, the agent loop, parse/chunk/embed |
| `console/` | React + TS | The operator UI |
| `deploy/` | Compose | The app's production images on one machine |
| `smoke/` | Python | Starts the real binaries and checks they talk to each other |
| `../../proto/lab/fintech/` | protobuf | The contract between control plane and model service |

Folders that will be added as the track progresses: `evals/` (golden sets, graders, reports, Module 2), `ingestion/`
(Module 4A), `security/` (red-team suite, Phase 2), `data/` (seed scripts only, never downloaded datasets).

## Run

```bash
bazel test //apps/fintech/...                          # this app's tests
./tools/e2e/run.sh fintech                            # from source, hot reload → http://127.0.0.1:5191
./tools/e2e/kill.sh fintech
bazel run //apps/fintech/deploy:load_images && docker compose -f apps/fintech/deploy/compose.yaml up -d   # → http://localhost:8291
```

Dev ports: console 5191 · control plane 8191 (`/api/v1/system-status`) · model service 50071 (gRPC).
