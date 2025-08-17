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

module "api_gateway" {
  source = "../.."

  name              = "myapp"
  stage_name        = "dev"
  endpoint_type     = "REGIONAL"
  open_api_json     = file("${path.module}/openapi.json")

  enable_cloudwatch_logs = true

  # Custom domain (optional)
  api_gateway_domain = {
    create              = true
    domain              = "api.arc-poc.link"
    certificate_arn     = "arn:aws:acm:us-east-1:884360309640:certificate/7e4d8c74-46e7-4d99-a523-6db4336d9a0a"
    route53_root_domain = "arc-poc.link"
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