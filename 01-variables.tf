# =====================================================================
# 📦 Variables Definition
# ---------------------------------------------------------------------
# This file defines all input variables used across the Terraform project.
# Each variable can be overridden via terraform.tfvars or CLI -var arguments.
# =====================================================================

# ---------------------------------------------------------------------
# 🌐 Domain Configuration
# ---------------------------------------------------------------------
variable "domain_name" {
  description = "Root domain name (must match the primary S3 bucket name)."
  type        = string
}

variable "www_domain" {
  description = "WWW subdomain for redirects and CloudFront aliases."
  type        = string
}

# ---------------------------------------------------------------------
# ☁️ AWS Region Settings
# ---------------------------------------------------------------------
variable "aws_region" {
  description = "AWS region where primary resources (S3, Route53, CloudFront) will be created."
  type        = string
  default     = "eu-central-2"
}

variable "acm_region" {
  description = "Region for AWS Certificate Manager (must be us-east-1 for CloudFront SSL)."
  type        = string
  default     = "us-east-1"
}

# ---------------------------------------------------------------------
# 🗂️ Local Site Folder
# ---------------------------------------------------------------------
variable "site_folder" {
  description = "Path to the local folder containing static website files (index.html, assets, etc.)."
  type        = string
  default     = "./html"
}

# ---------------------------------------------------------------------
# 🧾 MIME Type Mapping
# ---------------------------------------------------------------------
# Used when uploading files to S3 to set proper Content-Type headers.
# You can extend this map if you add new file types (e.g., mp4, pdf, etc.).
# ---------------------------------------------------------------------
variable "mime_types" {
  description = "Mapping of file extensions to MIME types for S3 uploads."
  type        = map(string)
  default = {
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
    json = "application/json"
    jpg  = "image/jpeg"
    jpeg = "image/jpeg"
    png  = "image/png"
    gif  = "image/gif"
    svg  = "image/svg+xml"
    ico  = "image/x-icon"
    txt  = "text/plain"
    webp = "image/webp"
  }
}
