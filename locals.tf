locals {
  # common
  api_name          = var.name_override == "" ? "${var.app_name}-${var.environment}" : var.name_override
  split_domain_name = split(var.domain_name, ".")
  dns_records = toset(concat([for type in var.domain_record_types : {
    name = var.domain_fqdn
    type = type
  }], var.extra_dns_records))
  dns_alias_name = local.enable_v2_api ? aws_apigatewayv2_domain_name.this[0].domain_name_configuration[0].target_domain_name : aws_apigateway_domain_name.this[0].cloudfront_domain_name
  dns_alias_zone = local.enable_v2_api ? aws_apigatewayv2_domain_name.this[0].domain_name_configuration[0].hosted_zone_id : aws_apigateway_domain_name.this[0].cloudfront_zone_id
  # HTTP / WEBSOCKET API
  enable_v2_api = var.protocol_type != "REST" ? false : true
  websocket     = var.protocol_type == "WEBSOCKET"
  http          = var.protocol_type == "HTTP"

  default_log_format = jsonencode({
    context = {
      domainName              = "$context.domainName"
      integrationErrorMessage = "$context.integrationErrorMessage"
      protocol                = "$context.protocol"
      requestId               = "$context.requestId"
      requestTime             = "$context.requestTime"
      responseLength          = "$context.responseLength"
      routeKey                = "$context.routeKey"
      stage                   = "$context.stage"
      status                  = "$context.status"
      error = {
        message      = "$context.error.message"
        responseType = "$context.error.responseType"
      }
      identity = {
        sourceIP = "$context.identity.sourceIp"
      }
      integration = {
        error             = "$context.integration.error"
        integrationStatus = "$context.integration.integrationStatus"
      }
    }
  })

  # REST API
  enable_rest_api = var.protocol_type == "REST" ? 1 : 0
}
