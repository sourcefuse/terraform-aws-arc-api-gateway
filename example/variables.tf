################################################################################
## shared
################################################################################
variable "region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region"
}
variable "usage_plan" {
  description = "Configuration for API Gateway usage plan"
  type = object({
    name        = string
    description = string
    quota_settings = object({
      limit  = number
      offset = number
      period = string
    })
    throttle_settings = object({
      burst_limit = number
      rate_limit  = number
    })
  })
}