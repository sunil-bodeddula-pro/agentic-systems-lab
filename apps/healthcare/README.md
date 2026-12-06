# Healthcare — Clinic Scheduling & Prior Authorization

A clinic system where nurses handle intake and scheduling, and physicians approve orders and prior-authorization submissions. **Synthetic data only.**

> **Status:** build skeleton only. The console shows whether the control plane and model service are up. The system
> of record is the owner's Week 0 work (`docs/learning-track/02_topic_basics_and_domain_projects.md`, Topic 0;
> `03_agentic_ai_curriculum_and_labs.md`, Module 0B).

## The system of record (Week 0, no AI)

| | |
|---|---|
| **Core entities** | `patients`, `encounters`, `medications`, `prior_auth_requests`, `appointments` |
| **Roles** | **nurse** (intake, scheduling) · **physician** (orders, approvals) · **admin** |
| **Endpoints the agent will call later** | get patient summary · list labs and medications · create prior-auth request · book appointment (idempotent) |
| **Seed data** (public / synthetic only) | [Synthea](https://github.com/synthetichealth/synthea) FHIR records, [MTSamples](https://www.kaggle.com/datasets/tboyle10/medicaltranscriptions), [OpenFDA](https://open.fda.gov/apis/) (live tools), [PubMedQA](https://huggingface.co/datasets/qiaojin/PubMedQA) and clinical guideline PDFs (RAG) |

Thin on purpose: about 5 tables with `tenant_id` on each, about 8 endpoints, 3 roles, 2 tenants, an audit table, and
a list → detail → approve console. Record the **"before AI" baseline** (time per case, fields typed by hand). The
capstone report compares against it.

## The agentic capstone

**Prior-auth & clinical intake copilot:** referral/lab extraction → zero-omission safety evals → formulary & scheduling MCP tools → clinical guideline RAG with citations → prior-auth packet orchestrator-worker → clinician approval workflow → streaming review UI → role-scoped gateway, external-document isolation, multi-clinic ACLs, de-identification proxy, audit/red-team tests.

> Option for Week 0: run the open-source **HAPI FHIR** server loaded with Synthea data and build a thin service on top of it. It is closer to real EHR integration (FHIR APIs), but slower to set up.

## Layout

| Path | Language | Role |
|---|---|---|
| `control_plane/` | Kotlin | Decides and acts: system of record, auth, tenancy, workflows, approvals, MCP tool servers, retrieval |
| `model_service/` | Python | Proposes only: every model call, structured outputs, the agent loop, parse/chunk/embed |
| `console/` | React + TS | The operator UI |
| `deploy/` | Compose | The app's production images on one machine |
| `smoke/` | Python | Starts the real binaries and checks they talk to each other |
| `../../proto/lab/healthcare/` | protobuf | The contract between control plane and model service |

Folders that will be added as the track progresses: `evals/` (golden sets, graders, reports, Module 2), `ingestion/`
(Module 4A), `security/` (red-team suite, Phase 2), `data/` (seed scripts only, never downloaded datasets).

## Run

```bash
bazel test //apps/healthcare/...                          # this app's tests
./tools/e2e/run.sh healthcare                            # from source, hot reload → http://127.0.0.1:5193
./tools/e2e/kill.sh healthcare
bazel run //apps/healthcare/deploy:load_images && docker compose -f apps/healthcare/deploy/compose.yaml up -d   # → http://localhost:8293
```

Dev ports: console 5193 · control plane 8193 (`/api/v1/system-status`) · model service 50073 (gRPC).
