# locals {
#   lambda_config = {
#     function_name = "${module.common.prefix}-trigger-glue-job"
#     runtime       = "python3.11"
#     handler       = "handler.handler"
#     //environment_variables = map(string)
#   }

#   body = templatefile("${path.module}/open-api-any.json", {
#     vpc_link_id                 = aws_api_gateway_vpc_link.this.id,
#     lambda_arn                  = aws_lambda_function.this.invoke_arn
#     account_id                  = data.aws_caller_identity.current.account_id
#     origin                      = local.domain_map[var.environment]
#     diagnostic_api_endpoint     = "http://${local.private_api_domain}:9000"
#     descriptive_api_endpoint    = "http://${local.private_api_domain}:8000"
#     conversational_api_endpoint = "http://${local.private_api_domain}:7000"
#     predictive_api_endpoint     = "http://${local.private_api_domain}:6000"
#   })

#   private_api_domain = "private-api.${module.common.root_domain}"
#   whitelisted_ips    = ["${data.aws_eip.nat_1.public_ip}/32", "${data.aws_eip.nat_2.public_ip}/32", "69.90.223.54/32", "69.90.223.38/32"]

#   quota_settings = {
#     limit  = 100000
#     period = "MONTH"
#   }

#   throttle_settings = {
#     burst_limit = 10
#     rate_limit  = 50
#   }

#   domain = "people-insight.live"

#   domain_map = {
#     dev  = "yourpeopleinsight.com"
#     qa   = "yourpeopleinsight.com"
#     uat  = "yourpeopleinsight.com"
#     prod = "yourpeopleinsight.com"
#   }

# }