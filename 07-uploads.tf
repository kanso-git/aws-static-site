# =====================================================================
# 📤 Upload Static Website Files to S3
# ---------------------------------------------------------------------
# Uploads all static files from var.site_folder (e.g., ./html)
# to the S3 bucket created for your website.
#
# ✅ Uses file hashes for idempotent updates.
# ✅ Automatically detects MIME type from file extension.
# ✅ Ready for manual CloudFront cache invalidation after upload.
# =====================================================================

# ---------------------------------------------------------------------
# 🗂️ Collect all site files
# ---------------------------------------------------------------------
locals {
  # Recursively collect all files in the local folder
  site_files = fileset(var.site_folder, "**")
}

# ---------------------------------------------------------------------
# 📦 Upload each file to the S3 bucket
# ---------------------------------------------------------------------
resource "aws_s3_object" "site_files" {
  for_each = { for file in local.site_files : file => file }

  bucket = aws_s3_bucket.site_bucket.id
  key    = each.value
  source = "${var.site_folder}/${each.value}"

  # ETag ensures Terraform detects file changes
  etag = filemd5("${var.site_folder}/${each.value}")

  # Detect MIME type from file extension
  content_type = lookup(
    var.mime_types,
    lower(regexall("[^.]+$", each.value)[0]),
    "application/octet-stream"
  )

  depends_on = [
    aws_s3_bucket.site_bucket,
    aws_s3_bucket_public_access_block.site,
    aws_s3_bucket_ownership_controls.site
  ]
}

# ---------------------------------------------------------------------
# 🌀 CloudFront Cache Invalidation (CLI fallback)
# on ~> 6.16, we can’t use that resource directly.
# The provider hashicorp/aws does not support resource type "aws_cloudfront_invalidation".
# ---------------------------------------------------------------------
resource "null_resource" "invalidate_after_upload" {
  depends_on = [aws_s3_object.site_files]

  # Create a unique trigger every time content changes
  triggers = {
    content_hash = join(",", [for f in local.site_files : filemd5("${var.site_folder}/${f}")])
  }

  provisioner "local-exec" {
    command = "aws cloudfront create-invalidation --distribution-id ${aws_cloudfront_distribution.cdn.id} --paths '/*'"
  }
}