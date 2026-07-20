output "id" {
  description = "Identifier of the page rule (primary cross-module reference)."
  value       = cloudflare_page_rule.this.id
}

output "zone_id" {
  description = "Zone the page rule belongs to (echoed for composition)."
  value       = cloudflare_page_rule.this.zone_id
}

output "target" {
  description = "The URL match pattern the rule applies to."
  value       = cloudflare_page_rule.this.target
}

output "status" {
  description = "The page rule status (active | disabled)."
  value       = cloudflare_page_rule.this.status
}

output "priority" {
  description = "The rule priority (higher wins when multiple rules match)."
  value       = cloudflare_page_rule.this.priority
}
