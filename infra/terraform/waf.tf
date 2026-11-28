# Free-plan edge security for ridgetocoast.com:
#   1. Pin Bot Fight Mode OFF (cannot be skipped per-host on Free; breaks fetch()/API).
#   2. 1 Free-plan Rate Limiting Rule protecting the Workers API daily quota.
#   3. 2 of 5 Free-plan Custom WAF Rules blocking scanner probes & bad HTTP methods.
#
# Cloudflare's Free CVE Managed Ruleset and always-on DDoS stay untouched and active.

resource "cloudflare_bot_management" "ridgetocoast" {
  zone_id    = var.cloudflare_zone_id
  fight_mode = false
}

resource "cloudflare_ruleset" "api_rate_limit" {
  zone_id     = var.cloudflare_zone_id
  name        = "API rate limit (Free plan)"
  description = "Protect Workers 100k/day free quota from IP bursts without challenging fetch() or crawlers."
  kind        = "zone"
  phase       = "http_ratelimit"

  rules = [
    {
      ref         = "rate_limit_api_hosts"
      description = "Block abusive IP bursts against Workers API hostnames (>30 req / 10s)"
      expression  = "(http.host in {\"api.ridgetocoast.com\" \"preprod.ridgetocoast.com\" \"alpha.ridgetocoast.com\"})"
      action      = "block"
      enabled     = true

      ratelimit = {
        characteristics     = ["cf.colo.id", "ip.src"]
        period              = 10
        requests_per_period = 30
        mitigation_timeout  = 10
      }
    },
  ]
}

resource "cloudflare_ruleset" "edge_method_and_scanner_guard" {
  zone_id     = var.cloudflare_zone_id
  name        = "Edge method and scanner guard (Free plan)"
  description = "Block obvious scanner probes and disallowed HTTP methods while preserving CVE managed rules, Googlebot, and API fetch()."
  kind        = "zone"
  phase       = "http_request_firewall_custom"

  rules = [
    {
      ref         = "block_site_bad_methods_and_probes"
      description = "Block non-GET/HEAD requests and PHP/WordPress/.env probes on static frontend"
      expression  = "(http.host in {\"ridgetocoast.com\" \"www.ridgetocoast.com\"} and (not http.request.method in {\"GET\" \"HEAD\"} or http.request.uri.path contains \".php\" or http.request.uri.path contains \"/.env\" or http.request.uri.path contains \"wp-admin\" or http.request.uri.path contains \"wp-login\"))"
      action      = "block"
      enabled     = true
    },
    {
      ref         = "block_api_invalid_methods"
      description = "Allow only GET/OPTIONS/HEAD on Workers API, plus POST on /v1/subscribe"
      expression  = "(http.host in {\"api.ridgetocoast.com\" \"preprod.ridgetocoast.com\" \"alpha.ridgetocoast.com\"} and not http.request.method in {\"GET\" \"OPTIONS\" \"HEAD\"} and not (http.request.method eq \"POST\" and starts_with(http.request.uri.path, \"/v1/subscribe\")))"
      action      = "block"
      enabled     = true
    },
  ]
}
