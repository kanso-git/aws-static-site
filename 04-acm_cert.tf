# =====================================================================
# 🔐 AWS Certificate Manager (ACM) Certificate
# ---------------------------------------------------------------------
# Creates an SSL/TLS certificate in us-east-1 (required by CloudFront)
# and automatically validates it using Route 53 DNS records.
# =====================================================================

# ---------------------------------------------------------------------
# 🗺️ Create a public Route 53 hosted zone for the domain
# ---------------------------------------------------------------------
# This hosted zone will be used for:
#  - DNS validation of the ACM certificate
#  - Root & www records for CloudFront
# ---------------------------------------------------------------------
resource "aws_route53_zone" "site_zone" {
  name = var.domain_name

  tags = merge(local.common_tags, {
    Name = "${var.domain_name}-zone"
  })
}

# ---------------------------------------------------------------------
# 📜 Request an ACM certificate (in us-east-1 for CloudFront)
# ---------------------------------------------------------------------
resource "aws_acm_certificate" "site_cert" {
  provider                  = aws.acm
  domain_name               = var.domain_name
  subject_alternative_names = [var.www_domain]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = merge(local.common_tags, {
    Name = "${var.domain_name}-cert"
  })
}

# ---------------------------------------------------------------------
# 🧾 Create DNS validation records in Route 53
# ---------------------------------------------------------------------
# AWS provides the required CNAME validation entries in the
# domain_validation_options attribute.
# We automatically create the records for each domain.
# ---------------------------------------------------------------------
resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.site_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  }

  zone_id = aws_route53_zone.site_zone.zone_id
  name    = each.value.name
  type    = each.value.type
  ttl     = 300
  records = [each.value.record]
}

# ---------------------------------------------------------------------
# ✅ Validate the certificate after DNS propagation
# ---------------------------------------------------------------------
resource "aws_acm_certificate_validation" "site_cert_validation" {
  provider                = aws.acm
  certificate_arn         = aws_acm_certificate.site_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]

  depends_on = [aws_route53_record.cert_validation]
}

# ---------------------------------------------------------------------
# 📤 Outputs for reuse in CloudFront
# ---------------------------------------------------------------------
output "certificate_arn" {
  description = "ARN of the validated ACM SSL certificate."
  value       = aws_acm_certificate.site_cert.arn
}

output "hosted_zone_id" {
  description = "ID of the created Route 53 hosted zone."
  value       = aws_route53_zone.site_zone.zone_id
}
