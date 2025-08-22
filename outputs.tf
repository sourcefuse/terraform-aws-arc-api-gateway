output "id" {
  description = "The ID of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.this.id
}

output "arn" {
  description = "The ARN of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.this.arn
}

output "execution_arn" {
  description = "The execution ARN of the API Gateway (useful for Lambda permissions)"
  value       = aws_api_gateway_rest_api.this.execution_arn
}

output "deployment_id" {
  description = "The ID of the current API Gateway deployment"
  value       = aws_api_gateway_deployment.this.id
}

output "stage_name" {
  description = "The name of the API Gateway stage"
  value       = aws_api_gateway_stage.this.stage_name
}

output "invoke_url" {
  description = "Base invoke URL for the API Gateway stage"
  value       = aws_api_gateway_stage.this.invoke_url
}

output "custom_domain" {
  description = "The custom domain name for API Gateway (if created)"
  value       = try(aws_api_gateway_domain_name.custom_domain[0].domain_name, null)
}

output "custom_domain_regional_domain_name" {
  description = "The regional domain name for the custom domain (if created)"
  value       = try(aws_api_gateway_domain_name.custom_domain[0].regional_domain_name, null)
}

output "custom_domain_regional_zone_id" {
  description = "The Route53 hosted zone ID for the custom domain"
  value       = try(aws_api_gateway_domain_name.custom_domain[0].regional_zone_id, null)
}

output "api_keys" {
  description = "Map of API keys created (name => value)"
  value       = { for k, v in aws_api_gateway_api_key.this : k => v.value }
  sensitive   = true
}

output "usage_plans" {
  description = "Map of usage plans created"
  value       = { for k, v in aws_api_gateway_usage_plan.this : k => v.id }
}
