
# ============================================================
# INPUT VARIABLES FOR VPC PEERING PROJECT
# ============================================================
# Variables allow us to configure infrastructure without
# hardcoding every value directly into resource definitions.


# ============================================================
# 1. ENVIRONMENT
# ============================================================
# Identifies the deployment environment.
# The default value is "dev", representing development.

variable "environment" {
  default = "dev"
  type    = string
}


# ============================================================
# 2. PRIMARY AWS REGION
# ============================================================
# Defines the AWS region where the Primary VPC
# and its associated resources will be deployed.
#
# Default: us-east-1 (N. Virginia)

variable "primary" {
  type    = string
  default = "us-east-1"
}


