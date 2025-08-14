variable "environment" {
  type        = string
  default     = "dev"
  description = "ID element. Usually used for region e.g. 'uw2', 'us-west-2', OR role 'prod', 'staging', 'dev', 'UAT'"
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

variable endpoint_type {
  type        = string
  default     = "REGIONAL"
  description = "API Gateway endpoint type. Valid values are 'EDGE', 'REGIONAL', or 'PRIVATE'. If not specified, defaults to 'REGIONAL'."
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
