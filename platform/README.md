# platform/ — parts shared by more than one app

Empty on purpose. Code arrives here in **Phase 3**, when a second domain app needs something the first app already
built (`docs/learning-track/01_ai_systems_agentic_security_engineer_plan.md` §5b).

## The rule

1. **No speculative sharing.** Until a second app needs it, code stays in the app that wrote it. The first version of
   anything is domain-specific, and that is fine.
2. **Promote, don't copy.** When `apps/insurance` needs what `apps/fintech` built, move it here, give it tests and a
   README (what it is for, how to call it), and switch `apps/fintech` to it in the **same change**. An app never imports
   another app's code.
3. **Keep the trust boundary.** Shared Kotlin parts belong to control planes (deciding, acting). Shared Python parts
   belong to model services (proposing). Nothing here lets a model service touch the database.
4. **Measure the leverage.** Record days per module for domain 2 and 3 against domain 1. That number goes into the
   Platform Design Doc in `writeups/`.

## Expected parts (as they earn their place)

| Folder | Language | Likely parts |
|---|---|---|
| `platform/kotlin/` | Kotlin | tenancy & auth context, audit log, outbox, idempotency keys, policy gateway for tools, MCP server helpers, SSE relay, approval workflow |
| `platform/python/` | Python | LLM client (retries, timeouts, cost logging), `evalstats`, eval harness, parse/chunk/embed pipeline, PII redaction, bounded agent loop |
| `platform/web/` | TypeScript | approval (diff) card, citation popover, streaming hooks, low-confidence field highlighting |
| `proto/lab/platform/` | protobuf | contracts shared by every app (e.g. a common `Embed` or `Redact` RPC) |
