################################################################################
## defaults
################################################################################
variable "app_name" {
  type        = string
  description = "The name of the API Gateway application"
}
variable "environment" {
  description = "Name of the environment resources are deployed to."
  type        = string
}

variable "tags" {
  description = "Map of key + value pairs for assigning to resources"
  type        = map(string)
  default     = {}
}

################################################################################
## defaults
################################################################################

variable "name_override" {
  type        = string
  default     = ""
  description = "Name override for the api gateway"
}

variable "api_version" {
  description = "A version identifier for the API. Must be between 1 and 64 characters in length"
  type        = string
  default     = "v0"
}

variable "description" {
  type        = string
  default     = "ARC API Gateway"
  description = "The description of the API gateway"
}

variable "protocol_type" {
  type        = string
  default     = "HTTP"
  description = "Wether to create REST, HTTP or WEBSOCKET api gateway"
  validation {
    condition     = contains(["REST", "HTTP", "WEBSOCKET"], var.protocol_type)
    error_message = "INVALID VALUE : Valid values for protocol_type are : REST, HTTP, WEBSOCKET"
  }
}

variable "domain_name" {
  type        = string
  description = "The domain name to use for API gateway"
}

variable "default_stage_access_log_destination_arn" {
  type        = string
  default     = null
  description = "Default stage's ARN of the CloudWatch Logs log group to receive access logs. Any trailing :* is trimmed from the ARN."
}

variable "default_stage_access_log_format" {
  type        = string
  default     = null
  description = <<EOT
    Default stage's single line format of the access logs of data, as specified by selected $context variables.
    Eg.
    ```\"$context.identity.sourceIp - - [$context.requestTime] \"$context.httpMethod $context.routeKey $context.protocol\" $context.status $context.responseLength $context.requestId $context.integrationErrorMessage\"```
  EOT
}

variable "create_routes_and_integrations" {
  type        = bool
  default     = false
  description = "Whether to create routes and integrations resources"
}

# Domain

variable "domain_fqdn" {
  type        = string
  default     = "arc.example.com"
  description = "The fqdn for the API domain Rpute53 mapping"
}

variable "domain_zone" {
  type        = string
  default     = null
  description = "The name of the hosted zone for the API domain. Required if create_domain_records is true"
}

variable "create_api_domain" {
  type        = bool
  default     = false
  description = "Wether to create api gateway domain. Disables the default execute-api endpoint."
}

variable "create_domain_records" {
  type        = bool
  default     = false
  description = "Whether to create route 53 records for the domain"
}

variable "enable_route53_healthcheck" {
  type        = bool
  default     = false
  description = "Whether to enable route 53 healthcheck for the dns records"
}

variable "domain_record_types" {
  description = "A list of record types to create for the domain"
  type        = list(string)
  default     = ["A", "AAAA"]
}

variable "extra_dns_records" {
  type = list(object({
    name = string
    type = list(string)
  }))
  description = "Any extra aliased records that need to be created."
  default     = []
}

variable "mutual_tls_authentication" {
  description = "The mutual TLS authentication configuration for the domain name"
  type        = map(string)
  default     = {}
}

variable "create_acm_certificates" {
  type        = bool
  default     = false
  description = "Whether to create ACM Certificates for the domain."
}

variable "domain_name_certificate_arn" {
  type        = string
  description = "The ARN of an AWS-managed certificate that will be used by the endpoint for the domain name."
}


# HTTP / WEBSOCKET API

variable "api_key_selection_expression" {
  type        = string
  default     = "$request.header.x-api-key"
  description = <<EOT
    An API key selection expression. Valid values: $context.authorizer.usageIdentifierKey,
    $request.header.x-api-key. Defaults to $request.header.x-api-key. Applicable for WebSocket APIs.
  EOT
}

variable "integrations" {
  type = map(object({
    # aws_apigatewayv2_stage.route_settings
    data_trace_enabled       = optional(bool, false)
    logging_level            = optional(string, null)
    detailed_metrics_enabled = optional(bool, false)
    throttling_burst_limit   = optional(number, null)
    throttling_rate_limit    = optional(number, null)
    # aws_apigatewayv2_route
    api_key_required                    = optional(bool, false)
    authorization_scopes                = optional(string, null)
    authorization_type                  = optional(string, "NONE")
    authorizer_id                       = optional(string, null)
    model_selection_expression          = optional(string, null)
    operation_name                      = optional(string, null)
    route_response_selection_expression = optional(string, null)
    # aws_apigatewayv2_integration
    integration_type          = optional(string, null)
    integration_subtype       = optional(string, null)
    integration_method        = optional(string, null)
    integration_uri           = optional(string, null)
    connection_type           = optional(string, "INTERNET")
    connection_id             = optional(string, null)
    payload_format_version    = optional(string, null)
    timeout_milliseconds      = optional(number, null)
    passthrough_behaviour     = optional(string, null)
    content_handling_strategy = optional(string, null)
    credentials_arn           = optional(string, null)
    request_parameters        = optional(map(any), null)
    tls_config = optional(list(object({
      server_name_to_verify = optional(string, null)
    })), [])
    response_parameters = optional(list(object({
      status_code = optional(string, null)
      mappings    = optional(map(any), null)
    })), [])
  }))
  default     = {}
  description = <<EOT
    A map of API gateway routes with integrations.
    format:
    {
      "HTTP_METHOD /PATH" = {integration params}
    }
    Refer to the documentation of the following
    terraform resources/recourse feilds for a more
    detailed explaination of each attribute:
    - aws_apigatewayv2_route
    - aws_apigatewayv2_integration
    - aws_apigatewayv2_stage.route_settings
  EOT
}

variable "authorizers" {
  type = map(object({
    authorizer_type                   = string
    identity_sources                  = optional(list(string), null)
    name                              = string
    authorizer_uri                    = optional(string, null)
    authorizer_payload_format_version = optional(string, null)
    authorizer_result_ttl_in_seconds  = optional(number, null)
    authorizer_credentials_arn        = optional(string, null)
    enable_simple_responses           = optional(bool, null)
  }))
  default = {}
}

variable "routes" {
  description = "Map of API gateway routes with integrations. For detials on each attribute, see (this)[https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_route]"
  type = map(object({
    # Route
    authorizer_key             = optional(string)
    api_key_required           = optional(bool)
    authorization_scopes       = optional(list(string), [])
    authorization_type         = optional(string)
    authorizer_id              = optional(string)
    model_selection_expression = optional(string)
    operation_name             = optional(string)
    request_models             = optional(map(string), {})
    request_parameter = optional(object({
      request_parameter_key = optional(string)
      required              = optional(bool, false)
    }), {})
    route_response_selection_expression = optional(string)

    # Route settings
    data_trace_enabled       = optional(bool)
    detailed_metrics_enabled = optional(bool)
    logging_level            = optional(string)
    throttling_burst_limit   = optional(number)
    throttling_rate_limit    = optional(number)

    # Stage - Route response
    route_response = optional(object({
      create                     = optional(bool, false)
      model_selection_expression = optional(string)
      response_models            = optional(map(string))
      route_response_key         = optional(string, "$default")
    }), {})

    # Integration
    integration = object({
      connection_id             = optional(string)
      vpc_link_key              = optional(string)
      connection_type           = optional(string)
      content_handling_strategy = optional(string)
      credentials_arn           = optional(string)
      description               = optional(string)
      method                    = optional(string)
      subtype                   = optional(string)
      type                      = optional(string, "AWS_PROXY")
      uri                       = optional(string)
      passthrough_behavior      = optional(string)
      payload_format_version    = optional(string)
      request_parameters        = optional(map(string), {})
      request_templates         = optional(map(string), {})
      response_parameters = optional(list(object({
        mappings    = map(string)
        status_code = string
      })))
      template_selection_expression = optional(string)
      timeout_milliseconds          = optional(number)
      tls_config = optional(object({
        server_name_to_verify = optional(string)
      }))

      # Integration Response
      response = optional(object({
        content_handling_strategy     = optional(string)
        integration_response_key      = optional(string)
        response_templates            = optional(map(string))
        template_selection_expression = optional(string)
      }), {})
    })
  }))
  default = {}
}

variable "create_stage" {
  description = "Whether to create default stage"
  type        = bool
  default     = true
}

variable "stage_access_log_settings" {
  description = "Settings for logging access in this stage. Use the aws_api_gateway_account resource to configure [permissions for CloudWatch Logging](https://docs.aws.amazon.com/apigateway/latest/developerguide/set-up-logging.html#set-up-access-logging-permissions)"
  type = object({
    create_log_group            = optional(bool, true)
    destination_arn             = optional(string)
    format                      = optional(string)
    log_group_name              = optional(string)
    log_group_retention_in_days = optional(number, 30)
    log_group_kms_key_id        = optional(string)
    log_group_skip_destroy      = optional(bool)
    log_group_class             = optional(string)
    log_group_tags              = optional(map(string), {})
  })
  default = {}
}

variable "stage_client_certificate_id" {
  description = "The identifier of a client certificate for the stage. Use the `aws_api_gateway_client_certificate` resource to configure a client certificate. Supported only for WebSocket APIs"
  type        = string
  default     = null
}

variable "stage_default_route_settings" {
  description = "The default route settings for the stage"
  type = object({
    data_trace_enabled       = optional(bool, true)
    detailed_metrics_enabled = optional(bool, true)
    logging_level            = optional(string)
    throttling_burst_limit   = optional(number, 500)
    throttling_rate_limit    = optional(number, 1000)
  })
  default = {}
}

variable "stage_description" {
  description = "The description for the stage. Must be less than or equal to 1024 characters in length"
  type        = string
  default     = null
}

variable "stage_name" {
  description = "The name of the stage. Must be between 1 and 128 characters in length"
  type        = string
  default     = "$default"
}

variable "stage_variables" {
  description = "A map that defines the stage variables for the stage"
  type        = map(string)
  default     = {}
}

variable "stage_tags" {
  description = "A mapping of tags to assign to the stage resource"
  type        = map(string)
  default     = {}
}

variable "cors_configuration" {
  type = object({
    allow_headers     = optional(list(string), [])
    allow_methods     = optional(list(string), [])
    allow_origins     = optional(list(string), [])
    expose_headers    = optional(list(string), [])
    max_age           = optional(number, null)
    allow_credentials = optional(bool, true)
  })
  default     = null
  description = "The CORS configuration for apigateway. Check (here)[https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-cors.html] for deatils."
}

# TODO: Do we support quick create options?
# variable "credentials_arn" {
#   description = "Part of quick create. Specifies any credentials required for the integration. Applicable for HTTP APIs"
#   type        = string
#   default     = null
# }

variable "api_mapping_key" {
  description = "The [API mapping key](https://docs.aws.amazon.com/apigateway/latest/developerguide/apigateway-websocket-api-mapping-template-reference.html)"
  type        = string
  default     = null
}

variable "disable_execute_api_endpoint" {
  description = "Whether clients can invoke the API by using the default execute-api endpoint. By default, clients can invoke the API with the default `{api_id}.execute-api.{region}.amazonaws.com endpoint`. To require that clients use a custom domain name to invoke the API, disable the default endpoint"
  type        = bool
  default     = null
}

variable "fail_on_warnings" {
  description = "Whether warnings should return an error while API Gateway is creating or updating the resource using an OpenAPI specification. Defaults to `false`. Applicable for HTTP APIs"
  type        = bool
  default     = null
}

variable "route_selection_expression" {
  description = "The route selection expression for the API. Defaults to `$request.method $request.path`"
  type        = string
  default     = null
}

variable "vpc_links" {
  description = "Map of VPC Link definitions to create"
  type = map(object({
    name               = optional(string)
    security_group_ids = optional(list(string))
    subnet_ids         = optional(list(string))
    tags               = optional(map(string), {})
  }))
  default = {}
}

# REST API
