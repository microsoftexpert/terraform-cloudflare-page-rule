# 📄 Cloudflare **Page Rule** Terraform Module

> Manage a single Cloudflare **page rule** — a URL pattern plus the actions to apply — targeting `cloudflare/cloudflare ~> 5.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/cloudflare%2Fcloudflare-~%3E%205.0-F38020?logo=cloudflare&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages one `cloudflare_page_rule`:

- 📄 **Pattern → actions** — match a URL pattern and apply cache, TLS, redirect, and performance actions.
- 🎚️ **Fully-typed actions** — the whole `actions` object is typed, so a misspelled action fails at `plan`.
- 🔢 **Priority-ordered** — control which rule wins when several match.

> 💡 **Why it matters:** page rules remain a simple way to apply per-URL behavior (redirects, cache, SSL). Where you're building new, broad request logic, prefer the ruleset engine (`terraform-cloudflare-ruleset`); page rules stay handy for targeted, per-URL tweaks.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  zone["terraform-cloudflare-zone"]:::sib
  pr["terraform-cloudflare-page-rule (this module)"]:::this
  res["cloudflare_page_rule"]:::keystone
  rs["terraform-cloudflare-ruleset (modern successor)"]:::sib

  zone -->|"zone id"| pr
  pr -->|"manages"| res
  rs -.->|"broader request logic"| pr

  classDef this fill:#F38020,color:#fff,stroke:#F38020;
  classDef keystone fill:#FBAD41,color:#000,stroke:#FBAD41;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
```

## 🧬 What this module builds

```mermaid
graph TD
  zid["zone_id"]:::in
  pr["page_rule = target, priority, status, actions"]:::in
  this["cloudflare_page_rule.this"]:::this
  oid["output: id"]:::out
  ot["output: target"]:::out
  ost["output: status"]:::out

  zid --> this
  pr --> this
  this --> oid
  this --> ot
  this --> ost

  classDef this fill:#F38020,color:#fff,stroke:#F38020;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `cloudflare_page_rule` | `this` | 1 (keystone) | A single URL page rule. |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| Provider | `cloudflare/cloudflare ~> 5.0` |
| Provider block | **None** — the caller configures the provider and supplies `CLOUDFLARE_API_TOKEN` out of band. |
| Scope | `zone_id` (per-resource input, not provider config). |

**Schema notes that bite** (verified against the live provider schema):

- ⚠️ **`actions` is required** and is a single typed object — set only the fields you need; the rest render as unset.
- 🔒 **`disable_security = true`** turns off security features for the matched target — use a narrow, deliberate pattern.
- ℹ️ **Page rules are limited per plan** and are the older mechanism; the ruleset engine covers most modern needs (this module remains useful for targeted per-URL actions).
- ℹ️ **`priority`** decides precedence when multiple rules match; `status` defaults to `active`.
- ℹ️ **`forwarding_url`** (redirect) cannot be combined with most other actions in one rule.

## 🔑 Required Cloudflare API Token Permissions

- `Page Rules` · **Read**
- `Page Rules` · **Write**

## Cloudflare Prerequisites

- The zone exists and its `zone_id` is known.
- Page Rule quota available on the zone's plan.

## 📁 Module Structure

```
terraform-cloudflare-page-rule/
├── providers.tf     # terraform{} + required_providers (cloudflare ~> 5.0); no provider block
├── variables.tf     # zone_id + page_rule{} — target + fully-typed actions
├── main.tf          # cloudflare_page_rule.this
├── outputs.tf       # id first, then zone_id, target, status, priority
├── README.md        # this document
├── SCOPE.md         # cross-module contract
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
provider "cloudflare" {}
# export CLOUDFLARE_API_TOKEN=... (scoped to Page Rules)

module "redirect" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id = var.zone_id
  page_rule = {
    target = "example.com/old/*"
    actions = {
      forwarding_url = { url = "https://example.com/new/$1", status_code = 301 }
    }
  }
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `zone_id` | `string` | `terraform-cloudflare-zone` (`id`) or any zone |
| `page_rule` | `object({...})` | caller |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Page rule identifier | audit |
| `zone_id` | Zone scope (echoed) | composition |
| `target` | URL match pattern | audit |
| `status` | active / disabled | posture checks |
| `priority` | Precedence | ordering |

## 📚 Example Library

<details><summary><strong>1 · Redirect (forwarding_url)</strong></summary>

```hcl
module "pr" {
  source    = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id   = var.zone_id
  page_rule = { target = "example.com/old/*", actions = { forwarding_url = { url = "https://example.com/new/$1", status_code = 301 } } }
}
```

</details>

<details><summary><strong>2 · Cache everything</strong></summary>

```hcl
module "pr" {
  source    = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id   = var.zone_id
  page_rule = { target = "example.com/static/*", actions = { cache_level = "cache_everything", edge_cache_ttl = 86400 } }
}
```

</details>

<details><summary><strong>3 · Always use HTTPS</strong></summary>

```hcl
module "pr" {
  source    = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id   = var.zone_id
  page_rule = { target = "example.com/*", actions = { always_use_https = true } }
}
```

> 🔒 Force HTTPS for a whole path prefix in one rule.
</details>

<details><summary><strong>4 · Strict SSL for a path</strong></summary>

```hcl
module "pr" {
  source    = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id   = var.zone_id
  page_rule = { target = "secure.example.com/*", actions = { ssl = "strict", security_level = "high" } }
}
```

</details>

<details><summary><strong>5 · Disable apps on an API path</strong></summary>

```hcl
module "pr" {
  source    = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id   = var.zone_id
  page_rule = { target = "example.com/api/*", actions = { disable_apps = true, disable_performance = true } }
}
```

</details>

<details><summary><strong>6 · Browser cache TTL</strong></summary>

```hcl
module "pr" {
  source    = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id   = var.zone_id
  page_rule = { target = "example.com/assets/*", actions = { browser_cache_ttl = 31536000 } }
}
```

</details>

<details><summary><strong>7 · Cache TTL by status</strong></summary>

```hcl
module "pr" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id = var.zone_id
  page_rule = {
    target  = "example.com/*"
    actions = { cache_ttl_by_status = { "200-299" = "86400", "404" = "60", "500-599" = "0" } }
  }
}
```

</details>

<details><summary><strong>8 · Host header override</strong></summary>

```hcl
module "pr" {
  source    = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id   = var.zone_id
  page_rule = { target = "example.com/proxy/*", actions = { host_header_override = "backend.internal" } }
}
```

</details>

<details><summary><strong>9 · Explicit priority and disabled status</strong></summary>

```hcl
module "pr" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id = var.zone_id
  page_rule = {
    target   = "example.com/beta/*"
    priority = 5
    status   = "disabled"
    actions  = { cache_level = "bypass" }
  }
}
```

</details>

<details><summary><strong>10 · Cache-key fields</strong></summary>

```hcl
module "pr" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id = var.zone_id
  page_rule = {
    target = "example.com/*"
    actions = {
      cache_level = "cache_everything"
      cache_key_fields = {
        query_string = { include = ["v"] }
        header       = { include = ["Accept"] }
        host         = { resolved = true }
      }
    }
  }
}
```

</details>

<details><summary><strong>11 · Many rules from one definition (for_each)</strong></summary>

```hcl
locals {
  rules = {
    old_docs = { target = "example.com/docs/*", actions = { forwarding_url = { url = "https://docs.example.com/$1", status_code = 301 } } }
    assets   = { target = "example.com/assets/*", actions = { edge_cache_ttl = 86400 } }
  }
}

module "pr" {
  source    = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  for_each  = local.rules
  zone_id   = var.zone_id
  page_rule = each.value
}
```

</details>

<details><summary><strong>12 · 🏗️ End-to-end composition — a zone with a redirect page rule</strong></summary>

```hcl
provider "cloudflare" {}

variable "cloudflare_account_id" { type = string }

module "zone" {
  source     = "git::https://github.com/microsoftexpert/terraform-cloudflare-zone.git?ref=v1.0.0"
  account_id = var.cloudflare_account_id
  zone       = { name = "example.com" }
  settings   = { always_use_https = { value = "on" } }
}

module "www_redirect" {
  source  = "git::https://github.com/microsoftexpert/terraform-cloudflare-page-rule.git?ref=v1.0.0"
  zone_id = module.zone.id
  page_rule = {
    target  = "example.com/*"
    actions = { forwarding_url = { url = "https://www.example.com/$1", status_code = 301 } }
  }
}
```

> 🏗️ The zone forces HTTPS; the page rule funnels apex traffic to `www` with a permanent redirect.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `zone_id` | `string` | ✅ | — | Zone the page rule belongs to. |
| `page_rule` | `object({...})` | ✅ | — | Target, priority, status, and typed actions. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "page_rule" {
  type = object({
    target   = string
    priority = optional(number)
    status   = optional(string, "active") # active | disabled
    actions = object({
      # ~30 optional scalar actions (always_use_https, ssl, cache_level, security_level, ...)
      # plus: forwarding_url = optional(object({ url, status_code })),
      #       cache_ttl_by_status = optional(map(string)),
      #       cache_key_fields = optional(object({ cookie, header, host, query_string, user }))
    })
  })
  # validation: target non-empty; status ∈ {active, disabled}
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | Page rule identifier | Primary reference. |
| `zone_id` | Zone scope (echoed) | For composition. |
| `target` | URL match pattern | — |
| `status` | active / disabled | — |
| `priority` | Precedence | — |

## 🧠 Architecture Notes

- **Fully-typed actions.** Because `actions` is a single object (not a list), it is typed in full without hitting Terraform's collection-unification limit — you get validation on every action name.
- **Precedence.** `priority` orders overlapping rules; the higher priority wins.
- **Legacy but useful.** Page rules predate the ruleset engine. For broad request logic, prefer `terraform-cloudflare-ruleset`; reach for a page rule for a targeted per-URL action.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `page_rule.status` | `active` | Set `disabled` to stage a rule. |
| `disable_security` | Unset (security stays on) | Set `true` with a narrow target. |
| Secrets | None accepted or emitted | n/a. |

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin by immutable tag `?ref=v1.0.0`, never a branch.

## 🧪 Testing

- ✅ `terraform validate` — parses `page_rule`, enforces target presence and the status enum, and type-checks every action field.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ Not offline: page-rule quota and action-combination rules (e.g. forwarding_url exclusivity) are checked at a real `plan`/`apply`.

## 💬 Example Output

```text
$ terraform output
id       = "e8e37f4b1c0c4b1e9a0a1b2c3d4e5f60"
priority = 1
status   = "active"
target   = "example.com/old/*"
zone_id  = "372e67954025e0ba6aaa6d586b9e0b59"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `page_rule.target must be non-empty` | Missing target | Provide a URL match pattern. |
| `page_rule.status must be ...` | Bad status | Use active/disabled. |
| Apply fails: too many page rules | Plan quota exceeded | Consolidate rules or upgrade the plan. |
| forwarding_url combined with other actions | Redirect rules are exclusive | Use forwarding_url alone in the rule. |
| Rule doesn't fire | Lower priority than an overlapping rule | Raise `priority`. |
| Provider auth error | No/insufficient token | Configure the provider with a Page Rules token. |

## 🔗 Related Docs

- Cloudflare provider — [`cloudflare_page_rule`](https://registry.terraform.io/providers/cloudflare/cloudflare/latest/docs/resources/page_rule)
- Sibling modules: `terraform-cloudflare-zone`, `terraform-cloudflare-ruleset`
- This module's `SCOPE.md` — the cross-module contract.

---

> 🧡 *"Infrastructure as Code should be standardized, consistent, and secure."*
