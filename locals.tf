locals {

  access_log_format = jsonencode({
    httpMethod     = "$context.httpMethod"
    ip             = "$context.identity.sourceIp"
    protocol       = "$context.protocol"
    requestId      = "$context.requestId"
    requestTime    = "$context.requestTime"
    resourcePath   = "$context.resourcePath"
    responseLength = "$context.responseLength"
    status         = "$context.status"
  })
}
