# Insurance — Policy & Claims System

A claims system where intake agents record first notice of loss (FNOL), adjusters assess and settle within their authority, and supervisors approve above it.

> **Status:** build skeleton only. The console shows whether the control plane and model service are up. The system
> of record is the owner's Week 0 work (`docs/learning-track/02_topic_basics_and_domain_projects.md`, Topic 0;
> `03_agentic_ai_curriculum_and_labs.md`, Module 0B).

## The system of record (Week 0, no AI)

| | |
|---|---|
| **Core entities** | `policies`, `coverages`, `claims`, `claim_documents`, `payments` |
| **Roles** | **intake agent** · **adjuster** (payout authority limit) · **supervisor** |
| **Endpoints the agent will call later** | get policy & coverage · create claim (FNOL) · attach document · propose and approve settlement |
| **Seed data** (public / synthetic only) | [Auto Insurance Claims](https://www.kaggle.com/datasets/buntyshah/auto-insurance-claims-data), [Texas DOI specimen policies](https://www.tdi.texas.gov/forms/form10.html) (RAG), [InsuranceQA](https://huggingface.co/datasets/deccan-ai/insuranceQA-v2), [CarDD](https://cardd-ustc.github.io/) damage images |

Thin on purpose: about 5 tables with `tenant_id` on each, about 8 endpoints, 3 roles, 2 tenants, an audit table, and
a list → detail → approve console. Record the **"before AI" baseline** (time per case, fields typed by hand). The
capstone report compares against it.

## The agentic capstone

**Claims triage & settlement copilot:** multimodal FNOL extraction → coverage accuracy & refusal evals → policy & claims MCP tools → policy & endorsement RAG with clause citations → triage + anomaly investigation workflow → adjuster settlement sign-off → split-pane streaming UI → authority-limit gateway, document injection sanitizer, multi-carrier isolation, PII masking, audit trail.

## Layout

| Path | Language | Role |
|---|---|---|
| `control_plane/` | Kotlin | Decides and acts: system of record, auth, tenancy, workflows, approvals, MCP tool servers, retrieval |
| `model_service/` | Python | Proposes only: every model call, structured outputs, the agent loop, parse/chunk/embed |
| `console/` | React + TS | The operator UI |
| `deploy/` | Compose | The app's production images on one machine |
| `smoke/` | Python | Starts the real binaries and checks they talk to each other |
| `../../proto/lab/insurance/` | protobuf | The contract between control plane and model service |

Folders that will be added as the track progresses: `evals/` (golden sets, graders, reports, Module 2), `ingestion/`
(Module 4A), `security/` (red-team suite, Phase 2), `data/` (seed scripts only, never downloaded datasets).

## Run

```bash
bazel test //apps/insurance/...                          # this app's tests
./tools/e2e/run.sh insurance                            # from source, hot reload → http://127.0.0.1:5192
./tools/e2e/kill.sh insurance
bazel run //apps/insurance/deploy:load_images && docker compose -f apps/insurance/deploy/compose.yaml up -d   # → http://localhost:8292
```

Dev ports: console 5192 · control plane 8192 (`/api/v1/system-status`) · model service 50072 (gRPC).
