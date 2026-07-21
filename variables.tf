# --- Toggles ---
variable "zone_create" {
  description = "Whether to create a Route53 Hosted Zone."
  type        = bool
  default     = false
}

variable "record_create" {
  description = "Whether to create a Route53 Record."
  type        = bool
  default     = false
}

# --- Zone Config ---
variable "zone_name" {
  type    = string
  default = null
}

# --- Record Config ---
variable "zone_id" {
  description = "The ID of the Hosted Zone (Required if zone_create is false)."
  type        = string
  default     = null
}

variable "name" {
  description = "The name of the record (e.g., www.example.com)."
  type        = string
  default     = null
}

variable "type" {
  description = "The record type (A, CNAME, TXT, etc.)."
  type        = string
  default     = "A"
}

variable "ttl" {
  description = "The TTL of the record (Ignored for Alias records)."
  type        = string
  default     = "30"
}

variable "records" {
  description = "The string values for standard records."
  type        = list(string)
  default     = null
}

# --- Alias Config ---
variable "alias_target_domain" {
  description = "The DNS name of the target (e.g., ELB/CloudFront DNS)."
  type        = string
  default     = null
}

variable "alias_target_zone_id" {
  description = "The Hosted Zone ID of the target."
  type        = string
  default     = null
}

variable "alias_health_check" {
  type    = bool
  default = true
}