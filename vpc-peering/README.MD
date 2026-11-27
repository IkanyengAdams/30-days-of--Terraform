# AWS Multi-Region VPC Peering with Terraform

![Architecture](architecture/images/architecture.png)

## Project Overview

This project demonstrates how to establish private network connectivity between two Amazon Virtual Private Clouds (VPCs) deployed in different AWS Regions using Terraform.

The Primary VPC is deployed in **US East (N. Virginia) — `us-east-1`**, and the Secondary VPC is deployed in **US West (Oregon) — `us-west-2`**. An inter-region VPC Peering Connection links the two networks.

Each VPC contains a subnet, an Internet Gateway, a route table, a Security Group and an EC2 instance. The EC2 instances run Ubuntu 24.04 LTS and use EC2 user data to install and start Apache, creating a simple web page that identifies the instance and displays its private IP address.

The infrastructure is provisioned and managed using Terraform.

### Architecture components

| Component | Primary VPC (`us-east-1`) | Secondary VPC (`us-west-2`) |
|---|---|---|
| VPC CIDR | `10.0.0.0/16` | `10.1.0.0/16` |
| Subnet | Created in the VPC | Created in the VPC |
| Internet Gateway | Attached | Attached |
| Route table | Internet and peering routes | Internet and peering routes |
| Security Group | Allows configured SSH and traffic from Secondary CIDR | Allows configured SSH and traffic from Primary CIDR |
| EC2 instance | Ubuntu 24.04 LTS with Apache | Ubuntu 24.04 LTS with Apache |

**Note:** The diagram is a simplified logical view. It does not show every supporting resource, such as route tables, route table associations, Internet Gateways, Security Groups, Availability Zones or AMI lookups.

## How the Architecture Works

1. Terraform creates the Primary VPC in `us-east-1` and the Secondary VPC in `us-west-2`.
2. A subnet and Internet Gateway are created in each VPC.
3. Each subnet is associated with its VPC's route table.
4. The Primary VPC initiates a VPC Peering Connection request.
5. The Secondary VPC accepts the peering request.
6. A route is added to each VPC route table for the other VPC's CIDR range. These routes direct inter-VPC traffic through the peering connection.
7. A Security Group is attached to each EC2 instance to control inbound and outbound traffic.
8. Two EC2 instances are launched. Their user-data scripts install Apache and create simple web pages.

VPC peering provides private IP connectivity between the two VPCs. It does not automatically configure routing or permit traffic through Security Groups; the required routes and security rules must also be in place.

## AWS Services Used

- **Amazon VPC:** Provides isolated virtual networks in two AWS Regions.
- **Amazon EC2:** Hosts one Ubuntu web-server instance in each VPC.
- **VPC Peering:** Connects the Primary and Secondary VPCs privately across Regions.
- **Internet Gateway:** Provides an internet gateway attachment for each VPC.
- **Amazon VPC Route Tables:** Direct internet-bound traffic to the Internet Gateway and inter-VPC traffic through the peering connection.
- **Security Groups:** Control traffic to and from the EC2 instances.
- **Amazon Machine Images (AMIs):** Supply the Ubuntu 24.04 LTS operating system images.
- **Terraform:** Defines and provisions the infrastructure as code.

## Terraform Concepts Demonstrated

- **Aliased AWS providers:** `aws.primary` and `aws.secondary` allow Terraform to manage resources in two AWS Regions from one configuration.
- **Input variables:** Configure regions, CIDR ranges, instance type and EC2 key-pair names.
- **Data sources:** Discover available Availability Zones and matching Ubuntu AMIs in each Region.
- **Local values:** Keep the EC2 user-data scripts in reusable named values.
- **Resource references:** Connect resources, such as subnets to VPCs and routes to route tables.
- **Explicit dependencies:** `depends_on` ensures selected resources wait for the peering accepter.
- **User data:** Runs startup commands when each EC2 instance launches.

## Repository Structure

```text
.
├── main.tf
├── provider.tf
├── variables.tf
├── data.tf
├── local.tf
├── outputs.tf
├── backend.tf
└── images/
    └── architecture.png
```

The file list above describes the expected project layout. Keep only files that are actually present in your repository.

## Prerequisites

Before deploying, make sure you have:

- An AWS account.
- Terraform installed.
- AWS CLI installed and configured, or another supported AWS credential method.
- Permissions to create VPC, subnet, Internet Gateway, route table, VPC peering, Security Group and EC2 resources in both Regions.
- EC2 key pairs created in the relevant Regions if you intend to connect to the instances using SSH.
- A configured Terraform backend, if the project uses remote state.

## Deployment

Run these commands from the Terraform project directory.

### 1. Initialize Terraform

```bash
terraform init
```

This initializes the working directory, downloads the required provider and configures the backend if one is defined.

### 2. Review the execution plan

```bash
terraform plan
```

Review the proposed resources and changes before deployment.

### 3. Deploy the infrastructure

```bash
terraform apply
```

Review the plan and confirm when prompted.

### 4. Verify the deployment

In the AWS Console, check both Regions:

- Confirm that both VPCs and their subnets exist.
- Confirm that the VPC Peering Connection is active.
- Check that each route table contains a route to the other VPC's CIDR through the peering connection.
- Confirm that both EC2 instances are running and that their user-data scripts completed.

For a connectivity test, connect to one instance and test the **private IP address** of the other instance. For example, ICMP testing requires the relevant ICMP Security Group rule to permit the traffic. A successful ping also depends on the instance operating system and host firewall.

### 5. Clean up

When finished, remove the resources created for the project:

```bash
terraform destroy
```

Review the resources Terraform proposes to destroy before confirming. Resources managed outside this Terraform configuration, including separately created EC2 key pairs or a remote-state backend bucket, are not necessarily removed by this command.

## Security Considerations

This is a learning and demonstration project. Review these settings before using a similar design in a production environment.

### SSH access

The current Security Groups allow inbound SSH on TCP port 22 from `0.0.0.0/0`. This exposes the SSH port to connection attempts from any IPv4 address. Restrict SSH to trusted source IP ranges or consider AWS Systems Manager Session Manager.

### Broad TCP ingress

Each Security Group permits TCP traffic across ports `0–65535` from the other VPC's CIDR range. This is broad access. In a production environment, allow only the application ports and sources that are required.

### Public subnet configuration

The configuration associates each subnet with a route table that has a default route to an Internet Gateway, and enables automatic public IPv4 assignment. These settings provide a path for internet connectivity; Security Groups and other controls still determine which traffic is allowed.

### VPC peering limitations

VPC peering is not transitive. A VPC cannot use one peering connection to reach another VPC through a peer. The two VPC CIDR ranges must not overlap.

## Configuration Notes

The supplied `variables.tf` defines `primary_subnet_cidr` and `secondary_subnet_cidr`, but the supplied `main.tf` subnet resources currently use `primary_vpc_cidr` and `secondary_vpc_cidr` for their subnet `cidr_block` values. Therefore, the subnet-specific variables are currently defined but not referenced by those resources. This README documents the code as supplied and does not silently change that configuration.

The `primary_key_name` and `secondary_key_name` variables default to empty strings. Set them to the names of existing EC2 key pairs in their respective Regions if SSH key-pair access is required.

## Cost Considerations

Running this architecture can incur AWS charges. Potential cost areas include:

- EC2 instance runtime and associated EBS storage in both Regions.
- Public IPv4 address charges where applicable.
- Data transfer, including applicable inter-Region VPC peering data transfer.
- Other usage associated with the deployed resources.

An Internet Gateway and VPC peering connection do not have a simple per-hour attachment charge in the same way as running EC2 instances, but data transfer and other associated services can still incur charges. Check current AWS pricing for the selected Regions and resource configuration before deployment.

For a learning project, destroy the resources when they are no longer needed and verify in the AWS Billing and Cost Management console that no billable resources remain.

## Learning Outcomes

This project provides practical experience with:

- Designing VPC networks across multiple AWS Regions.
- Configuring aliased Terraform AWS providers.
- Establishing and accepting an inter-region VPC Peering Connection.
- Configuring route tables for two-way private network communication.
- Understanding the relationship between routing and Security Groups.
- Launching EC2 instances with region-specific Ubuntu AMIs.
- Automating instance setup with EC2 user data.
- Managing AWS infrastructure using Terraform.

## Project Status

**Implemented:** Two VPCs in separate AWS Regions, subnets, Internet Gateways, route tables, route table associations, VPC peering, peering routes, Security Groups and EC2 instances running Apache.

**Potential future improvements:** Restrict SSH ingress, narrow TCP access to required ports, use Systems Manager Session Manager, and refine subnet CIDR configuration.

---

**Author:** Ikanyeng Adams  
**Focus:** AWS Cloud Engineering | Networking | Terraform | Infrastructure as Code

*This project is intended for educational and portfolio purposes. Always review network exposure, IAM permissions and AWS costs before deploying infrastructure.*


# We need to check the connectivity of the VPC peering, we checked using the EC2 instance machines via ping (ip address) & curl