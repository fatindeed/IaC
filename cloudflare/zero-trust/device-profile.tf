# locals {
#   # https://raw.githubusercontent.com/gfwlist/gfwlist/master/gfwlist.txt
#   proxy_domains = toset([
#     "google.com",
#     "googleapis.com",
#     "openai.com",
#     "chatgpt.com",
#     # "github.com",
#     # "raw.githubusercontent.com",
#     "x.com",
#     "x.ai",
#     "twimg.com",
#     "grok.com",
#     # "dmm.co.jp",
#   ])
#   proxy_cidrs = toset(flatten([
#     for domain, record in data.dns_a_record_set.proxy_domains : [
#       for ip in record.addrs : "${cidrhost("${ip}/24", 0)}/24"
#     ]
#   ]))
# }

# data "dns_a_record_set" "proxy_domains" {
#   for_each = local.proxy_domains
#   host     = each.value
# }

# resource "cloudflare_zero_trust_tunnel_cloudflared_route" "proxy" {
#   for_each   = local.proxy_cidrs
#   account_id = var.cloudflare_account_id
#   network    = each.value
#   tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.default.id
# }

resource "cloudflare_zero_trust_device_default_profile" "default" {
  account_id      = var.cloudflare_account_id
  tunnel_protocol = "masque"

  service_mode_v2 = {
    mode = "warp"
  }

  include = [
    {
      # https://ipinfo.io/198.19.255.255
      address     = "198.19.255.255/32"
      description = "Placeholder to enable Split Tunnel Include mode"
    }
    # for cidr in local.proxy_cidrs : {
    #   address = cidr
    # }
  ]
}

import {
  to = cloudflare_zero_trust_device_default_profile.default
  id = var.cloudflare_account_id
}
