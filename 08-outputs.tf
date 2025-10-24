# =====================================================================
# 📤 Terraform Outputs
# ---------------------------------------------------------------------
# These outputs summarize your deployment results:
#  - S3 bucket name
#  - CloudFront distribution URL
#  - DNS name servers for Route53 domain
#  - Friendly test URLs for root + www domains
# =====================================================================

# ---------------------------------------------------------------------
# 🪣 S3 Bucket Name
# ---------------------------------------------------------------------
output "bucket_name" {
  description = "Name of the S3 bucket hosting the static site."
  value       = aws_s3_bucket.site_bucket.id
}

# ---------------------------------------------------------------------
# 🌐 CloudFront Distribution URL
# ---------------------------------------------------------------------
output "cloudfront_domain_name" {
  description = "Public CloudFront domain name (use for direct access/testing)."
  value       = "https://${aws_cloudfront_distribution.cdn.domain_name}"
}

# ---------------------------------------------------------------------
# 🏷️ Route53 Name Servers
# ---------------------------------------------------------------------
output "route53_name_servers" {
  description = "Name servers to configure at your domain registrar (e.g., Namecheap)."
  value       = aws_route53_zone.site_zone.name_servers
}

# ---------------------------------------------------------------------
# 💡 Helpful Full URLs
# ---------------------------------------------------------------------
output "root_domain_url" {
  description = "Main website URL (root domain)."
  value       = "https://${var.domain_name}"
}

output "www_domain_url" {
  description = "WWW subdomain URL (if configured)."
  value       = "https://${var.www_domain}"
}
