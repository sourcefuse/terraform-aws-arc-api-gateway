data "aws_ssm_parameter" "domain" {
  name            = "/iac/route53/domain"
  with_decryption = true
}

locals {
  domain = data.aws_ssm_parameter.domain.value
}
