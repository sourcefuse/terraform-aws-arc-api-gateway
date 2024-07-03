################################################################################
## defaults
################################################################################
terraform {
  required_version = "~> 1.3, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}


################################################################################
## API Gateway Resources
################################################################################

## HTTP / WEBSOCKET API

### Gateway
resource "aws_apigatewayv2_api" "this" {
  count = local.enable_v2_api

  name          = local.api_name
  description   = var.description
  version       = var.api_version
  protocol_type = var.protocol_type
  # credentials_arn              = local.http ? var.credentials_arn : null #TODO: Do we support quick create options?
  disable_execute_api_endpoint = local.http && var.create_api_domain ? true : var.disable_execute_api_endpoint

  api_key_selection_expression = local.websocket ? var.api_key_selection_expression : null
  dynamic "cors_configuration" {
    for_each = local.http && length(var.cors_configuration > 0) ? [var.cors_configuration] : []
    content {
      allow_headers     = cors_configuration.value.allow_headers
      allow_methods     = cors_configuration.value.allow_methods
      allow_origins     = cors_configuration.value.allow_origins
      expose_headers    = cors_configuration.value.expose_headers
      max_age           = cors_configuration.value.max_age
      allow_credentials = cors_configuration.value.allow_credentials
    }
  }

  fail_on_warnings           = local.http ? var.fail_on_warnings : null
  route_selection_expression = var.route_selection_expression

  tags = var.tags

}

### Domain




## REST API

resource "aws_api_gateway_rest_api" "this" {
  count = local.enable_rest_api
  name  = local.api_name

}

################################################################################
## Domain Records and Cetificates
################################################################################

data "aws_route53_zone" "this" {
  count = var.create_domain_records ? 1 : 0

  name = var.domain_zone
}

resource "aws_route53_record" "this" {
  for_each = local.dns_records

  zone_id = data.aws_route53_zone.this[0].zone_id
  name    = each.name
  type    = each.type

  alias {
    name                   = aws_apigatewayv2_domain_name.this[0].domain_name_configuration[0].target_domain_name
    zone_id                = aws_apigatewayv2_domain_name.this[0].domain_name_configuration[0].hosted_zone_id
    evaluate_target_health = false
  }
}
