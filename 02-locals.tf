# =====================================================================
# 🧮 Local Values
# ---------------------------------------------------------------------
# Locals are computed variables that simplify references across
# multiple Terraform files (e.g., consistent names, derived values).
# =====================================================================

locals {
  # -------------------------------------------------------------------
  # 🪣 S3 Origin ID (used by CloudFront to identify the S3 bucket origin)
  # -------------------------------------------------------------------
  s3_origin_id = "s3-${var.domain_name}"

  # -------------------------------------------------------------------
  # 📁 Website Index and Error Documents
  # -------------------------------------------------------------------
  website_index_document = "index.html"
  website_error_document = "index.html" # You can change this if you have a custom 404.html

  # -------------------------------------------------------------------
  # 🌍 Derived Domain Information
  # -------------------------------------------------------------------
  root_domain = var.domain_name
  www_domain  = var.www_domain

  # -------------------------------------------------------------------
  # 🧾 Cache Invalidation Path
  # -------------------------------------------------------------------
  # Used later for CloudFront invalidation whenever files are updated.
  cache_invalidation_paths = ["/*"]

  # -------------------------------------------------------------------
  # 🪶 Tags (useful for filtering and cost tracking)
  # -------------------------------------------------------------------
  common_tags = {
    Project     = "StaticWebsite"
    Environment = "production"
    ManagedBy   = "Terraform"
    Domain      = var.domain_name
  }
}
