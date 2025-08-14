# resource "terraform_data" "replacement" {
#   input = local.body
# }


resource "aws_api_gateway_rest_api" "this" {
  body = var.open_api_json

  name              = var.name
  put_rest_api_mode = "merge"

  endpoint_configuration {
    types = var.endpoint_type
  }
  # lifecycle {
  #   replace_triggered_by = [
  #     terraform_data.replacement
  #   ]
  # }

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
  deployment_id = aws_api_gateway_deployment.this.id
  rest_api_id   = aws_api_gateway_rest_api.this.id
  stage_name    = var.stage_name

  access_log_settings {
    destination_arn = "arn:aws:logs:${data.aws_region.current.name}::${data.aws_caller_identity.current.account_id}:log-group:/aws/apigateway/${var.name}-api-log-group"
    format          = "{\"requestId\":\"$context.requestId\",\"ip\":\"$context.identity.sourceIp\",\"requestTime\":\"$context.requestTime\",\"httpMethod\":\"$context.httpMethod\",\"resourcePath\":\"$context.resourcePath\",\"status\":\"$context.status\",\"protocol\":\"$context.protocol\",\"responseLength\":\"$context.responseLength\"}"
  }

  //  depends_on = [aws_api_gateway_rest_api_policy.this]

  lifecycle {
    create_before_destroy = true
  }

}
resource "aws_iam_role" "api_gateway_account_role" {
  name = "api-gateway-account-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "apigateway.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "api_gateway_cloudwatch_policy" {
  name = "api-gateway-cloudwatch-policy"
  role = aws_iam_role.api_gateway_account_role.id
  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Effect" : "Allow",
        "Action" : [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams",
          "logs:PutLogEvents",
          "logs:GetLogEvents",
          "logs:FilterLogEvents"
        ],
        "Resource" : "*"
      }
    ]
  })
}

resource "aws_api_gateway_account" "api_gateway_account" {
  cloudwatch_role_arn = aws_iam_role.api_gateway_account_role.arn
}

data "aws_acm_certificate" "this" {
  domain   = "sourcef.us"
  statuses = ["ISSUED"]
}

resource "aws_api_gateway_domain_name" "custom_domain" {
  domain_name              = "api.sourcef.us"
  regional_certificate_arn = data.aws_acm_certificate.this.arn

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_base_path_mapping" "base_path_mapping" {
  api_id      = aws_api_gateway_rest_api.this.id
  stage_name  = aws_api_gateway_stage.this.stage_name
  domain_name = aws_api_gateway_domain_name.custom_domain.domain_name

  depends_on = [aws_api_gateway_stage.this]
}

data "aws_route53_zone" "this" {
  name = "sourcef.us"
}

resource "aws_route53_record" "api_gateway_alias" {
  zone_id = data.aws_route53_zone.this.zone_id
  name    = "api.sourcef.us"
  type    = "A"

  alias {
    name                   = aws_api_gateway_domain_name.custom_domain.regional_domain_name
    zone_id                = aws_api_gateway_domain_name.custom_domain.regional_zone_id
    evaluate_target_health = false
  }
}

resource "aws_api_gateway_api_key" "this" {
  name        = "${var.name}-api-key"
  description = "API key for accessing the APIs"
  enabled     = true
}

# resource "aws_api_gateway_usage_plan" "this" {
#   name        = "${module.common.prefix}-usage-plan"
#   description = "API usage plan"

#   api_stages {
#     api_id = aws_api_gateway_rest_api.this.id
#     stage  = aws_api_gateway_stage.this.stage_name
#   }

#   quota_settings {
#     limit  = local.quota_settings.limit
#     offset = 0
#     period = local.quota_settings.period
#   }

#   throttle_settings {
#     burst_limit = local.throttle_settings.burst_limit
#     rate_limit  = local.throttle_settings.rate_limit
#   }
# }

resource "aws_api_gateway_usage_plan" "this" {
  name        =  "${var.name}-api-key"
  description = var.usage_plan.description

  api_stages {
    api_id = aws_api_gateway_rest_api.this.id
    stage  = aws_api_gateway_stage.this.stage_name
  }

  quota_settings {
    limit  = var.usage_plan.quota_settings.limit
    offset = var.usage_plan.quota_settings.offset
    period = var.usage_plan.quota_settings.period
  }

  throttle_settings {
    burst_limit = var.usage_plan.throttle_settings.burst_limit
    rate_limit  = var.usage_plan.throttle_settings.rate_limit
  }
}

# Associate the API key with the usage plan
resource "aws_api_gateway_usage_plan_key" "this" {
  key_id        = aws_api_gateway_api_key.this.id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.this.id
}

