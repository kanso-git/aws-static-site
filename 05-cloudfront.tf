# =====================================================================
# 🌎 CloudFront Distribution with OAC
# ---------------------------------------------------------------------
#  - Secure S3 access through Origin Access Control (OAC)
#  - HTTPS via validated ACM certificate
#  - Supports both root and www domain aliases
# =====================================================================

resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "${var.domain_name}-oac"
  description                       = "OAC for ${var.domain_name}"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

data "aws_cloudfront_cache_policy" "caching_optimized" {
  name = "Managed-CachingOptimized"
}

resource "aws_cloudfront_distribution" "cdn" {
  enabled         = true
  is_ipv6_enabled = true
  comment         = "CDN for ${var.domain_name}"
  price_class     = "PriceClass_100"

  aliases = [var.domain_name, var.www_domain]
  default_root_object = "index.html"

  origin {
    domain_name              = aws_s3_bucket.site_bucket.bucket_regional_domain_name
    origin_id                = local.s3_origin_id
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = local.s3_origin_id

    viewer_protocol_policy = "redirect-to-https"
    cache_policy_id        = data.aws_cloudfront_cache_policy.caching_optimized.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.site_cert_validation.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  depends_on = [
    aws_acm_certificate_validation.site_cert_validation,
    aws_s3_bucket.site_bucket
  ]

  tags = {
    Name = "${var.domain_name}-cdn"
  }
}

# ---------------------------------------------------------------------
# 🪣 Allow CloudFront to Read from S3
# ---------------------------------------------------------------------
resource "aws_s3_bucket_policy" "allow_cloudfront" {
  bucket = aws_s3_bucket.site_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowCloudFrontServicePrincipalReadOnly"
        Effect   = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action   = ["s3:GetObject"]
        Resource = "${aws_s3_bucket.site_bucket.arn}/*"
        Condition = {
          StringEquals = { "AWS:SourceArn" = aws_cloudfront_distribution.cdn.arn }
        }
      }
    ]
  })
}

# ---------------------------------------------------------------------
# 🌀 CloudFront Cache Invalidation (manual step)
# ---------------------------------------------------------------------
# Terraform AWS provider v6.x does not yet support invalidations.
# Run manually when you change site content:
#
#   aws cloudfront create-invalidation \
#     --distribution-id $(terraform output -raw cloudfront_distribution_id_internal) \
#     --paths "/*"
# ---------------------------------------------------------------------

output "cloudfront_distribution_id_internal" {
  value       = aws_cloudfront_distribution.cdn.id
  description = "Internal: CloudFront distribution ID (used for manual invalidations)."
}
