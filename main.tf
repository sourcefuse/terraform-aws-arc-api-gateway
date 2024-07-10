################################################################################
## defaults
################################################################################
terraform {
  required_version = "~> 1.5, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

################################################################################
## Cloudwatch Log Groups
################################################################################

resource "aws_cloudwatch_log_group" "this" {
  for_each = { for k, v in { "this" = var.stage_access_log_settings } : k => v if var.create_stage && try(v.create_log_group, true) }

  name              = coalesce(each.value.log_group_name, "/aws/apigateway/${var.app_name}/${replace(var.stage_name, "$", "")}")
  retention_in_days = each.value.log_group_retention_in_days
  kms_key_id        = each.value.log_group_kms_key_id
  skip_destroy      = each.value.log_group_skip_destroy
  log_group_class   = each.value.log_group_class

  tags = merge(var.tags, each.value.log_group_tags)
}

################################################################################
## API Gateway Resources
################################################################################

## HTTP / WEBSOCKET API

### Gateway
resource "aws_apigatewayv2_api" "this" {
  count = local.enable_v2_api ? 1 : 0

  name          = local.api_name
  description   = var.description
  version       = var.api_version
  protocol_type = var.protocol_type
  # credentials_arn              = local.http ? var.credentials_arn : null #TODO: Do we support quick create options?
  disable_execute_api_endpoint = local.http && var.create_api_domain ? true : var.disable_execute_api_endpoint

  api_key_selection_expression = local.websocket ? var.api_key_selection_expression : null
  dynamic "cors_configuration" {
    for_each = local.http && var.cors_configuration != null ? [var.cors_configuration] : []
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

resource "aws_apigatewayv2_domain_name" "this" {
  count = var.create_api_domain && local.enable_v2_api ? 1 : 0

  domain_name = var.domain_name

  domain_name_configuration {
    certificate_arn = var.create_acm_certificates ? aws_acm_certificate.this[local.split_domain_name[0]].arn : var.domain_name_certificate_arn
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }

  dynamic "mutual_tls_authentication" {
    for_each = length(var.mutual_tls_authentication) > 0 ? [var.mutual_tls_authentication] : []

    content {
      truststore_uri     = mutual_tls_authentication.value.truststore_uri
      truststore_version = try(mutual_tls_authentication.value.truststore_version, null)
    }
  }

  tags = var.tags
}

resource "aws_apigatewayv2_api_mapping" "this" {
  count = var.create_api_domain && local.enable_v2_api ? 1 : 0

  api_id          = aws_apigatewayv2_api.this[0].id
  api_mapping_key = var.api_mapping_key
  domain_name     = aws_apigatewayv2_domain_name.this[0].id
  stage           = aws_apigatewayv2_stage.this[0].id
}

# Authorizers

resource "aws_apigatewayv2_authorizer" "this" {
  for_each = local.enable_v2_api ? var.authorizers : {}

  api_id = aws_apigatewayv2_api.this[0].id

  authorizer_credentials_arn        = each.value.authorizer_credentials_arn
  authorizer_payload_format_version = each.value.authorizer_payload_format_version
  authorizer_result_ttl_in_seconds  = each.value.authorizer_result_ttl_in_seconds
  authorizer_type                   = each.value.authorizer_type
  authorizer_uri                    = each.value.authorizer_uri
  enable_simple_responses           = each.value.enable_simple_responses
  identity_sources                  = each.value.identity_sources

  dynamic "jwt_configuration" {
    for_each = each.value.jwt_configuration != null ? [each.value.jwt_configuration] : []

    content {
      audience = jwt_configuration.value.audience
      issuer   = jwt_configuration.value.issuer
    }
  }

  name = coalesce(each.value.name, each.key)
}

# Routes

resource "aws_apigatewayv2_route" "this" {
  for_each = { for k, v in var.routes : k => v if var.create_routes_and_integrations && local.enable_v2_api }

  api_id = aws_apigatewayv2_api.this[0].id

  api_key_required     = local.websocket ? each.value.api_key_required : null
  authorization_scopes = each.value.authorization_scopes
  authorization_type   = each.value.authorization_type
  authorizer_id        = try(aws_apigatewayv2_authorizer.this[each.value.authorizer_key].id, each.value.authorizer_id)

  model_selection_expression = local.websocket ? each.value.model_selection_expression : null
  operation_name             = each.value.operation_name
  request_models             = local.websocket ? each.value.request_models : null

  dynamic "request_parameter" {
    for_each = { for k, v in each.value.request_parameter : k => v if try(v.request_parameter_key, null) != null && local.websocket }

    content {
      request_parameter_key = request_parameter.value.request_parameter_key
      required              = request_parameter.value.required
    }
  }

  route_key                           = each.key
  route_response_selection_expression = local.websocket ? each.value.route_response_selection_expression : null
  target                              = "integrations/${aws_apigatewayv2_integration.this[each.key].id}"
}

resource "aws_apigatewayv2_route_response" "this" {
  for_each = { for k, v in var.routes : k => v if var.create_routes_and_integrations && coalesce(v.route_response.create, false) && local.enable_v2_api }

  api_id                     = aws_apigatewayv2_api.this[0].id
  model_selection_expression = each.value.route_response.model_selection_expression
  response_models            = each.value.route_response.response_models
  route_id                   = aws_apigatewayv2_route.this[each.key].id
  route_response_key         = each.value.route_response.route_response_key
}

# Integrations

resource "aws_apigatewayv2_integration" "this" {
  for_each = { for k, v in var.routes : k => v.integration if var.create_routes_and_integrations && local.enable_v2_api }

  api_id      = aws_apigatewayv2_api.this[0].id
  description = each.value.description

  connection_id   = try(aws_apigatewayv2_vpc_link.this[each.value.vpc_link_key].id, each.value.connection_id)
  connection_type = each.value.connection_type

  content_handling_strategy = each.value.content_handling_strategy
  credentials_arn           = each.value.credentials_arn

  integration_method     = each.value.method
  integration_subtype    = each.value.subtype
  integration_type       = each.value.type
  integration_uri        = each.value.uri
  passthrough_behavior   = each.value.passthrough_behavior
  payload_format_version = each.value.payload_format_version
  request_parameters     = each.value.request_parameters
  request_templates      = each.value.request_templates

  dynamic "response_parameters" {
    for_each = coalesce(each.value.response_parameters, [])

    content {
      mappings    = response_parameters.value.mappings
      status_code = response_parameters.value.status_code
    }
  }

  template_selection_expression = each.value.template_selection_expression
  timeout_milliseconds          = each.value.timeout_milliseconds

  dynamic "tls_config" {
    for_each = each.value.tls_config != null && !local.websocket ? [each.value.tls_config] : []

    content {
      server_name_to_verify = try(tls_config.value.server_name_to_verify, null)
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# stage

resource "aws_apigatewayv2_stage" "this" {
  count = var.create_stage ? 1 : 0

  api_id = aws_apigatewayv2_api.this[0].id

  dynamic "access_log_settings" {
    for_each = var.stage_access_log_settings != {} ? [var.stage_access_log_settings] : []

    content {
      destination_arn = access_log_settings.value.create_log_group ? aws_cloudwatch_log_group.this["this"].arn : access_log_settings.value.destination_arn
      format          = coalesce(access_log_settings.value.format, local.default_log_format)
    }
  }

  auto_deploy           = local.http ? true : null
  client_certificate_id = local.websocket ? var.stage_client_certificate_id : null

  dynamic "default_route_settings" {
    for_each = length(var.stage_default_route_settings) > 0 ? [var.stage_default_route_settings] : []

    content {
      data_trace_enabled       = local.websocket ? default_route_settings.value.data_trace_enabled : null
      detailed_metrics_enabled = default_route_settings.value.detailed_metrics_enabled
      logging_level            = local.websocket ? default_route_settings.value.logging_level : null
      throttling_burst_limit   = default_route_settings.value.throttling_burst_limit
      throttling_rate_limit    = default_route_settings.value.throttling_rate_limit
    }
  }

#  deployment_id = local.http ? null : var.deployment_id # TODO : Support API deployment
  description   = var.stage_description
  name          = var.stage_name

  dynamic "route_settings" {
    for_each = { for k, v in var.routes : k => v if var.create_routes_and_integrations }

    content {
      data_trace_enabled       = local.websocket ? coalesce(route_settings.value.data_trace_enabled, var.stage_default_route_settings.data_trace_enabled) : null
      detailed_metrics_enabled = coalesce(route_settings.value.detailed_metrics_enabled, var.stage_default_route_settings.detailed_metrics_enabled)
      logging_level            = local.websocket ? coalesce(route_settings.value.logging_level, var.stage_default_route_settings.logging_level) : null
      route_key                = route_settings.key
      throttling_burst_limit   = coalesce(route_settings.value.throttling_burst_limit, var.stage_default_route_settings.throttling_burst_limit)
      throttling_rate_limit    = coalesce(route_settings.value.throttling_rate_limit, var.stage_default_route_settings.throttling_rate_limit)
    }
  }

  stage_variables = var.stage_variables

  tags = merge(var.tags, var.stage_tags)

  depends_on = [
    aws_apigatewayv2_route.this
  ]
}

# vpc link

resource "aws_apigatewayv2_vpc_link" "this" {
  for_each = { for k, v in var.vpc_links : k => v if local.enable_v2_api }

  name               = coalesce(each.value.name, each.key)
  security_group_ids = each.value.security_group_ids
  subnet_ids         = each.value.subnet_ids

  tags = var.tags
}

## REST API

resource "aws_api_gateway_rest_api" "this" {
  count = local.enable_rest_api
  name  = local.api_name
}

################################################################################
## Domain Records and Cetificates
################################################################################

## DNS Records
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
    name                   = local.dns_alias_name
    zone_id                = local.dns_alias_zone
    evaluate_target_health = var.enable_route53_healthcheck
  }

}

## ACM Certificates

resource "aws_acm_certificate" "this" {
  for_each = toset([for record in local.dns_records : record.name if var.create_acm_certificates])

  domain_name       = each.value
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = var.tags
}
