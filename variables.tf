variable "environment" {
  type        = string
  default     = "dev"
  description = "ID element. Usually used for region e.g. 'uw2', 'us-west-2', OR role 'prod', 'staging', 'dev', 'UAT'"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags for the resources"
}

variable "open_api_json" {
  type        = string
  default     = null
  description = "Open API JSON file"
}

variable "name" {
  type        = string
  description = "Name of the API Gateway REST endpoint"
}

variable "endpoint_type" {
  type        = string
  default     = "REGIONAL"
  description = "API Gateway endpoint type. Valid values are 'EDGE', 'REGIONAL', or 'PRIVATE'. If not specified, defaults to 'REGIONAL'."
}

variable "enable_cloudwatch_logs" {
  type        = bool
  default     = true
  description = "Whether to enable CloudWatch logs for API Gateway"
}


variable "usage_plan" {
  description = "Configuration for API Gateway usage plan"
  type = list(object({
    name        = string
    description = optional(string, "API usage plan")
    quota_settings = object({
      limit  = number
      offset = number
      period = string
    })
    throttle_settings = object({
      burst_limit = number
      rate_limit  = number
    })
  }))
}

variable "api_key_map" {
  description = <<EOT
Configuration for API Gateway API keys.  
Each API key entry represents a client or application that requires access 
to the API, and can be associated with one or more usage plans.  

Fields:
- name        : The name of the API key (must be unique).
- description : Optional description of the API key (e.g., which client it belongs to).
- enabled     : Whether the API key is enabled (true/false).
- value       : (Optional) The actual API key value. If not provided, Terraform will auto-generate.
- usage_plan  : List of usage plan names (from var.usage_plan) this key should be associated with. This should match the names defined in var.usage_plan
EOT
  type = map(object({
    name        = string
    description = string
    usage_plan  = string // This should match the names defined in var.usage_plan
  }))
}

variable "stage_name" {
  type        = string
  description = "API Gateway stage name"
}

variable "access_log_format" {
  type        = string
  default     = "{\"requestId\":\"$context.requestId\",\"ip\":\"$context.identity.sourceIp\",\"requestTime\":\"$context.requestTime\",\"httpMethod\":\"$context.httpMethod\",\"resourcePath\":\"$context.resourcePath\",\"status\":\"$context.status\",\"protocol\":\"$context.protocol\",\"responseLength\":\"$context.responseLength\"}"
  description = "Acess log format for API Gateway"
}

variable "api_gateway_domain" {
  description = "Configuration for API Gateway custom domain and Route53 record"
  type = object({
    create              = optional(bool, false)
    domain              = string # eg. "api.example.com"
    route53_root_domain = string # e.g., "example.com"
    certificate_arn     = string # ACM cert ARN
  })
}
