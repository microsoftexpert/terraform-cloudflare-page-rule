variable "zone_id" {
  type        = string
  description = <<-EOT
    Identifier of the zone this page rule belongs to.

    Per-resource scope anchor (a normal module input), not provider
    configuration — the provider block never carries a zone.
  EOT

  validation {
    condition     = length(var.zone_id) > 0
    error_message = "zone_id must be a non-empty Cloudflare zone identifier."
  }
}

variable "page_rule" {
  description = <<-EOT
    A single page rule: a URL `target` pattern plus the `actions` to apply.

    object({
      target   = string                        # URL match pattern, e.g. "example.com/images/*" (REQUIRED)
      priority = optional(number)               # higher priority wins when multiple rules match
      status   = optional(string, "active")      # "active" | "disabled"
      actions  = object({ ... })                # the actions to apply (all fields optional; set what you need)
    })

    Common `actions` fields (all optional):
      always_use_https (bool), automatic_https_rewrites ("on"/"off"), ssl
      ("off"/"flexible"/"full"/"strict"), security_level, cache_level,
      browser_cache_ttl (number), edge_cache_ttl (number), disable_security (bool),
      disable_performance (bool), disable_apps (bool), forwarding_url
      ({ url, status_code }), host_header_override, cache_ttl_by_status
      (map(string)), cache_key_fields ({...}), and more.

    Security note: `disable_security = true` turns off security features for the
    matched target — set it only with a deliberate, narrow target.
  EOT
  type = object({
    target   = string
    priority = optional(number)
    status   = optional(string, "active")
    actions = object({
      always_use_https            = optional(bool)
      automatic_https_rewrites    = optional(string)
      browser_cache_ttl           = optional(number)
      browser_check               = optional(string)
      bypass_cache_on_cookie      = optional(string)
      cache_by_device_type        = optional(string)
      cache_deception_armor       = optional(string)
      cache_level                 = optional(string)
      cache_on_cookie             = optional(string)
      cache_ttl_by_status         = optional(map(string))
      disable_apps                = optional(bool)
      disable_performance         = optional(bool)
      disable_security            = optional(bool)
      disable_zaraz               = optional(bool)
      edge_cache_ttl              = optional(number)
      email_obfuscation           = optional(string)
      explicit_cache_control      = optional(string)
      host_header_override        = optional(string)
      ip_geolocation              = optional(string)
      mirage                      = optional(string)
      opportunistic_encryption    = optional(string)
      origin_error_page_pass_thru = optional(string)
      polish                      = optional(string)
      resolve_override            = optional(string)
      respect_strong_etag         = optional(string)
      response_buffering          = optional(string)
      rocket_loader               = optional(string)
      security_level              = optional(string)
      sort_query_string_for_cache = optional(string)
      ssl                         = optional(string)
      true_client_ip_header       = optional(string)
      waf                         = optional(string)
      forwarding_url = optional(object({
        url         = string
        status_code = number
      }))
      cache_key_fields = optional(object({
        cookie = optional(object({
          check_presence = optional(list(string))
          include        = optional(list(string))
        }))
        header = optional(object({
          check_presence = optional(list(string))
          exclude        = optional(list(string))
          include        = optional(list(string))
        }))
        host = optional(object({
          resolved = optional(bool)
        }))
        query_string = optional(object({
          exclude = optional(list(string))
          include = optional(list(string))
        }))
        user = optional(object({
          device_type = optional(bool)
          geo         = optional(bool)
          lang        = optional(bool)
        }))
      }))
    })
  })

  validation {
    condition     = length(var.page_rule.target) > 0
    error_message = "page_rule.target must be a non-empty URL match pattern."
  }

  validation {
    condition     = contains(["active", "disabled"], var.page_rule.status)
    error_message = "page_rule.status must be \"active\" or \"disabled\"."
  }
}
