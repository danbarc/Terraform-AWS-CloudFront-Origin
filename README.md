# Terraform AWS CloudFront + Digital Ocean Origin

Production-ready Terraform configuration that sets up **AWS CloudFront** as a global CDN in front of a WordPress site hosted on **Digital Ocean** (Droplet).

**Website**: [originbrazil.com](https://originbrazil.com)

## Features

- ACM Certificate with DNS validation
- CloudFront Distribution with global edge locations (`PriceClass_All`)
- Optimized cache behaviors for WordPress (static assets + dynamic paths)
- HTTPS enforcement + HTTP/2 + HTTP/3 support
- Security headers ready
- Easy to extend with WAF, logging, or origin protection

## Project Structure

```bash
.
├── main.tf
├── providers.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars.example
├── .gitignore
└── README.md

```

## Prerequisites

- AWS Account with IAM user (AdministratorAccess or limited permissions)
- Digital Ocean Droplet with WordPress accessible via domain
- Domain originbrazil.com managed in Digital Ocean DNS

## Quick Start

# 1. Clone the repo
git clone https://github.com/YOURUSERNAME/Terraform-AWS-CloudFront-Origin.git
cd Terraform-AWS-CloudFront-Origin

# 2. Copy example variables
cp terraform.tfvars.example terraform.tfvars

# 3. Edit terraform.tfvars with your values

# 4. Initialize and deploy

terraform init

terraform plan

terraform apply