variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "ssh_key_name" {
  description = "Name of your AWS SSH key pair (without .pem extension)"
  type        = string
}

variable "my_ip" {
  description = "Your IP address for SSH access (CIDR format, e.g., 1.2.3.4/32)"
  type        = string
}

variable "owner_email" {
  description = "Your email address for resource tagging"
  type        = string
}

variable "confluent_cloud_api_key" {
  description = "Confluent Cloud API Key"
  type        = string
  sensitive   = true
}

variable "confluent_cloud_api_secret" {
  description = "Confluent Cloud API Secret"
  type        = string
  sensitive   = true
}

variable "instance_type" {
  description = "EC2 instance type for Oracle"
  type        = string
  default     = "t2.xlarge"
}

variable "oracle_version" {
  description = "Oracle container image (21c or 23ai)"
  type        = string
  default     = "21c"
}

variable "cluster_type" {
  description = "Confluent Cloud cluster type (BASIC, STANDARD, DEDICATED)"
  type        = string
  default     = "BASIC"
}

variable "environment_name" {
  description = "Name for the lab environment"
  type        = string
  default     = "oracle-cdc-lab"
}

locals {
  oracle_image_map = {
    "21c"  = "gvenzl/oracle-xe:21-slim"
    "23ai" = "gvenzl/oracle-free:23-slim"
  }

  oracle_image = local.oracle_image_map[var.oracle_version]

  # Generate random suffix for uniqueness
  resource_suffix = random_id.suffix.hex

  common_tags = {
    Project      = "Oracle-CDC-XStream-Lab"
    Environment  = "lab"
    ManagedBy    = "Terraform"
    Owner        = var.owner_email
    LabPurpose   = "Learn Oracle XStream CDC"
  }
}

resource "random_id" "suffix" {
  byte_length = 4
}
