# --- Hosted Zone ---
resource "aws_route53_zone" "vss" {
  count = var.zone_create ? 1 : 0
  name  = var.zone_name
}

# --- Records (Standard & Alias) ---
resource "aws_route53_record" "vss" {
  count = var.record_create ? 1 : 0

  # Link to the zone created above OR the one passed in via variable
  zone_id = var.zone_create ? aws_route53_zone.vss[0].zone_id : var.zone_id

  name    = var.name
  type    = var.type

  # TTL and Records are only used for non-alias records
  ttl     = var.alias_target_domain == null ? var.ttl : null
  records = var.alias_target_domain == null ? var.records : null

  # Alias block: Only activates if an alias_target_domain is provided
  dynamic "alias" {
    for_each = var.alias_target_domain != null ? [1] : []
    content {
      name                   = var.alias_target_domain
      zone_id                = var.alias_target_zone_id
      evaluate_target_health = var.alias_health_check
    }
  }
}