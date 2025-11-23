########################################
# Provider and data sources
########################################
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

# Default VPC reference (do not create a new VPC)
data "aws_vpc" "default" {
  default = true
}

# Ubuntu 20.04 LTS (Focal) AMI from Canonical in the chosen region
data "aws_ami" "ubuntu_2004" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

########################################
# Security group (HTTP 80, SSH 22)
########################################
resource "aws_security_group" "web_sg" {
  name        = "nginx-web-sg"
  description = "Allow HTTP (80) and SSH (22)"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "nginx-web-sg"
    Project     = "terraform-nginx-ubuntu"
    ManagedBy   = "terraform"
  }
}

########################################
# EC2 instance (Ubuntu 20.04, t2.micro)
########################################
resource "aws_instance" "nginx" {
  ami                    = data.aws_ami.ubuntu_2004.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = var.key_name # Must exist in AWS; set via variables

  # Let AWS pick a default subnet in the default VPC (no custom networking)
  # Default subnets typically auto-assign public IPs; ensure public access to test HTTP.
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/usr/bin/env bash
    set -euxo pipefail

    # Update and install Nginx
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get install -y nginx

    # Custom index page
    cat >/var/www/html/index.html <<'HTML'
    <!doctype html>
    <html lang="en">
    <head>
      <meta charset="utf-8">
      <title>Nginx on Ubuntu (Terraform)</title>
      <style>
        body { font-family: system-ui, -apple-system, Segoe UI, Roboto, Helvetica, Arial, sans-serif; margin: 3rem; }
        h1 { color: #2c7be5; }
        code { background: #f4f6f8; padding: 0.2rem 0.4rem; border-radius: 4px; }
      </style>
    </head>
    <body>
      <h1>Welcome to the Terraform-managed Nginx Server on Ubuntu</h1>
      <p>This EC2 instance was provisioned with Terraform, running Nginx on Ubuntu 20.04 LTS.</p>
    </body>
    </html>
    HTML

    systemctl enable nginx
    systemctl restart nginx
  EOF

  tags = {
    Name        = "nginx-ubuntu-2004"
    Project     = "terraform-nginx-ubuntu"
    ManagedBy   = "terraform"
  }
}