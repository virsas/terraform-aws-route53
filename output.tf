output "zone_id" {
  value       = try(aws_route53_zone.vss[0].zone_id, var.zone_id)
}
output "zone_name" {
  value       = try(aws_route53_zone.vss[0].name, var.zone_name)
}
output "name_servers" {
  value       = try(aws_route53_zone.vss[0].name_servers, [])
}
output "record_fqdn" {
  value       = try(aws_route53_record.vss[0].fqdn, "")
}