################################################################################
## defaults
################################################################################
terraform {
  required_version = "~> 1.3, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}

provider "aws" {
  region = var.region
}

module "tags" {
  source  = "sourcefuse/arc-tags/aws"
  version = "1.2.6"

  environment = terraform.workspace
  project     = "terraform-aws-arc-api-gateway"

  extra_tags = {
    Example = "True"
  }
}
# Create a simple Python Lambda function
data "archive_file" "lambda_zip" {
  for_each = local.lambdas

  type        = "zip"
  source_file = "${path.module}/functions/${each.key}.py"
  output_path = "${path.module}/build/${each.key}.zip"
}

data "aws_acm_certificate" "this" {
  domain      = "*.${local.domain}"
  types       = ["AMAZON_ISSUED"]
  most_recent = true
}

data "aws_caller_identity" "current" {}

module "api_gateway" {
  source = "../.."

  name          = "arc-api"
  stage_name    = "dev"
  endpoint_type = "REGIONAL"
  open_api_json = templatefile("${path.module}/openapi.json", {
    basic_lambda_invoke_arn = module.lambda["basic_lambda"].invoke_arn
    api_lambda_invoke_arn   = module.lambda["api_lambda"].invoke_arn
    account_id              = data.aws_caller_identity.current.account_id
  })

  lambda_permissions = {
    basic = {
      function_name = "basic-lambda-example"
      action        = "lambda:InvokeFunction"
      principal     = "apigateway.amazonaws.com"
      source_arn    = "${module.api_gateway.execution_arn}/*"
    },
    api-key = {
      function_name = "api-lambda-example"
      action        = "lambda:InvokeFunction"
      principal     = "apigateway.amazonaws.com"
      source_arn    = "${module.api_gateway.execution_arn}/*"
    }
  }


  enable_cloudwatch_logs = true

  # Custom domain (optional)
  api_gateway_domain = {
    create              = true
    domain              = "arc-api.${local.domain}"
    certificate_arn     = data.aws_acm_certificate.this.arn
    route53_root_domain = local.domain
  }

  # Usage plan(s)
  usage_plan = [
    {
      name        = "basic-plan"
      description = "Basic usage plan"
      quota_settings = {
        limit  = 1000
        offset = 0
        period = "DAY"
      }
      throttle_settings = {
        burst_limit = 10
        rate_limit  = 5
      }
    },
    {
      name        = "premium-plan"
      description = "Premium usage plan with higher limits"
      quota_settings = {
        limit  = 10000
        offset = 0
        period = "MONTH"
      }
      throttle_settings = {
        burst_limit = 50
        rate_limit  = 25
      }
    }
  ]

  # API Keys mapped to usage plans
  api_key_map = {
    client_a = {
      name        = "client-a-key"
      description = "API key for Client A"
      usage_plan  = "basic-plan"
    }
    client_b = {
      name        = "client-b-key"
      description = "API key for Client B"
      usage_plan  = "premium-plan"
    }
  }
  tags = module.tags.tags

  depends_on = [module.lambda]
}

module "lambda" {
  for_each = local.lambdas

  source  = "sourcefuse/arc-lambda-function/aws"
  version = "0.0.1"


  # Basic configuration
  function_name = each.value.function_name
  description   = each.value.description
  runtime       = each.value.runtime
  handler       = each.value.handler
  memory_size   = each.value.memory_size
  timeout       = each.value.timeout

  # Deployment package
  filename         = data.archive_file.lambda_zip[each.key].output_path
  source_code_hash = data.archive_file.lambda_zip[each.key].output_base64sha256

  # Environment variables
  environment_variables = each.value.environment_variables

  # CloudWatch Logs
  create_log_group      = each.value.create_log_group
  log_retention_in_days = each.value.log_retention_in_days

  tags = module.tags.tags
}
