# ── Keystone: a single page rule ───────────────────────────────────────────────
# `actions` is a v5 nested-attribute object assigned directly; unset action
# fields render to null and the provider ignores them.
resource "cloudflare_page_rule" "this" {
  zone_id  = var.zone_id
  target   = var.page_rule.target
  priority = try(var.page_rule.priority, null)
  status   = var.page_rule.status
  actions  = var.page_rule.actions
}
