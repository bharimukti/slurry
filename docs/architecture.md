# Slurry architecture

**Status:** Proposed baseline
**Decision scope:** Initial iOS and Android app, with room for tablet/web surfaces and AI-assisted coffee recipes.

## Recommendation

Build the client in **Flutter (Dart)**, backed by a **TypeScript API and PostgreSQL**. Keep coffee and recipe rules in a testable domain layer, persist active work locally, and call language models only through the backend.

Flutter is the best fit for Slurry's mobile-first, design-led product: one app codebase produces native iOS and Android builds, and its layout system can adapt the Figma's phone, tablet, and desktop surfaces without maintaining separate UI implementations. React Native with Expo is a strong alternative, especially for a JavaScript-first team, but there is no existing codebase or team constraint that outweighs Flutter's consistent custom UI rendering here.

## Design and product scope

The supplied [Slurry Figma file](https://www.figma.com/design/VI8zldubdARw3SIw9Q87zi/Slurry-Design?node-id=0-1&p=f&t=rvefxATqWBqnLGFV-0) includes sign-in and onboarding, coffee-bag scanning and review, a bean inventory and detail, recipe generation and editing, a guided pour-over timer, brew reflection and journal, and settings. It also shows phone, tablet, and desktop layouts. Treat these as product flows and adapt each layout to its platform and screen size; do not force the desktop navigation onto phones.

## System shape

```text
Flutter app (iOS / Android; responsive tablet and web surfaces as needed)
  ├─ feature UI and domain rules
  ├─ local SQLite cache and active brew state
  └─ typed API client
       │ HTTPS / OpenAPI contract
       ▼
TypeScript API
  ├─ authentication and per-user authorization
  ├─ coffee, recipe, and brew services
  ├─ AI recipe-suggestion adapter (server-side credentials)
  └─ PostgreSQL
```

Keep the API and model provider behind interfaces so the mobile app and product domain do not depend on a specific hosting, auth, database, or LLM vendor.

## Technology choices

| Area | Baseline |
|---|---|
| Mobile | Flutter stable / Dart; native iOS and Android release builds |
| UI state | Riverpod; keep state scoped to features and inject repositories |
| Navigation | `go_router`; routes should support deep links where useful |
| Local data | Drift over SQLite for cached data, drafts, and in-progress brews |
| Networking | Dio with a generated, typed client from the API's OpenAPI contract |
| API | TypeScript with Fastify; validate request and response boundaries with schemas |
| Database | PostgreSQL with versioned migrations; use a repository layer in the API |
| Authentication | Hosted OIDC/OAuth identity provider; API verifies tokens and authorizes every user-owned record |
| AI | Server-side model adapter; begin with a small hosted model and a fixed recipe schema |
| Tests | Flutter unit/widget/integration tests; API unit/integration tests against PostgreSQL |

These are defaults, not commitments to a particular vendor. Select hosting, identity provider, and model after deployment, privacy, budget, and account requirements are confirmed.

## License and cost policy

Use software that is free to use commercially under an OSI-approved license, preferring MIT, BSD, Apache-2.0, or PostgreSQL License. The proposed frameworks and libraries are open-source choices; verify the exact license of each selected version and review transitive dependencies before adoption. Do not depend on a package with no license, a non-commercial restriction, or a required paid license without an explicit decision.

“License-free” does not mean “no operating costs.” Hosting, database capacity, model inference, observability, and CI usage may cost money even when the software is open source. Publishing also requires enrollment in the Apple and Google developer programs. Keep those costs visible and choose free tiers only as an initial budget option, not as an architectural guarantee.

For AI, a hosted model is the simplest starting point but may incur per-request charges and has provider/model terms to review. If zero inference fees are a hard requirement, use an appropriately licensed open-weight model locally or self-host it; that trades usage fees for device constraints or infrastructure and operations costs. Confirm the model license permits the intended commercial use before shipping.

## Application structure

Organize the mobile app by product feature, with presentation, domain, and data boundaries inside each feature. Keep the structure lightweight; add use-case classes when a rule or workflow has meaningful behavior rather than wrapping every repository call.

```text
apps/mobile/
  lib/app/                  # app setup, routing, theme, dependency wiring
  lib/core/                 # shared primitives, API, local database
  lib/features/
    auth/
    beans/
    recipes/
    brewing/
    journal/
    settings/
services/api/
  src/modules/              # auth, beans, recipes, brewing, journal
  src/ai/                   # provider adapter, prompt/version, output validation
  migrations/
docs/
```

Keep coffee-domain types and calculations independent of Flutter widgets and vendor SDKs. Define stable units explicitly (for example, grams, millilitres, Celsius, and seconds) and convert only at input/display boundaries. Model a brew as an immutable record of the recipe version and actual parameters used; later recipe edits must not rewrite brew history.

The Figma file is the visual source of truth. Extract colors, typography, spacing, and component variants into Flutter theme tokens before building screens. Use responsive constraints and platform semantics, and verify layouts against the phone, tablet, and desktop references.

## Data and offline behavior

PostgreSQL is the source of truth for signed-in accounts and their beans, recipes, and brew history. Every user-owned row must have an owner identifier, and authorization must be enforced in the API—not only in the client.

Use local SQLite for drafts, cached reads, and active brew sessions so a running timer and an unfinished brew survive app suspension or a temporary network loss. In the first release, require connectivity for account sync and AI suggestions; queue only clearly defined user writes for retry, with idempotency keys. Do not promise full offline synchronization or introduce multi-device conflict resolution until product requirements require it.

Store coffee-label images in object storage only if the product needs image retention; otherwise process scans transiently and retain the extracted, user-confirmed coffee details. Request camera access only for scanning and explain why it is needed.

## AI recipe suggestions

Expose recipe generation through an authenticated API endpoint (for example, `POST /v1/recipe-suggestions`). The mobile app must never contain a model-provider secret or call a provider directly.

1. Send structured inputs: bean and roast details, brew method, equipment, dose or target cup size, and optional user preferences or prior brew feedback.
2. Build the suggestion from trusted coffee data and a versioned recipe template; ask the model to propose or explain adjustments, not invent facts about the bean.
3. Require a versioned structured response (ratio, dose, water, temperature, grind guidance, and ordered steps). Validate ranges and units on the server before returning it.
4. Let the user review and edit suggestions. Save the accepted recipe separately from the generated suggestion and preserve recipe versions in brew history.
5. Apply timeouts, per-user rate limits, usage budgets, and safe logging that excludes unnecessary personal data. Return a clear recoverable error or a baseline recipe if generation is unavailable.

Start with a small, cost-efficient hosted model behind the adapter. Keep prompts, model IDs, and output schemas server-side and versioned. Evaluate suggestions against a curated set of beans and brew methods before changing models or prompts. Consider on-device inference only if offline operation or data locality becomes a firm requirement; it brings model-size, memory, battery, and device-coverage tradeoffs.

## API and security boundaries

- Publish an OpenAPI contract and generate the Flutter client from it; keep API changes backward compatible with released mobile versions.
- Authenticate every private API request and check ownership on every read and write.
- Keep secrets in server-side secret storage. Never ship model keys or privileged database credentials in the app.
- Treat scanned labels and model output as untrusted input. Validate both before persisting or displaying them.
- Minimize retained personal data; make account deletion and export part of the backend design before launch.
- Use TLS, database migrations, automated backups, and structured observability with request IDs. Redact tokens and sensitive user content from logs.

## Delivery and quality gates

- Use GitHub Actions with macOS runners for iOS builds/signing and Android runners for Android builds. Keep signing credentials in protected CI secrets.
- Add formatting, static analysis, and tests to pull requests. Test domain calculations without network access; test API authorization and schema validation at the service boundary.
- Use separate development, staging, and production configuration. Do not put environment-specific endpoints or secrets in source-controlled mobile configuration.
- Start with a modular monolith API and one PostgreSQL database. Split services only when measured scale or independent ownership justifies it.

## Decisions to defer

- Hosting vendor, region, and database provider.
- Identity vendor and exact sign-in methods.
- Model provider, deployed model, and whether a gateway is worthwhile.
- Whether Slurry needs web/desktop production builds, beyond matching responsive design references.
- Full offline sync, multi-device conflict policy, and image retention.

These choices do not block starting the Flutter app, defining the domain model, or implementing the first local brew flow.
