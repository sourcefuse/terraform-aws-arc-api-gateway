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

provider "aws" {
  region = var.region
}

module "api_gateway" {
  source = "../"


  name        = "my-api"
  open_api_json   = file("open-api-any.json")
  endpoint_type   = ["REGIONAL"]
  stage_name      = "dev"
  # root_domain     = "example.com"
  # prefix          = "myapp"
  usage_plan =  var.usage_plan
}
