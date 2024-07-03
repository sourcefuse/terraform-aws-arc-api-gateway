locals {
  # common
  api_name = var.name_override == "" ? "${var.app_name}-${var.environment}" : var.name_override
  dns_records = toset(concat([for type in var.domain_record_types : {
    name = var.domain_fqdn
    type = type
  }], var.extra_dns_records))

  # HTTP / WEBSOCKET API
  enable_v2_api = var.protocol_type != "REST" ? 1 : 0
  websocket     = var.protocol_type == "WEBSOCKET"
  http          = var.protocol_type == "HTTP"

  # REST API
  enable_rest_api = var.protocol_type == "REST" ? 1 : 0
}
