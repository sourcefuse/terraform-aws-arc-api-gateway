variable "environment" {
  type        = string
  default     = "dev"
  description = "ID element. Usually used for region e.g. 'uw2', 'us-west-2', OR role 'prod', 'staging', 'dev', 'UAT'"
}

variable "namespace" {
  type        = string
    default     = "arc"
  description = "Namespace of the project, i.e. arc"
}

variable tags {
  type        = map(string)
  default     = {}
  description = "Tags for the resources"
}

variable open_api_json {
  type        = string
  default     = null
  description = "Open API JSON file"
}

variable name {
  type        = string
  description = "Name of the API Gateway REST endpoint"
}

variable "endpoint_type" {
  description = "Endpoint type for API Gateway (EDGE, REGIONAL, PRIVATE)"
  type        = list(string)
  default     = ["REGIONAL"]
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

variable stage_name {
  type        = string
  description = "API Gateway stage name"
}
