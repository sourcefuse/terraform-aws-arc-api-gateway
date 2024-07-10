# terraform-aws-module-template

## Overview

SourceFuse AWS Reference Architecture (ARC) Terraform module for managing _________.

## Usage

To see a full example, check out the [main.tf](./example/main.tf) file in the example folder.  

```hcl
module "this" {
  source = "git::https://github.com/sourcefuse/terraform-aws-refarch-<module_name>"
}
```

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.5, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.57.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [aws_acm_certificate.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_api_gateway_rest_api.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/api_gateway_rest_api) | resource |
| [aws_apigatewayv2_api.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_api) | resource |
| [aws_apigatewayv2_api_mapping.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_api_mapping) | resource |
| [aws_apigatewayv2_authorizer.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_authorizer) | resource |
| [aws_apigatewayv2_domain_name.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_domain_name) | resource |
| [aws_apigatewayv2_integration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_integration) | resource |
| [aws_apigatewayv2_route.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_route) | resource |
| [aws_apigatewayv2_route_response.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_route_response) | resource |
| [aws_apigatewayv2_stage.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_stage) | resource |
| [aws_apigatewayv2_vpc_link.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_vpc_link) | resource |
| [aws_cloudwatch_log_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_route53_record.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_zone.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_api_key_selection_expression"></a> [api\_key\_selection\_expression](#input\_api\_key\_selection\_expression) | An API key selection expression. Valid values: $context.authorizer.usageIdentifierKey,<br>    $request.header.x-api-key. Defaults to $request.header.x-api-key. Applicable for WebSocket APIs. | `string` | `"$request.header.x-api-key"` | no |
| <a name="input_api_mapping_key"></a> [api\_mapping\_key](#input\_api\_mapping\_key) | The [API mapping key](https://docs.aws.amazon.com/apigateway/latest/developerguide/apigateway-websocket-api-mapping-template-reference.html) | `string` | `null` | no |
| <a name="input_api_version"></a> [api\_version](#input\_api\_version) | A version identifier for the API. Must be between 1 and 64 characters in length | `string` | `"v0"` | no |
| <a name="input_app_name"></a> [app\_name](#input\_app\_name) | The name of the API Gateway application | `string` | n/a | yes |
| <a name="input_authorizers"></a> [authorizers](#input\_authorizers) | n/a | <pre>map(object({<br>    authorizer_type                   = string<br>    identity_sources                  = optional(list(string), null)<br>    name                              = string<br>    authorizer_uri                    = optional(string, null)<br>    authorizer_payload_format_version = optional(string, null)<br>    authorizer_result_ttl_in_seconds  = optional(number, null)<br>    authorizer_credentials_arn        = optional(string, null)<br>    enable_simple_responses           = optional(bool, null)<br>  }))</pre> | `{}` | no |
| <a name="input_cors_configuration"></a> [cors\_configuration](#input\_cors\_configuration) | The CORS configuration for apigateway. Check (here)[https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-cors.html] for deatils. | <pre>object({<br>    allow_headers     = optional(list(string), [])<br>    allow_methods     = optional(list(string), [])<br>    allow_origins     = optional(list(string), [])<br>    expose_headers    = optional(list(string), [])<br>    max_age           = optional(number, null)<br>    allow_credentials = optional(bool, true)<br>  })</pre> | `null` | no |
| <a name="input_create_acm_certificates"></a> [create\_acm\_certificates](#input\_create\_acm\_certificates) | Whether to create ACM Certificates for the domain. | `bool` | `false` | no |
| <a name="input_create_api_domain"></a> [create\_api\_domain](#input\_create\_api\_domain) | Wether to create api gateway domain. Disables the default execute-api endpoint. | `bool` | `false` | no |
| <a name="input_create_domain_records"></a> [create\_domain\_records](#input\_create\_domain\_records) | Whether to create route 53 records for the domain | `bool` | `false` | no |
| <a name="input_create_routes_and_integrations"></a> [create\_routes\_and\_integrations](#input\_create\_routes\_and\_integrations) | Whether to create routes and integrations resources | `bool` | `false` | no |
| <a name="input_create_stage"></a> [create\_stage](#input\_create\_stage) | Whether to create default stage | `bool` | `true` | no |
| <a name="input_default_stage_access_log_destination_arn"></a> [default\_stage\_access\_log\_destination\_arn](#input\_default\_stage\_access\_log\_destination\_arn) | Default stage's ARN of the CloudWatch Logs log group to receive access logs. Any trailing :* is trimmed from the ARN. | `string` | `null` | no |
| <a name="input_default_stage_access_log_format"></a> [default\_stage\_access\_log\_format](#input\_default\_stage\_access\_log\_format) | Default stage's single line format of the access logs of data, as specified by selected $context variables.<br>    Eg.<pre>\"$context.identity.sourceIp - - [$context.requestTime] \"$context.httpMethod $context.routeKey $context.protocol\" $context.status $context.responseLength $context.requestId $context.integrationErrorMessage\"</pre> | `string` | `null` | no |
| <a name="input_description"></a> [description](#input\_description) | The description of the API gateway | `string` | `"ARC API Gateway"` | no |
| <a name="input_disable_execute_api_endpoint"></a> [disable\_execute\_api\_endpoint](#input\_disable\_execute\_api\_endpoint) | Whether clients can invoke the API by using the default execute-api endpoint. By default, clients can invoke the API with the default `{api_id}.execute-api.{region}.amazonaws.com endpoint`. To require that clients use a custom domain name to invoke the API, disable the default endpoint | `bool` | `null` | no |
| <a name="input_domain_fqdn"></a> [domain\_fqdn](#input\_domain\_fqdn) | The fqdn for the API domain Rpute53 mapping | `string` | `"arc.example.com"` | no |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | The domain name to use for API gateway | `string` | n/a | yes |
| <a name="input_domain_name_certificate_arn"></a> [domain\_name\_certificate\_arn](#input\_domain\_name\_certificate\_arn) | The ARN of an AWS-managed certificate that will be used by the endpoint for the domain name. | `string` | n/a | yes |
| <a name="input_domain_record_types"></a> [domain\_record\_types](#input\_domain\_record\_types) | A list of record types to create for the domain | `list(string)` | <pre>[<br>  "A",<br>  "AAAA"<br>]</pre> | no |
| <a name="input_domain_zone"></a> [domain\_zone](#input\_domain\_zone) | The name of the hosted zone for the API domain. Required if create\_domain\_records is true | `string` | `null` | no |
| <a name="input_enable_route53_healthcheck"></a> [enable\_route53\_healthcheck](#input\_enable\_route53\_healthcheck) | Whether to enable route 53 healthcheck for the dns records | `bool` | `false` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Name of the environment resources are deployed to. | `string` | n/a | yes |
| <a name="input_extra_dns_records"></a> [extra\_dns\_records](#input\_extra\_dns\_records) | Any extra aliased records that need to be created. | <pre>list(object({<br>    name = string<br>    type = list(string)<br>  }))</pre> | `[]` | no |
| <a name="input_fail_on_warnings"></a> [fail\_on\_warnings](#input\_fail\_on\_warnings) | Whether warnings should return an error while API Gateway is creating or updating the resource using an OpenAPI specification. Defaults to `false`. Applicable for HTTP APIs | `bool` | `null` | no |
| <a name="input_integrations"></a> [integrations](#input\_integrations) | A map of API gateway routes with integrations.<br>    format:<br>    {<br>      "HTTP\_METHOD /PATH" = {integration params}<br>    }<br>    Refer to the documentation of the following<br>    terraform resources/recourse feilds for a more<br>    detailed explaination of each attribute:<br>    - aws\_apigatewayv2\_route<br>    - aws\_apigatewayv2\_integration<br>    - aws\_apigatewayv2\_stage.route\_settings | <pre>map(object({<br>    # aws_apigatewayv2_stage.route_settings<br>    data_trace_enabled       = optional(bool, false)<br>    logging_level            = optional(string, null)<br>    detailed_metrics_enabled = optional(bool, false)<br>    throttling_burst_limit   = optional(number, null)<br>    throttling_rate_limit    = optional(number, null)<br>    # aws_apigatewayv2_route<br>    api_key_required                    = optional(bool, false)<br>    authorization_scopes                = optional(string, null)<br>    authorization_type                  = optional(string, "NONE")<br>    authorizer_id                       = optional(string, null)<br>    model_selection_expression          = optional(string, null)<br>    operation_name                      = optional(string, null)<br>    route_response_selection_expression = optional(string, null)<br>    # aws_apigatewayv2_integration<br>    integration_type          = optional(string, null)<br>    integration_subtype       = optional(string, null)<br>    integration_method        = optional(string, null)<br>    integration_uri           = optional(string, null)<br>    connection_type           = optional(string, "INTERNET")<br>    connection_id             = optional(string, null)<br>    payload_format_version    = optional(string, null)<br>    timeout_milliseconds      = optional(number, null)<br>    passthrough_behaviour     = optional(string, null)<br>    content_handling_strategy = optional(string, null)<br>    credentials_arn           = optional(string, null)<br>    request_parameters        = optional(map(any), null)<br>    tls_config = optional(list(object({<br>      server_name_to_verify = optional(string, null)<br>    })), [])<br>    response_parameters = optional(list(object({<br>      status_code = optional(string, null)<br>      mappings    = optional(map(any), null)<br>    })), [])<br>  }))</pre> | `{}` | no |
| <a name="input_mutual_tls_authentication"></a> [mutual\_tls\_authentication](#input\_mutual\_tls\_authentication) | The mutual TLS authentication configuration for the domain name | `map(string)` | `{}` | no |
| <a name="input_name_override"></a> [name\_override](#input\_name\_override) | Name override for the api gateway | `string` | `""` | no |
| <a name="input_protocol_type"></a> [protocol\_type](#input\_protocol\_type) | Wether to create REST, HTTP or WEBSOCKET api gateway | `string` | `"HTTP"` | no |
| <a name="input_route_selection_expression"></a> [route\_selection\_expression](#input\_route\_selection\_expression) | The route selection expression for the API. Defaults to `$request.method $request.path` | `string` | `null` | no |
| <a name="input_routes"></a> [routes](#input\_routes) | Map of API gateway routes with integrations. For detials on each attribute, see (this)[https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_route] | <pre>map(object({<br>    # Route<br>    authorizer_key             = optional(string)<br>    api_key_required           = optional(bool)<br>    authorization_scopes       = optional(list(string), [])<br>    authorization_type         = optional(string)<br>    authorizer_id              = optional(string)<br>    model_selection_expression = optional(string)<br>    operation_name             = optional(string)<br>    request_models             = optional(map(string), {})<br>    request_parameter = optional(object({<br>      request_parameter_key = optional(string)<br>      required              = optional(bool, false)<br>    }), {})<br>    route_response_selection_expression = optional(string)<br><br>    # Route settings<br>    data_trace_enabled       = optional(bool)<br>    detailed_metrics_enabled = optional(bool)<br>    logging_level            = optional(string)<br>    throttling_burst_limit   = optional(number)<br>    throttling_rate_limit    = optional(number)<br><br>    # Stage - Route response<br>    route_response = optional(object({<br>      create                     = optional(bool, false)<br>      model_selection_expression = optional(string)<br>      response_models            = optional(map(string))<br>      route_response_key         = optional(string, "$default")<br>    }), {})<br><br>    # Integration<br>    integration = object({<br>      connection_id             = optional(string)<br>      vpc_link_key              = optional(string)<br>      connection_type           = optional(string)<br>      content_handling_strategy = optional(string)<br>      credentials_arn           = optional(string)<br>      description               = optional(string)<br>      method                    = optional(string)<br>      subtype                   = optional(string)<br>      type                      = optional(string, "AWS_PROXY")<br>      uri                       = optional(string)<br>      passthrough_behavior      = optional(string)<br>      payload_format_version    = optional(string)<br>      request_parameters        = optional(map(string), {})<br>      request_templates         = optional(map(string), {})<br>      response_parameters = optional(list(object({<br>        mappings    = map(string)<br>        status_code = string<br>      })))<br>      template_selection_expression = optional(string)<br>      timeout_milliseconds          = optional(number)<br>      tls_config = optional(object({<br>        server_name_to_verify = optional(string)<br>      }))<br><br>      # Integration Response<br>      response = optional(object({<br>        content_handling_strategy     = optional(string)<br>        integration_response_key      = optional(string)<br>        response_templates            = optional(map(string))<br>        template_selection_expression = optional(string)<br>      }), {})<br>    })<br>  }))</pre> | `{}` | no |
| <a name="input_stage_access_log_settings"></a> [stage\_access\_log\_settings](#input\_stage\_access\_log\_settings) | Settings for logging access in this stage. Use the aws\_api\_gateway\_account resource to configure [permissions for CloudWatch Logging](https://docs.aws.amazon.com/apigateway/latest/developerguide/set-up-logging.html#set-up-access-logging-permissions) | <pre>object({<br>    create_log_group            = optional(bool, true)<br>    destination_arn             = optional(string)<br>    format                      = optional(string)<br>    log_group_name              = optional(string)<br>    log_group_retention_in_days = optional(number, 30)<br>    log_group_kms_key_id        = optional(string)<br>    log_group_skip_destroy      = optional(bool)<br>    log_group_class             = optional(string)<br>    log_group_tags              = optional(map(string), {})<br>  })</pre> | `{}` | no |
| <a name="input_stage_client_certificate_id"></a> [stage\_client\_certificate\_id](#input\_stage\_client\_certificate\_id) | The identifier of a client certificate for the stage. Use the `aws_api_gateway_client_certificate` resource to configure a client certificate. Supported only for WebSocket APIs | `string` | `null` | no |
| <a name="input_stage_default_route_settings"></a> [stage\_default\_route\_settings](#input\_stage\_default\_route\_settings) | The default route settings for the stage | <pre>object({<br>    data_trace_enabled       = optional(bool, true)<br>    detailed_metrics_enabled = optional(bool, true)<br>    logging_level            = optional(string)<br>    throttling_burst_limit   = optional(number, 500)<br>    throttling_rate_limit    = optional(number, 1000)<br>  })</pre> | `{}` | no |
| <a name="input_stage_description"></a> [stage\_description](#input\_stage\_description) | The description for the stage. Must be less than or equal to 1024 characters in length | `string` | `null` | no |
| <a name="input_stage_name"></a> [stage\_name](#input\_stage\_name) | The name of the stage. Must be between 1 and 128 characters in length | `string` | `"$default"` | no |
| <a name="input_stage_tags"></a> [stage\_tags](#input\_stage\_tags) | A mapping of tags to assign to the stage resource | `map(string)` | `{}` | no |
| <a name="input_stage_variables"></a> [stage\_variables](#input\_stage\_variables) | A map that defines the stage variables for the stage | `map(string)` | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Map of key + value pairs for assigning to resources | `map(string)` | `{}` | no |
| <a name="input_vpc_links"></a> [vpc\_links](#input\_vpc\_links) | Map of VPC Link definitions to create | <pre>map(object({<br>    name               = optional(string)<br>    security_group_ids = optional(list(string))<br>    subnet_ids         = optional(list(string))<br>    tags               = optional(map(string), {})<br>  }))</pre> | `{}` | no |

## Outputs

No outputs.
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

## Versioning  
This project uses a `.version` file at the root of the repo which the pipeline reads from and does a git tag.  

When you intend to commit to `main`, you will need to increment this version. Once the project is merged,
the pipeline will kick off and tag the latest git commit.  

## Development

### Prerequisites

- [terraform](https://learn.hashicorp.com/terraform/getting-started/install#installing-terraform)
- [terraform-docs](https://github.com/segmentio/terraform-docs)
- [pre-commit](https://pre-commit.com/#install)
- [golang](https://golang.org/doc/install#install)
- [golint](https://github.com/golang/lint#installation)

### Configurations

- Configure pre-commit hooks
  ```sh
  pre-commit install
  ```

### Versioning

while Contributing or doing git commit please specify the breaking change in your commit message whether its major,minor or patch

For Example

```sh
git commit -m "your commit message #major"
```
By specifying this , it will bump the version and if you don't specify this in your commit message then by default it will consider patch and will bump that accordingly

### Tests
- Tests are available in `test` directory
- Configure the dependencies
  ```sh
  cd test/
  go mod init github.com/sourcefuse/terraform-aws-refarch-<module_name>
  go get github.com/gruntwork-io/terratest/modules/terraform
  ```
- Now execute the test  
  ```sh
  go test -timeout  30m
  ```

## Authors

This project is authored by:
- SourceFuse ARC Team
