resource "terraform_data" "replacement" {
  input = var.open_api_json
}


resource "aws_api_gateway_rest_api" "this" {
  body = var.open_api_json

  name              = var.name
  put_rest_api_mode = "merge"

  endpoint_configuration {
    types = [var.endpoint_type]
  }

  lifecycle {
    replace_triggered_by = [
      terraform_data.replacement
    ]
  }

  tags = var.tags
}

resource "aws_api_gateway_deployment" "this" {
  rest_api_id = aws_api_gateway_rest_api.this.id

  triggers = {
    redeployment = sha1(jsonencode(aws_api_gateway_rest_api.this.body))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "this" {
  deployment_id        = aws_api_gateway_deployment.this.id
  rest_api_id          = aws_api_gateway_rest_api.this.id
  stage_name           = var.stage_name
  xray_tracing_enabled = var.xray_tracing_enabled

  dynamic "access_log_settings" {
    for_each = var.enable_cloudwatch_logs ? [1] : []
    content {
      destination_arn = "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/aws/apigateway/${var.name}-api-log-group"
      format          = var.access_log_format == null ? local.access_log_format : var.access_log_format
    }
  }

  # The account-level CloudWatch role must exist before a stage can enable access logging.
  depends_on = [aws_api_gateway_account.api_gateway_account]

  lifecycle {
    create_before_destroy = true
  }

  tags = var.tags
}

resource "aws_iam_role" "api_gateway_account_role" {
  count = var.enable_cloudwatch_logs ? 1 : 0
  name  = "${var.name}-api-gw-account-role"
  assume_role_policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "",
        "Effect" : "Allow",
        "Principal" : {
          "Service" : "apigateway.amazonaws.com"
        },
        "Action" : "sts:AssumeRole"
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "api_gateway_cloudwatch_policy" {
  count = var.enable_cloudwatch_logs ? 1 : 0
  name  = "${var.name}-api-gw-cloudwatch-policy"
  role  = aws_iam_role.api_gateway_account_role[0].id
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Action" : [
          "logs:CreateLogGroup",
          "logs:DescribeLogGroups",
          "logs:CreateLogStream",
          "logs:DescribeLogStreams",
          "logs:PutLogEvents",
          "logs:GetLogEvents",
          "logs:FilterLogEvents"
        ],
        "Resource" : "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:*"
      }
    ]
  })
}

resource "aws_api_gateway_account" "api_gateway_account" {
  count               = var.enable_cloudwatch_logs ? 1 : 0
  cloudwatch_role_arn = aws_iam_role.api_gateway_account_role[0].arn
}

resource "aws_api_gateway_domain_name" "custom_domain" {
  count = var.api_gateway_domain.create ? 1 : 0

  domain_name              = var.api_gateway_domain.domain
  regional_certificate_arn = var.api_gateway_domain.certificate_arn

  endpoint_configuration {
    types = [var.endpoint_type]
  }
  security_policy = var.security_policy

  tags = var.tags
}

resource "aws_api_gateway_base_path_mapping" "base_path_mapping" {
  count = var.api_gateway_domain.create ? 1 : 0

  api_id      = aws_api_gateway_rest_api.this.id
  stage_name  = aws_api_gateway_stage.this.stage_name
  domain_name = aws_api_gateway_domain_name.custom_domain[0].domain_name

  depends_on = [aws_api_gateway_stage.this]
}

data "aws_route53_zone" "this" {
  count = var.api_gateway_domain.create ? 1 : 0
  name  = var.api_gateway_domain.route53_root_domain
}

resource "aws_route53_record" "api_gateway_alias" {
  count = var.api_gateway_domain.create ? 1 : 0

  zone_id = data.aws_route53_zone.this[0].zone_id
  name    = var.api_gateway_domain.domain
  type    = "A"

  alias {
    name                   = aws_api_gateway_domain_name.custom_domain[0].regional_domain_name
    zone_id                = aws_api_gateway_domain_name.custom_domain[0].regional_zone_id
    evaluate_target_health = false
  }
}

resource "aws_api_gateway_usage_plan" "this" {
  for_each    = { for plan in var.usage_plan : plan.name => plan }
  name        = "${var.name}-api-key"
  description = each.value.description

  api_stages {
    api_id = aws_api_gateway_rest_api.this.id
    stage  = aws_api_gateway_stage.this.stage_name
  }

  quota_settings {
    limit  = each.value.quota_settings.limit
    offset = each.value.quota_settings.offset
    period = each.value.quota_settings.period
  }

  throttle_settings {
    burst_limit = each.value.throttle_settings.burst_limit
    rate_limit  = each.value.throttle_settings.rate_limit
  }
}

resource "aws_api_gateway_api_key" "this" {
  for_each = var.api_key_map

  name        = each.value.name
  description = each.value.description
  enabled     = true
}

# Associate the API key with the usage plan
resource "aws_api_gateway_usage_plan_key" "this" {
  for_each = var.api_key_map

  key_id        = aws_api_gateway_api_key.this[each.key].id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.this[each.value.usage_plan].id
}

# Lambda permission for each function
resource "aws_lambda_permission" "this" {
  for_each = var.lambda_permissions

  statement_id           = each.value.statement_id != null ? each.value.statement_id : each.key
  action                 = each.value.action
  function_name          = each.value.function_name
  principal              = each.value.principal
  source_arn             = "${aws_api_gateway_rest_api.this.execution_arn}/*/*"
  source_account         = each.value.source_account
  qualifier              = each.value.qualifier
  function_url_auth_type = each.value.function_url_auth_type
  principal_org_id       = each.value.principal_org_id
}
