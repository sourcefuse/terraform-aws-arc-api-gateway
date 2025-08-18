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
  }
}

provider "aws" {
  region = var.region
}


data "aws_acm_certificate" "this" {
  domain      = "*.${local.domain}"
  types       = ["AMAZON_ISSUED"]
  most_recent = true
}

module "api_gateway" {
  source = "../.."

  name          = "my-api"
  stage_name    = "dev"
  endpoint_type = "REGIONAL"
  open_api_json = file("${path.module}/openapi.json")

  enable_cloudwatch_logs = true

  # Custom domain (optional)
  api_gateway_domain = {
    create              = true
    domain              = "api.${local.domain}"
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
}