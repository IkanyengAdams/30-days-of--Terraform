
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
  type = string
}


# ============================================================
# 2. PRIMARY AWS REGION
# ============================================================
# Defines the AWS region where the Primary VPC
# and its associated resources will be deployed.
#
# Default: us-east-1 (N. Virginia)

variable "primary" {
  type = string
  default = "us-east-1"
}


# ============================================================
# 3. SECONDARY AWS REGION
# ============================================================
# Defines the AWS region where the Secondary VPC
# and its associated resources will be deployed.
#
# Default: us-west-2 (Oregon)

variable "secondary" {
  type = string
  default = "us-west-2"
}


# ============================================================
# 4. PRIMARY VPC CIDR BLOCK
# ============================================================
# Defines the private IPv4 address range of the Primary VPC.
#
# 10.0.0.0/16 provides a range of private IP addresses
# for resources deployed inside this VPC.

variable "primary_vpc_cidr" {
  default = "10.0.0.0/16"
}


# ============================================================
# 5. SECONDARY VPC CIDR BLOCK
# ============================================================
# Defines the private IPv4 address range of the Secondary VPC.
#
# 10.1.0.0/16 provides a separate private IP address range.
#
# The two VPC CIDR ranges must not overlap for VPC
# peering to be established successfully.

variable "secondary_vpc_cidr" {
  default = "10.1.0.0/16"
}


# ============================================================
# 6. PRIMARY SUBNET CIDR
# ============================================================
# Defines the intended CIDR range for the Primary subnet.
#
# This variable is defined for subnet configuration.
# However, the supplied main.tf currently references
# primary_vpc_cidr in the Primary subnet resource instead.

variable "primary_subnet_cidr" {
  description = "CIDR block for the primary subnet"
  type        = string
  default     = "10.0.1.0/24"
}


# ============================================================
# 7. SECONDARY SUBNET CIDR
# ============================================================
# Defines the intended CIDR range for the Secondary subnet.
#
# This variable is defined for subnet configuration.
# However, the supplied main.tf currently references
# secondary_vpc_cidr in the Secondary subnet resource instead.

variable "secondary_subnet_cidr" {
  description = "CIDR block for the secondary subnet"
  type        = string
  default     = "10.1.1.0/24"
}


# ============================================================
# 8. EC2 INSTANCE TYPE
# ============================================================
# Defines the EC2 instance type used by both instances.
#
# The default is t2.micro, a small general-purpose instance.
# Actual availability and pricing depend on the region
# and AWS account eligibility.

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}


# ============================================================
# 9. PRIMARY EC2 KEY PAIR
# ============================================================
# Specifies the name of the EC2 key pair used by
# the Primary instance in us-east-1.
#
# The default is an empty string.
# Supply an existing key pair name if SSH access is required.

variable "primary_key_name" {
  description = "Name of the SSH key pair for Primary VPC instance (us-east-1)"
  type        = string
  default     = ""
}


# ============================================================
# 10. SECONDARY EC2 KEY PAIR
# ============================================================
# Specifies the name of the EC2 key pair used by
# the Secondary instance in us-west-2.
#
# EC2 key pairs are region-specific, so the key pair
# must exist in the Secondary AWS region.

variable "secondary_key_name" {
  description = "Name of the SSH key pair for Secondary VPC instance (us-west-2)"
  type        = string
  default     = ""
}
