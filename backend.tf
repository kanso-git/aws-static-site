# =====================================================================
# 💾 Terraform Backend Configuration
# ---------------------------------------------------------------------
# This file defines the remote backend used by Terraform to:
#   - Store the state file securely in an S3 bucket
#   - Lock state updates via DynamoDB
# 
# 🔒 No hardcoded credentials or identifiers are placed here.
#     All values (bucket, key, region, etc.) are supplied via
#     the backend.conf file when running:
#        terraform init -backend-config=backend.conf
#
# Example backend.conf:
#   bucket         = "unique-bucket-name"
#   key            = "domain_name/terraform.tfstate"
#   region         = "eu-central-2"
#   dynamodb_table = "terraform-locks"
#   encrypt        = true
# =====================================================================

terraform {
  backend "s3" {}
}
