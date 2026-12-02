# AWS IAM User and Group Management with Terraform

![Architecture](images/architecture.png)

## Project Overview

This project demonstrates the automation of AWS Identity and Access Management (IAM) using Terraform and Infrastructure as Code (IaC).

The solution provisions and manages multiple IAM users, creates organisational groups, and automatically assigns users to the appropriate groups based on their department and job title.

User information is maintained in an external CSV file, allowing Terraform to dynamically provision IAM resources without manually defining each user.

The primary objective is to demonstrate how infrastructure automation can simplify user administration, improve consistency, and support scalable identity management within an AWS environment.

## Project Objectives

- Automate the creation of multiple AWS IAM users using Terraform.
- Use CSV files as an external source of user information.
- Dynamically provision resources using Terraform's `for_each` meta-argument.
- Generate IAM usernames using user information.
- Apply resource tags for user identification and organisational classification.
- Create IAM groups for Education, Managers, and Engineers.
- Automatically assign users to groups based on department and job-title attributes.
- Configure IAM login profiles with mandatory password resets on first login.
- Retrieve AWS account identity information using Terraform data sources.

## Architecture and Implementation

The project uses a data-driven infrastructure provisioning approach.

**1. User Data Management**

Employee information is maintained in a CSV file containing first names, last names, departments, and job titles. Terraform reads and processes this information using local values and CSV decoding.

**2. IAM User Provisioning**

Terraform dynamically creates IAM users from the CSV records. Usernames are generated using the first initial and last name, while tags are applied to identify each user's display name, department, and job title.

**3. Login Profile Management**

IAM login profiles are provisioned for the created users, with password resets required upon their first login.

**4. IAM Group Management**

Three IAM groups are created to organise users according to their organisational responsibilities:

- Education
- Managers
- Engineers

**5. Dynamic Group Membership**

Terraform uses conditional filtering to automatically assign users to groups.

- Education users are identified through their department.
- Managers are identified through job titles containing Manager or CEO.
- Engineers are identified through their department.

This approach reduces manual group administration and allows membership to adapt when employee information changes.

**6. AWS Account Identity**

Terraform retrieves the AWS account identity associated with the configured credentials, demonstrating the use of AWS data sources.

## AWS Services and Technologies

| Technology | Purpose |
|---|---|
| AWS IAM | Identity and access management |
| Terraform | Infrastructure provisioning and automation |
| AWS Provider | Integration between Terraform and AWS |
| CSV | External user data management |
| HCL | Infrastructure configuration language |
| AWS CLI | AWS account configuration and verification |

## Key Terraform Concepts

This project demonstrates practical experience with:

- Infrastructure as Code (IaC).
- Terraform providers and data sources.
- Local values and external data processing.
- `for_each` for dynamic resource creation.
- `for` expressions and conditional filtering.
- Resource dependencies and relationships.
- Resource tagging and organisation.
- Terraform outputs and sensitive output handling.
- Infrastructure validation, planning, deployment, and destruction.

## Security Considerations

IAM is a critical component of AWS security. Although this project focuses on user provisioning and group organisation, additional controls are necessary for production environments.

Recommended security practices include:

- Following the principle of least privilege.
- Attaching only the permissions required by each IAM group.
- Enforcing multi-factor authentication (MFA).
- Protecting generated credentials and sensitive Terraform state.
- Avoiding the storage of AWS credentials or passwords in public repositories.
- Reviewing user accounts, permissions, and group memberships regularly.

**Note:** Creating IAM groups and assigning users does not automatically grant AWS permissions. IAM policies must be attached separately to define the actions each group can perform.

## Project Deployment

The infrastructure lifecycle is managed through Terraform.

The deployment process includes:

1. Initialising the Terraform working directory.
2. Formatting and validating the configuration.
3. Reviewing the proposed infrastructure changes.
4. Applying the configuration to provision AWS resources.
5. Verifying the created IAM users, groups, and memberships.
6. Destroying the infrastructure when testing is complete.

## Potential Future Improvements

- Implement IAM group-specific permission policies.
- Introduce employee IDs or unique identifiers for more reliable user management.
- Integrate remote Terraform state management with Amazon S3.
- Implement state locking and encryption.
- Improve credential management and introduce stronger security controls.
- Extend the solution to support additional departments and organisational structures.

## Skills Demonstrated

This project highlights practical skills in AWS identity management, Terraform automation, infrastructure provisioning, data-driven configuration, and cloud resource organisation.

It demonstrates how repetitive administrative tasks can be automated through Infrastructure as Code, creating a more consistent and maintainable approach to managing AWS environments.

---

**Author:** Ikanyeng Adams

**Technical Focus:** AWS | Terraform | IAM | Infrastructure as Code | Cloud Engineering | Solutions Architecture
