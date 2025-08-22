data "aws_ssm_parameter" "domain" {
  name            = "/iac/route53/domain"
  with_decryption = true
}

locals {
  domain = data.aws_ssm_parameter.domain.value

  lambdas = {
    basic_lambda = {
      function_name = "basic-lambda-example"
      description   = "Basic Lambda function example"
      runtime       = "python3.11"
      handler       = "lambda_function.lambda_handler"
      memory_size   = 128
      timeout       = 10
      environment_variables = {
        ENVIRONMENT = "arc"
        LOG_LEVEL   = "INFO"
      }
      create_log_group      = true
      log_retention_in_days = 7
      lambda_permissions = {
        api_gateway = {
          action     = "lambda:InvokeFunction"
          principal  = "apigateway.amazonaws.com"
          source_arn = "${module.api_gateway.execution_arn}/*"
        }
      }
    }
    api_lambda = {
      function_name = "api-lambda-example"
      description   = "api Lambda function"
      runtime       = "python3.11"
      handler       = "lambda_function.lambda_handler"
      memory_size   = 256
      timeout       = 15
      environment_variables = {
        ENVIRONMENT = "arc"
        LOG_LEVEL   = "DEBUG"
      }
      create_log_group      = true
      log_retention_in_days = 14
      lambda_permissions = {
        api_gateway = {
          action     = "lambda:InvokeFunction"
          principal  = "apigateway.amazonaws.com"
          source_arn = "${module.api_gateway.execution_arn}/*"
        }
      }
    }
  }
}
