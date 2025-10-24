# =====================================================================
# 🌐 Route 53 DNS Configuration
# ---------------------------------------------------------------------
# Creates DNS records for:
#   - Root domain (A record → CloudFront)
#   - www subdomain (CNAME → root domain)
# Ensures full integration with CloudFront & ACM certificates.
# =====================================================================

# ---------------------------------------------------------------------
# 🏁 Root Domain (A Record)
# ---------------------------------------------------------------------
# Points the root domain (example.com) to the CloudFront distribution.
# Uses alias instead of static IP so it automatically resolves via AWS.
# ---------------------------------------------------------------------
resource "aws_route53_record" "root_domain" {
  zone_id = aws_route53_zone.site_zone.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.cdn.domain_name
    zone_id                = aws_cloudfront_distribution.cdn.hosted_zone_id
    evaluate_target_health = false
  }

  depends_on = [
    aws_cloudfront_distribution.cdn,
    aws_acm_certificate_validation.site_cert_validation
  ]
}

# ---------------------------------------------------------------------
# 🌍 WWW Subdomain (CNAME Record)
# ---------------------------------------------------------------------
# Redirects www.example.com → example.com (CloudFront handles HTTPS)
# If you prefer both to point to CloudFront directly, use the alias
# example below instead of this CNAME.
# ---------------------------------------------------------------------
resource "aws_route53_record" "www_domain" {
  zone_id = aws_route53_zone.site_zone.zone_id
  name    = "www.${var.domain_name}"
  type    = "CNAME"
  ttl     = 300
  records = [var.domain_name]

  depends_on = [
    aws_route53_record.root_domain
  ]
}

# ---------------------------------------------------------------------
# 🔎 Optional: Alternative direct alias for www (disabled)
# ---------------------------------------------------------------------
# Uncomment this if you want CloudFront to handle both directly.
# ---------------------------------------------------------------------
# resource "aws_route53_record" "www_domain_alias" {
#   zone_id = aws_route53_zone.site_zone.zone_id
#   name    = "www.${var.domain_name}"
#   type    = "A"
#
#   alias {
#     name                   = aws_cloudfront_distribution.cdn.domain_name
#     zone_id                = aws_cloudfront_distribution.cdn.hosted_zone_id
#     evaluate_target_health = false
#   }
#
#   depends_on = [
#     aws_cloudfront_distribution.cdn
#   ]
# }

# ---------------------------------------------------------------------
# 📤 Outputs
# ---------------------------------------------------------------------
output "dns_root_record" {
  value       = aws_route53_record.root_domain.fqdn
  description = "FQDN of root domain (A record)"
}

output "dns_www_record" {
  value       = aws_route53_record.www_domain.fqdn
  description = "FQDN of www CNAME record"
}
