resource "aws_acm_certificate" "main" {
  domain_name       = "vishvesh.us.kg"
  validation_method = "DNS"

  tags = {
    Name = "${var.project_name}-acm-cert"
  }

}
