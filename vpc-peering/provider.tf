
# ============================================================
# TERRAFORM AND AWS PROVIDER CONFIGURATION
# ============================================================
# The terraform block defines the providers required
# by this project.
#
# required_providers specifies the AWS provider source
# and the acceptable provider version.
#
# "~> 6.0" allows compatible AWS provider 6.x versions
# but does not automatically upgrade to version 7.x.

terraform {
   
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# ============================================================
# PRIMARY AWS PROVIDER
# ============================================================
# Configures the AWS provider for the Primary region.
#
# region = var.primary retrieves the region from
# the primary input variable.
#
# alias = "primary" gives this provider configuration
# a unique name.
#
# Resources using provider = aws.primary will be
# deployed in this region.

# Configure the AWS Provider
provider "aws" {
  region = var.primary
  alias = "primary"
}


# ============================================================
# SECONDARY AWS PROVIDER
# ============================================================
# Configures a second AWS provider for the Secondary region.
#
# region = var.secondary retrieves the Secondary region
# from the corresponding input variable.
#
# alias = "secondary" allows Terraform to distinguish
# this provider from the Primary provider.
#
# Resources using provider = aws.secondary will be
# deployed in the Secondary AWS region.

provider "aws" {
  region = var.secondary
  alias = "secondary"
}
