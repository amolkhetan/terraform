# Terraform Nginx on Ubuntu 20.04 (Default VPC)

This project provisions a t2.micro Ubuntu 20.04 EC2 instance in the default VPC, configures a security group for HTTP and SSH, installs Nginx via user_data, and serves a custom index page.

## Prerequisites
- Terraform CLI (>= 1.6)
- AWS credentials configured (env vars or AWS CLI profile)
- Optional: An existing EC2 Key Pair if you plan to SSH (`key_name`)

## Files
- `main.tf` — Provider, data sources, security group, EC2 instance
- `variables.tf` — Region, instance type, key name
- `outputs.tf` — Public IP and DNS outputs
- `README.md` — Instructions and resource overview

## How to run
1. Initialize: terraform init
2. Review the plan: terraform plan
3. Apply: terraform apply



**Validations**

![alt text](image.png)

Looks AWS Token is expired and I can't regenerate new one. Due to which end to end testing not possible at the moment chasing Team to get access for me

![alt text](image-1.png)