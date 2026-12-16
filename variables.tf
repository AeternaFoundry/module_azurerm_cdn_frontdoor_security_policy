variable "cdn_frontdoor_security_policies" {
  description = <<EOT
Map of cdn_frontdoor_security_policies, attributes below
Required:
    - cdn_frontdoor_profile_id
    - name
    - security_policies (block):
        - firewall (required, block):
            - association (required, block):
                - domain (required, block):
                    - cdn_frontdoor_domain_id (required)
                - patterns_to_match (required)
            - cdn_frontdoor_firewall_policy_id (required)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    cdn_frontdoor_profile_id = string
    name                     = string
    security_policies = object({
      firewall = object({
        association = object({
          domain = list(object({
            cdn_frontdoor_domain_id = string
          }))
          patterns_to_match = list(string)
        })
        cdn_frontdoor_firewall_policy_id = string
      })
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_security_policies : (
        length(v.security_policies.firewall.association.domain) >= 1 && length(v.security_policies.firewall.association.domain) <= 500
      )
    ])
    error_message = "Each domain list must contain between 1 and 500 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_security_policies : (
        can(regex("^(/[^/]+/[^/]+)+$", v.cdn_frontdoor_profile_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_security_policies : (
        can(regex("^(/[^/]+/[^/]+)+$", v.security_policies.firewall.cdn_frontdoor_firewall_policy_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_security_policies : (
        alltrue([for item in v.security_policies.firewall.association.domain : ((can(regex("^(/[^/]+/[^/]+)+$", item.cdn_frontdoor_domain_id))) || (can(regex("^(/[^/]+/[^/]+)+$", item.cdn_frontdoor_domain_id))))])
      )
    ])
    error_message = "any of: must be a valid Azure resource ID; must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.cdn_frontdoor_security_policies : (
        alltrue([for x in v.security_policies.firewall.association.patterns_to_match : contains(["/*"], x)])
      )
    ])
    error_message = "must be one of: \"/*\""
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

