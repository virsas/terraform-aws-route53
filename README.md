# Terraform AWS Route 53 Module

A Terraform module for managing [Amazon Route 53](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/Welcome.html) DNS. It can create a public hosted zone, a DNS record, or both in a single call, and supports standard records as well as alias records pointing at AWS resources such as load balancers and CloudFront distributions.

## Features

- **Optional Hosted Zone**: Creates a Route 53 hosted zone only when `zone_create` is enabled.
- **Optional Record**: Creates a Route 53 record only when `record_create` is enabled, so the module can manage zones and records independently.
- **Automatic Zone Wiring**: A record created alongside a new zone is attached to it automatically; otherwise the record is placed in the zone given by `zone_id`.
- **Standard Records**: Supports any record type with an explicit value list and TTL.
- **Alias Records**: Switches to an alias record as soon as `alias_target_domain` is set, dropping TTL and record values as required by the Route 53 API.
- **Target Health Evaluation**: Exposes `evaluate_target_health` for alias records.

---

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0, < 7.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.0, < 7.0 |

---

## Usage Examples

> [!NOTE]  
> Both toggles default to `false`, so a module call without `zone_create` or `record_create` creates nothing.

### Basic Example

Create a public hosted zone and read back its delegation name servers:

```hcl
module "route53_zone" {
  source = "git::https://github.com/virsas/terraform-aws-route53.git?ref=v3.0"

  zone_create = true
  zone_name   = "example.com"
}
```

### Standard Record in an Existing Zone

Create an `A` record with two values in a hosted zone that is managed elsewhere:

```hcl
module "route53_record" {
  source = "git::https://github.com/virsas/terraform-aws-route53.git?ref=v3.0"

  record_create = true
  zone_id       = "Z123456789ABCDEF"

  name    = "www.example.com"
  type    = "A"
  ttl     = "300"
  records = ["203.0.113.10", "203.0.113.11"]
}
```

### Advanced Example (Alias Record)

Point an apex record at an Application Load Balancer. Setting `alias_target_domain` switches the record to an alias, so `ttl` and `records` are ignored:

```hcl
module "route53_alias" {
  source = "git::https://github.com/virsas/terraform-aws-route53.git?ref=v3.0"

  record_create = true
  zone_id       = "Z123456789ABCDEF"

  name = "example.com"
  type = "A"

  alias_target_domain  = "vss-prod-alb-1234567890.eu-west-1.elb.amazonaws.com"
  alias_target_zone_id = "Z32O12XQLNTSW2"
  alias_health_check   = true
}
```

### Hosted Zone and Record Together

Create a hosted zone and immediately add a `CNAME` record to it. The record picks up the ID of the newly created zone, so `zone_id` is not needed:

```hcl
module "route53_zone_with_record" {
  source = "git::https://github.com/virsas/terraform-aws-route53.git?ref=v3.0"

  zone_create = true
  zone_name   = "example.com"

  record_create = true
  name          = "docs.example.com"
  type          = "CNAME"
  ttl           = "30"
  records       = ["example.github.io"]
}
```

---

## Resources

| Name | Type |
|------|------|
| [aws_route53_zone.vss](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone) | resource |
| [aws_route53_record.vss](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_zone_create"></a> [zone\_create](#input\_zone\_create) | Whether to create a Route 53 hosted zone. | `bool` | `false` | no |
| <a name="input_record_create"></a> [record\_create](#input\_record\_create) | Whether to create a Route 53 record. | `bool` | `false` | no |
| <a name="input_zone_name"></a> [zone\_name](#input\_zone\_name) | Domain name of the hosted zone to create, for example `example.com`. Required when `zone_create` is `true`. | `string` | `null` | no |
| <a name="input_zone_id"></a> [zone\_id](#input\_zone\_id) | ID of the hosted zone the record belongs to. Required when `record_create` is `true` and `zone_create` is `false`. | `string` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the record, for example `www.example.com`. | `string` | `null` | no |
| <a name="input_type"></a> [type](#input\_type) | Record type. Allowed values are `A`, `AAAA`, `CAA`, `CNAME`, `DS`, `MX`, `NAPTR`, `NS`, `PTR`, `SOA`, `SPF`, `SRV` and `TXT`. | `string` | `"A"` | no |
| <a name="input_ttl"></a> [ttl](#input\_ttl) | TTL of the record in seconds. Ignored for alias records. | `string` | `"30"` | no |
| <a name="input_records"></a> [records](#input\_records) | List of values for a standard record. Ignored for alias records. | `list(string)` | `null` | no |
| <a name="input_alias_target_domain"></a> [alias\_target\_domain](#input\_alias\_target\_domain) | DNS name of the alias target, for example an ELB or CloudFront domain name. Setting this turns the record into an alias record. | `string` | `null` | no |
| <a name="input_alias_target_zone_id"></a> [alias\_target\_zone\_id](#input\_alias\_target\_zone\_id) | Hosted zone ID of the alias target. Required when `alias_target_domain` is set. | `string` | `null` | no |
| <a name="input_alias_health_check"></a> [alias\_health\_check](#input\_alias\_health\_check) | Whether Route 53 evaluates the health of the alias target when answering queries. Must be `false` for CloudFront and S3 website targets. | `bool` | `true` | no |

---

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_zone_id"></a> [zone\_id](#output\_zone\_id) | ID of the hosted zone created by the module, falling back to the `zone_id` input when no zone is created. |
| <a name="output_zone_name"></a> [zone\_name](#output\_zone\_name) | Name of the hosted zone created by the module, falling back to the `zone_name` input when no zone is created. |
| <a name="output_name_servers"></a> [name\_servers](#output\_name\_servers) | Delegation name servers of the created hosted zone, or an empty list when no zone is created. |
| <a name="output_record_fqdn"></a> [record\_fqdn](#output\_record\_fqdn) | Fully qualified domain name of the created record, or an empty string when no record is created. |

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
