
# ============================================================
# 1. PRIMARY VPC
# ============================================================
# Creates the first Virtual Private Cloud (VPC).
#
# A VPC is an isolated virtual network within AWS where
# resources such as EC2 instances can be deployed.
#
# provider = aws.primary tells Terraform to create this VPC
# in the AWS region configured by the primary provider.
#
# enable_dns_hostnames and enable_dns_support enable DNS
# functionality within the VPC.
#
# cidr_block defines the private IP address range available
# to resources inside this VPC.

resource "aws_vpc" "primary_vpc" {
  cidr_block       = var.primary_vpc_cidr
  provider = aws.primary
  enable_dns_hostnames = true
  enable_dns_support = true
  
  tags = {
    Name = "Primary-VPC-${var.primary}"
  }
}


# ============================================================
# 2. SECONDARY VPC
# ============================================================
# Creates the second VPC in a different AWS region.
#
# This VPC will eventually communicate with the Primary VPC
# through an AWS VPC Peering Connection.
#
# The secondary provider ensures that this resource is
# provisioned in the secondary AWS region.

resource "aws_vpc" "secondary_vpc" {
  cidr_block       = var.secondary_vpc_cidr
  provider = aws.secondary
  enable_dns_hostnames = true
  enable_dns_support = true
  
  tags = {
    Name = "Secondary-VPC-${var.secondary}"
  }
}


# ============================================================
# 3. PRIMARY VPC SUBNET
# ============================================================
# Creates a subnet inside the Primary VPC.
#
# A subnet divides a VPC's IP address range into smaller
# network segments.
#
# availability_zone selects the first available Availability
# Zone returned by the primary Availability Zone data source.
#
# map_public_ip_on_launch = true automatically assigns public
# IPv4 addresses to instances launched in this subnet.
#
# NOTE: A public IP alone does not make a subnet public.
# A route to an Internet Gateway is also required.

resource "aws_subnet" "primary_subnet" {
  provider                = aws.primary
  vpc_id                  = aws_vpc.primary_vpc.id
  cidr_block              = var.primary_vpc_cidr
  availability_zone       = data.aws_availability_zones.primary.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name        = "Primary-Subnet-${var.primary}"
    Environment = "Demo"
  }
}


# ============================================================
# 4. SECONDARY VPC SUBNET
# ============================================================
# Creates a subnet inside the Secondary VPC.
#
# This subnet serves as the network location for the
# Secondary EC2 instance.
#
# The subnet is deployed in the first available Availability
# Zone in the secondary AWS region.

resource "aws_subnet" "secondary_subnet" {
  provider                = aws.secondary
  vpc_id                  = aws_vpc.secondary_vpc.id
  cidr_block              = var.secondary_vpc_cidr
  availability_zone       = data.aws_availability_zones.secondary.names[0]
  map_public_ip_on_launch = true # we ar making the ip public

  tags = {
    Name        = "Secondary-Subnet-${var.secondary}"
    Environment = "Demo"
  }
}


# ============================================================
# 5. PRIMARY INTERNET GATEWAY
# ============================================================
# Creates and attaches an Internet Gateway (IGW) to the
# Primary VPC.
#
# An Internet Gateway allows communication between resources
# in a VPC and the public internet when the appropriate
# routing and security configurations are in place.
#
# An IGW by itself does not automatically make every resource
# inside the VPC publicly accessible.

resource "aws_internet_gateway" "primary_igw" {
  provider = aws.primary
  vpc_id = aws_vpc.primary_vpc.id

  tags = {
    Name        = "Primary-IGW-${var.primary}"
    Environment = "Demo"
  }
}


# ============================================================
# 6. SECONDARY INTERNET GATEWAY
# ============================================================
# Creates and attaches an Internet Gateway to the
# Secondary VPC.
#
# This provides the Secondary VPC with its own potential
# internet connectivity, independently of the Primary VPC.

resource "aws_internet_gateway" "secondary_igw" {
  provider = aws.secondary
  vpc_id   = aws_vpc.secondary_vpc.id

  tags = {
    Name        = "Secondary-IGW${var.secondary}"
    Environment = "Demo"
  }
}


# ============================================================
# 7. PRIMARY VPC ROUTE TABLE
# ============================================================
# Creates a route table for the Primary VPC.
#
# A route table determines where network traffic is directed
# based on its destination IP address.
#
# The route below sends traffic destined for 0.0.0.0/0
# (all IPv4 destinations) through the Primary Internet Gateway.
#
# This is the default internet route.
#
# IMPORTANT:
# This route does not mean that anyone can access the route
# table. Route tables control traffic paths, while Security
# Groups and Network ACLs control network access.

resource "aws_route_table" "primary_rt" {
  provider = aws.primary
  vpc_id   = aws_vpc.primary_vpc.id

  route {
    cidr_block = "0.0.0.0/0" # this is what we need to work on next make sure that not just anyone can reach the route tables through the IGW if that makes sense
    gateway_id = aws_internet_gateway.primary_igw.id
  }

  tags = {
    Name        = "Primary-Route-Table"
    Environment = "Demo"
  }
}


# ============================================================
# 8. SECONDARY VPC ROUTE TABLE
# ============================================================
# Creates the route table for the Secondary VPC.
#
# Its default route sends internet-bound IPv4 traffic
# through the Secondary Internet Gateway.
#
# Additional routes for VPC peering will be configured later
# in this file.

resource "aws_route_table" "secondary_rt" {
  provider = aws.secondary
  vpc_id   = aws_vpc.secondary_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.secondary_igw.id
  }

  tags = {
    Name        = "Secondary-Route-Table"
    Environment = "Demo"
  }
}


# ============================================================
# 9. PRIMARY ROUTE TABLE ASSOCIATION
# ============================================================
# Associates the Primary subnet with the Primary route table.
#
# This ensures that resources deployed in this subnet
# use the routes defined in primary_rt.

resource "aws_route_table_association" "primary_rta" { # associtate the subnets with the route tables
  provider = aws.primary
  subnet_id = aws_subnet.primary_subnet.id
  route_table_id = aws_route_table.primary_rt.id
}


# ============================================================
# 10. SECONDARY ROUTE TABLE ASSOCIATION
# ============================================================
# Associates the Secondary subnet with the Secondary
# route table.
#
# This ensures that resources deployed in the Secondary
# subnet use the routes configured in secondary_rt.

resource "aws_route_table_association" "secondary_rta" {
  provider       = aws.secondary
  subnet_id      = aws_subnet.secondary_subnet.id
  route_table_id = aws_route_table.secondary_rt.id
}


# ============================================================
# 11. VPC PEERING CONNECTION - REQUESTER
# ============================================================
# Initiates a VPC Peering Connection from the Primary VPC
# to the Secondary VPC.
#
# VPC Peering establishes private network connectivity
# between two VPCs using their private IP address ranges.
#
# provider = aws.primary identifies the requester side.
#
# vpc_id identifies the Primary VPC.
# peer_vpc_id identifies the Secondary VPC.
#
# peer_region specifies the AWS region where the peer VPC
# is located.
#
# auto_accept = false means the connection is not
# automatically accepted by the requester.
#
# The Secondary VPC must accept the peering request before
# the connection becomes active.

resource "aws_vpc_peering_connection" "primary_to_secondary" {
  provider    = aws.primary
  vpc_id      = aws_vpc.primary_vpc.id
  peer_vpc_id = aws_vpc.secondary_vpc.id
  peer_region = var.secondary
  auto_accept = false

  tags = {
    Name        = "Primary-to-Secondary-Peering"
    Environment = "Demo"
    Side        = "Requester"
  }
}


# ============================================================
# 12. VPC PEERING CONNECTION - ACCEPTER
# ============================================================
# Accepts the VPC Peering Connection request on the
# Secondary VPC side.
#
# This resource represents the accepter side of the
# peering connection.
#
# vpc_peering_connection_id references the peering request
# created by the Primary VPC.
#
# auto_accept = true automatically accepts the peering
# connection from the Secondary provider.
#
# Both VPCs must have compatible, non-overlapping CIDR ranges
# for VPC peering to work.

resource "aws_vpc_peering_connection_accepter" "secondary_accepter" {
  provider                  = aws.secondary
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary.id
  auto_accept               = true

  tags = {
    Name        = "Secondary-Peering-Accepter"
    Environment = "Demo"
    Side        = "Accepter"
  }
}


# ============================================================
# 13. PRIMARY VPC PEERING ROUTE
# ============================================================
# Adds a route to the Primary route table that directs traffic
# destined for the Secondary VPC through the peering connection.
#
# destination_cidr_block identifies the private IP range
# of the Secondary VPC.
#
# vpc_peering_connection_id identifies the peering connection
# used to reach that destination.
#
# depends_on ensures that the Secondary side has accepted
# the peering connection before this route is created.

resource "aws_route" "primary_to_secondary" {
  provider                  = aws.primary
  route_table_id            = aws_route_table.primary_rt.id
  destination_cidr_block    = var.secondary_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary.id

  depends_on = [aws_vpc_peering_connection_accepter.secondary_accepter]
}


# ============================================================
# 14. SECONDARY VPC PEERING ROUTE
# ============================================================
# Adds the return route to the Secondary route table.
#
# This route directs traffic destined for the Primary VPC
# through the same VPC Peering Connection.
#
# Both route tables need peering routes for communication
# to work in both directions.
#
# Without the return route, traffic may reach the destination
# VPC but responses may not have a valid route back.

resource "aws_route" "secondary_to_primary" {
  provider                  = aws.secondary
  route_table_id            = aws_route_table.secondary_rt.id
  destination_cidr_block    = var.primary_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.primary_to_secondary.id

  depends_on = [aws_vpc_peering_connection_accepter.secondary_accepter]
}


# ============================================================
# 15. PRIMARY VPC SECURITY GROUP
# ============================================================
# Creates a Security Group for the EC2 instance in the
# Primary VPC.
#
# Security Groups act as virtual firewalls that control
# inbound and outbound traffic associated with resources.
#
# INGRESS RULE 1:
# Allows SSH connections on TCP port 22 from any IPv4 address.
#
# INGRESS RULE 2:
# Allows ICMP traffic from the Secondary VPC CIDR.
# This is useful for network connectivity testing using ping.
#
# INGRESS RULE 3:
# Allows TCP traffic across ports 0-65535 from the
# Secondary VPC CIDR.
#
# EGRESS RULE:
# Allows all outbound traffic to any IPv4 destination.
#
# IMPORTANT:
# SSH access from 0.0.0.0/0 is broad and should be restricted
# in a production environment.

resource "aws_security_group" "primary_sg" {
  provider    = aws.primary
  name        = "primary-vpc-sg"
  description = "Security group for Primary VPC instance"
  vpc_id      = aws_vpc.primary_vpc.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP from Secondary VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.secondary_vpc_cidr]
  }

  ingress {
    description = "All traffic from Secondary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.secondary_vpc_cidr]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Primary-VPC-SG"
    Environment = "Demo"
  }
}


# ============================================================
# 16. SECONDARY VPC SECURITY GROUP
# ============================================================
# Creates a Security Group for the EC2 instance in the
# Secondary VPC.
#
# It mirrors the Primary Security Group's general purpose,
# but permits traffic originating from the Primary VPC.
#
# INGRESS RULE 1:
# Allows SSH on TCP port 22 from any IPv4 address.
#
# INGRESS RULE 2:
# Allows ICMP traffic from the Primary VPC.
#
# INGRESS RULE 3:
# Allows TCP traffic across ports 0-65535 from the
# Primary VPC CIDR.
#
# EGRESS RULE:
# Allows all outbound IPv4 traffic.

resource "aws_security_group" "secondary_sg" {
  provider    = aws.secondary
  name        = "secondary-vpc-sg"
  description = "Security group for Secondary VPC instance"
  vpc_id      = aws_vpc.secondary_vpc.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "ICMP from Primary VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.primary_vpc_cidr]
  }

  ingress {
    description = "All traffic from Primary VPC"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = [var.primary_vpc_cidr]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Secondary-VPC-SG"
    Environment = "Demo"
  }
}


# ============================================================
# 17. PRIMARY VPC EC2 INSTANCE
# ============================================================
# Deploys an EC2 instance inside the Primary VPC subnet.
#
# ami references the Ubuntu AMI discovered through the
# Primary AMI data source in data.tf.
#
# instance_type defines the EC2 compute capacity.
#
# subnet_id specifies where the instance will be launched.
#
# vpc_security_group_ids attaches the Primary Security Group.
#
# key_name specifies the EC2 key pair used for SSH access.
#
# user_data executes the startup script defined in local.tf.
# The script installs Apache and creates a simple HTML page.
#
# depends_on ensures the peering connection is accepted
# before the instance is created.

resource "aws_instance" "primary_instance" {
  provider               = aws.primary
  ami                    = data.aws_ami.primary_ami.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.primary_subnet.id
  vpc_security_group_ids = [aws_security_group.primary_sg.id]
  key_name               = var.primary_key_name

  user_data = local.primary_user_data

  tags = {
    Name        = "Primary-VPC-Instance"
    Environment = "Demo"
    Region      = var.primary
  }

  depends_on = [aws_vpc_peering_connection_accepter.secondary_accepter]
}


# ============================================================
# 18. SECONDARY VPC EC2 INSTANCE
# ============================================================
# Deploys the second EC2 instance inside the Secondary VPC.
#
# This instance uses the Ubuntu AMI discovered in the
# Secondary AWS region.
#
# It is associated with the Secondary Security Group
# and uses its own EC2 key pair.
#
# Its user-data script installs Apache and creates a
# webpage identifying it as the Secondary VPC instance.
#
# Together, the two instances provide endpoints for testing
# private communication across the VPC Peering Connection.

resource "aws_instance" "secondary_instance" {
  provider               = aws.secondary
  ami                    = data.aws_ami.secondary_ami.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.secondary_subnet.id
  vpc_security_group_ids = [aws_security_group.secondary_sg.id]
  key_name               = var.secondary_key_name

  user_data = local.secondary_user_data

  tags = {
    Name        = "Secondary-VPC-Instance"
    Environment = "Demo"
    Region      = var.secondary
  }

  depends_on = [aws_vpc_peering_connection_accepter.secondary_accepter]
}
