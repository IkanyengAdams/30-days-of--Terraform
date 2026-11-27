
# ============================================================
# DATA SOURCES FOR VPC PEERING PROJECT
# ============================================================
# Data sources allow Terraform to retrieve information
# about existing resources or infrastructure from AWS.
#
# Unlike Terraform resources, data sources do not create
# infrastructure. They look up information that can be
# referenced elsewhere in the configuration.


# ============================================================
# 1. PRIMARY REGION AVAILABILITY ZONES
# ============================================================
# Retrieves the Availability Zones currently available
# in the Primary AWS region.
#
# provider = aws.primary ensures Terraform queries
# the correct AWS region.
#
# state = "available" filters the results to Availability
# Zones that are currently available for use.
#
# The main.tf file references the first returned AZ using:
# data.aws_availability_zones.primary.names[0]

data "aws_availability_zones" "primary" {
  provider = aws.primary
  state    = "available"
}


# ============================================================
# 2. SECONDARY REGION AVAILABILITY ZONES
# ============================================================
# Retrieves the available Availability Zones in the
# Secondary AWS region.
#
# This allows the Secondary subnet to be deployed in an
# Availability Zone belonging to its own AWS region.
#
# The main.tf file references the first returned AZ using:
# data.aws_availability_zones.secondary.names[0]

data "aws_availability_zones" "secondary" {
  provider = aws.secondary
  state    = "available"
}


# ============================================================
# 3. PRIMARY REGION UBUNTU AMI
# ============================================================
# Searches for an Ubuntu 24.04 LTS AMI in the Primary region.
#
# An AMI (Amazon Machine Image) provides the operating system
# and other information required to launch an EC2 instance.
#
# most_recent = true selects the latest image matching
# the filters below.
#
# owners = ["099720109477"] restricts the search to Canonical,
# the publisher of official Ubuntu images.
#
# FILTER 1:
# Searches for Ubuntu 24.04 LTS Noble Numbat images using
# the specified image naming pattern.
#
# FILTER 2:
# Requires HVM virtualization.
#
# FILTER 3:
# Requires the x86_64 CPU architecture.
#
# The resulting AMI ID is referenced by the Primary EC2
# instance in main.tf.

data "aws_ami" "primary_ami" {
  provider    = aws.primary
  most_recent = true
  owners      = ["099720109477"] # Canonical (Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}


# ============================================================
# 4. SECONDARY REGION UBUNTU AMI
# ============================================================
# Performs the same AMI lookup in the Secondary AWS region.
#
# AMI IDs are regional resources, which means the Primary
# region's AMI ID should not simply be reused in another region.
#
# Terraform independently searches for the latest matching
# Ubuntu 24.04 LTS image in the Secondary region.
#
# The resulting AMI ID is used when launching the
# Secondary EC2 instance.

data "aws_ami" "secondary_ami" {
  provider    = aws.secondary
  most_recent = true
  owners      = ["099720109477"] # Canonical (Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
