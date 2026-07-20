# SCOPE.md — terraform-cloudflare-page-rule

## Design intent

Manage a single page rule as a standalone primitive: a URL `target` pattern plus
a fully-typed `actions` object. Page rules apply targeted per-URL behavior
(redirects, cache, SSL, performance); for broad request logic the ruleset engine
is preferred.

## In scope

- `cloudflare_page_rule.this` — one page rule (single keystone).

## Out of scope / consumed by id

- `cloudflare_zone` — created by `terraform-cloudflare-zone`; consumed as `zone_id`.
- `cloudflare_ruleset` — the modern engine for broad request logic (sibling module).

## Consumes

| Input | Type | Source module |
|---|---|---|
| zone_id | string | `terraform-cloudflare-zone` (`id` output) or any zone |
| page_rule | object({ target, priority?, status?, actions }) | caller |

## 🔑 Required Cloudflare API Token Permissions

- Page Rules Read
- Page Rules Write

## Cloudflare Prerequisites

- The zone exists and its `zone_id` is known.
- Page Rule quota available on the zone's plan.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| id | Page rule identifier | audit |
| zone_id | Zone scope (echoed) | composition |
| target | URL match pattern | audit |
| status | active / disabled | posture checks |
| priority | Precedence | ordering |

## Provider gotchas

- `actions` is required; it is a single typed object — set only the fields you need.
- `forwarding_url` (redirect) cannot be combined with most other actions in one rule.
- `disable_security = true` turns off security features for the matched target.
- Page rules are quota-limited per plan and are the older mechanism compared to rulesets.

## Design decisions

- Per this module suite's typing convention, the whole `actions` object is typed (it is a single object, so no collection-unification limit applies), giving parse-time validation on every action name.
- Per this suite's secure-by-default convention, `status` defaults to `active` and `disable_security` is left unset (security stays on) unless a caller deliberately narrows a target and disables it.
- Per this suite's identity convention, the page rule `id` is emitted first, with `zone_id` echoed for composition.
- No universal tail: `cloudflare_page_rule` has neither a `tags` nor a `timeouts` field, and none is added.
