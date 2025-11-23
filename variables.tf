########################################
# Variables (simple and explicit)
########################################

variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-west-2" # Oregon. Change as needed.
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Existing EC2 key pair name for SSH access (must already exist)"
  type        = string
}