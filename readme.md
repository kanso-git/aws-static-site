## 🌍 Static Website Deployment on AWS with Terraform

### 📖 Overview

This Terraform project provisions a **fully serverless static website** hosted on **Amazon S3**, delivered securely via **CloudFront CDN**, and managed through **Route 53 DNS** and **AWS Certificate Manager (ACM)** for HTTPS.

It provides:

* 🚀 **Scalable static hosting** via S3
* 🔒 **HTTPS** through ACM-managed certificates
* 🌐 **Global CDN distribution** with CloudFront
* 🧭 **Custom domain & DNS records** in Route 53
* ⚙️ **Terraform remote state** stored securely in S3 with DynamoDB locking
* ♻️ **Automatic cache invalidation** after updates — so visitors always see the latest version

---

## 🧱 Architecture Diagram

```mermaid
graph TD
  A[Local Files html folder] -->|Terraform Upload| B[S3 Static Bucket]
  B -->|Origin Access Control| C[CloudFront CDN]
  D[ACM Certificate us-east-1] -->|SSL Validation| C
  C -->|Alias| E[Route53 Hosted Zone]
  E -->|NS Delegation| F[Domain Registrar Namecheap]
  C -->|HTTPS Access| G[End Users]
```

---

## ⚙️ Prerequisites

Before you start, ensure you have:

| Tool        | Version              | Description                                                  |
| ----------- | -------------------- | ------------------------------------------------------------ |
| Terraform   | ≥ 1.8.0              | Infrastructure as Code tool                                  |
| AWS CLI     | Latest               | To verify resources and manage your AWS account              |
| AWS Account | Active               | With permissions to manage S3, CloudFront, ACM, and Route 53 |
| Domain Name | e.g., `tf-site.site` | Purchased from a registrar (like Namecheap)                  |

---

## 🚀 Initial Deployment

### 1️⃣ Configure Your Domain & Backend

Edit `terraform.tfvars`:

```hcl
domain_name  = "tf-site.site"
www_domain   = "www.tf-site.site"
aws_region   = "eu-central-2"
acm_region   = "us-east-1"
site_folder  = "./html"
```

Edit `backend.conf` to configure Terraform remote state:

```hcl
bucket         = "experts-lab-terraform-states"
key            = "tf-site.site/terraform.tfstate"
region         = "eu-central-2"
dynamodb_table = "terraform-locks"
encrypt        = true
```

---

### 2️⃣ Initialize Terraform

```bash
terraform init -reconfigure -backend-config=backend.conf
```

---

### 3️⃣ Plan and Deploy

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

Terraform will:

* Create the S3 bucket and upload your website files
* Request and validate an SSL certificate
* Create the CloudFront distribution
* Set up Route 53 DNS records
* Output the CloudFront domain and name servers

---

### 4️⃣ Manual Step — Update Your Domain Registrar

After the initial deployment, you’ll get **4 AWS Name Servers** from Route 53.

Example output:

```
Outputs:

route53_name_servers = [
  "ns-106.awsdns-13.com",
  "ns-965.awsdns-56.net",
  "ns-1503.awsdns-59.org",
  "ns-2021.awsdns-60.co.uk",
]
```

👉 Go to your **domain registrar (e.g., Namecheap)**
and **replace** the existing nameservers with the AWS ones above.

This delegates DNS control to Route 53 and enables HTTPS validation.

🕓 Wait about **15–30 minutes** for DNS propagation before your site becomes fully accessible at:

```
https://tf-site.site
https://www.tf-site.site
```

---

## 🔄 Updating Your Website

When you **add or change content** (e.g., edit `index.html` or add new images):

1. Save your updated files inside the local `./html` folder.
2. Re-run:

```bash
terraform plan -out=tfplan
terraform apply tfplan
```

Terraform will:

* Detect which files changed
* Upload them to S3
* Trigger **CloudFront cache invalidation**
* Make changes visible to all users instantly

✅ No manual cache clearing required.

---

## 🧹 Destroying the Environment

If you ever want to **remove everything** created by Terraform:

```bash
terraform destroy
```

⚠️ This will delete:

* The S3 website bucket (and its content)
* CloudFront distribution
* ACM certificate
* Route 53 records and zone (if created by Terraform)

Your remote Terraform state (in `experts-lab-terraform-states`) will remain intact.

---

## 🧭 Outputs Summary

After a successful deployment, Terraform displays:

| Output                     | Description                          |
| -------------------------- | ------------------------------------ |
| **bucket_name**            | S3 bucket used for hosting           |
| **cloudfront_domain_name** | CloudFront distribution endpoint     |
| **route53_name_servers**   | AWS NS records (for registrar setup) |
| **root_domain_url**        | Main domain HTTPS URL                |
| **www_domain_url**         | WWW subdomain HTTPS URL              |

---

## 🧠 How It Works (Quick Recap)

1. **Terraform** provisions infrastructure as code.
2. **S3** hosts your static website content.
3. **CloudFront** distributes your site globally with HTTPS.
4. **ACM** provides a trusted SSL certificate (validated via Route 53).
5. **Route 53** manages DNS records for your domain.
6. **Terraform backend** keeps state safely in S3 and locks it in DynamoDB.
7. **Cache invalidation** ensures users always see your latest updates.

