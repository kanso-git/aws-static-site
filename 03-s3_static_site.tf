# =====================================================================
# 🪣 S3 Static Website Hosting
# ---------------------------------------------------------------------
# This module creates:
# - an S3 bucket to host static files
# - modern ownership control (no ACLs)
# - public access block (CloudFront handles access)
# - static website configuration (index.html, error.html)
# - secure policy allowing CloudFront access only
# =====================================================================

# ---------------------------------------------------------------------
# 🪣 Create the main S3 bucket for the static site
# ---------------------------------------------------------------------
resource "aws_s3_bucket" "site_bucket" {
  bucket        = var.domain_name
  force_destroy = true

  tags = merge(local.common_tags, {
    Name = var.domain_name
  })
}

# ---------------------------------------------------------------------
# 🧾 Enforce modern ownership (no ACLs)
# ---------------------------------------------------------------------
resource "aws_s3_bucket_ownership_controls" "site" {
  bucket = aws_s3_bucket.site_bucket.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# ---------------------------------------------------------------------
# 🔒 Block public access (CloudFront will serve files securely)
# ---------------------------------------------------------------------
resource "aws_s3_bucket_public_access_block" "site" {
  bucket                  = aws_s3_bucket.site_bucket.id
  block_public_acls       = true
  block_public_policy     = false
  ignore_public_acls      = true
  restrict_public_buckets = false
}

# ---------------------------------------------------------------------
# 🌐 Enable static website hosting
# ---------------------------------------------------------------------
resource "aws_s3_bucket_website_configuration" "site" {
  bucket = aws_s3_bucket.site_bucket.id

  index_document {
    suffix = local.website_index_document
  }

  error_document {
    key = local.website_error_document
  }
}

# ---------------------------------------------------------------------
# 🔐 Bucket Policy (CloudFront access only)
# ---------------------------------------------------------------------
# This allows CloudFront (via its Origin Access Control) to read S3 content.
# It prevents direct public access to the bucket.
# ---------------------------------------------------------------------
resource "aws_s3_bucket_policy" "site_policy" {
  bucket = aws_s3_bucket.site_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipalRead"
        Effect = "Allow"
        Action = "s3:GetObject"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Resource = "${aws_s3_bucket.site_bucket.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.cdn.arn
          }
        }
      }
    ]
  })
}

# ---------------------------------------------------------------------
# ⚙️ Outputs for downstream usage
# ---------------------------------------------------------------------
output "s3_bucket_name" {
  description = "Name of the S3 bucket hosting the static website."
  value       = aws_s3_bucket.site_bucket.bucket
}

output "s3_bucket_website_endpoint" {
  description = "Public website endpoint for the S3 bucket."
  value       = aws_s3_bucket_website_configuration.site.website_endpoint
}
