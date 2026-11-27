# AWS Static Website Hosting with Amazon S3, CloudFront & Terraform

![Architecture](static-s3-website-cloudfront/images/architecture.png)

## Project Overview

This project demonstrates how to deploy and host a static website on AWS using **Terraform (Infrastructure as Code)**.

The architecture uses Amazon S3 to store website files and Amazon CloudFront as a Content Delivery Network (CDN) to distribute website content securely and efficiently.

The S3 bucket is configured to remain private, while CloudFront uses Origin Access Control (OAC) to securely retrieve website content from the bucket.

The infrastructure is provisioned and managed using Terraform, making the deployment repeatable and easier to maintain.

This project also explores AWS security best practices, remote Terraform state management, and automated website file uploads.

## Architecture

### Current Implementation

The current architecture consists of:

- **Amazon S3:** Stores the static website files (HTML, CSS, JavaScript and images).
- **Amazon CloudFront:** Distributes website content through its global edge network.
- **Origin Access Control (OAC):** Allows CloudFront to securely access the private S3 bucket.
- **S3 Bucket Policy:** Grants the CloudFront distribution permission to retrieve objects from the bucket.
- **S3 Block Public Access:** Prevents direct public access to the bucket.
- **Default CloudFront SSL/TLS Certificate:** Provides HTTPS access through the default CloudFront distribution domain.

### Architecture Diagram

```mermaid
flowchart LR
    U[Website Visitors] --> CF[CloudFront Distribution]

    CF --> EDGE[CloudFront Edge Locations]

    CF --> OAC[Origin Access Control]

    OAC --> S3[Private S3 Bucket]

    BP[S3 Bucket Policy] -.-> S3

    FILES[HTML / CSS / JavaScript / Images] --> S3
```

### Future Architecture Enhancements

The following services are planned additions to make the architecture more complete:

- **Amazon Route 53:** DNS management and routing of a custom domain to the CloudFront distribution.
- **AWS Certificate Manager (ACM):** Provisioning and management of a custom SSL/TLS certificate for HTTPS access through the custom domain.

These services are not yet implemented in the current deployment.

## AWS Services Used

| AWS Service | Purpose |
|---|---|
| Amazon S3 | Stores static website files |
| Amazon CloudFront | Content delivery and caching |
| CloudFront OAC | Secure access to the private S3 origin |
| S3 Bucket Policy | Controls CloudFront access to S3 objects |
| AWS Certificate Manager (Planned) | Custom SSL/TLS certificate |
| Amazon Route 53 (Planned) | Custom domain and DNS management |

## Security Implementation

Security is an important consideration in this architecture.

The following measures have been implemented:

**1. Private S3 Bucket**

The S3 bucket is not publicly accessible. All four S3 Block Public Access settings are enabled to prevent accidental public exposure.

**2. Origin Access Control (OAC)**

CloudFront uses OAC to authenticate requests sent to the S3 origin using AWS Signature Version 4 (SigV4).

This allows CloudFront to retrieve website files without requiring the S3 bucket to be publicly accessible.

**3. S3 Bucket Policy**

A bucket policy grants the CloudFront service principal permission to perform `s3:GetObject`.

The policy includes an `AWS:SourceArn` condition that restricts access to the specific CloudFront distribution associated with the project.

**4. HTTPS Enforcement**

The CloudFront distribution uses the `redirect-to-https` viewer protocol policy, redirecting HTTP viewer requests to HTTPS.

The current deployment uses the default CloudFront certificate rather than a custom ACM certificate.

## Terraform Implementation

Terraform is used to provision and manage the AWS infrastructure.

### Key Terraform Concepts Used

| Terraform Feature | Purpose |
|---|---|
| Variables | Makes the S3 bucket name configurable |
| Resource references | Connects AWS resources and establishes dependencies |
| `jsonencode()` | Converts Terraform objects into JSON for the S3 bucket policy |
| `fileset()` | Discovers website files in the local directory |
| `for_each` | Creates an S3 object resource for each website file |
| `filemd5()` | Helps Terraform detect changes to local files |
| `lookup()` | Determines the appropriate MIME content type |
| Remote Backend | Stores Terraform state remotely in Amazon S3 |
| State Locking | Helps prevent concurrent Terraform state modifications |

### Website File Uploads

The project uses Terraform's `fileset()` function to discover files inside the `www` directory.

Using `for_each`, Terraform automatically creates individual S3 object resources for the discovered files.

This eliminates the need to define a separate Terraform resource for every website file.

The configuration also determines the appropriate content type based on the file extension.

## Terraform Remote State Management

Terraform state is configured to use an Amazon S3 backend.

The state file is stored remotely rather than relying solely on local storage.

The backend configuration includes:

- S3 bucket for remote state storage.
- State file key: `dev/terraform.tfstate`.
- AWS region: `us-east-1`.
- Encryption enabled.
- Native S3 state locking using `use_lockfile = true`.

Remote state management helps maintain infrastructure state and supports safer collaboration.

**Note:** The backend S3 bucket must already exist before Terraform initializes the backend.

## Project Structure

```text
.
├── main.tf
├── variables.tf
├── backend.tf
└── www/
    ├── index.html
    ├── style.css
    ├── script.js
    └── images/
```

The `www` directory contains the static website files that Terraform uploads to Amazon S3.

## Deployment Instructions

### Prerequisites

Before deploying this project, ensure you have:

- An AWS account.
- AWS CLI installed and configured.
- Terraform installed.
- Appropriate AWS IAM permissions.
- An existing S3 bucket configured for the Terraform remote backend.
- Static website files inside the `www` directory.

### 1. Clone the Repository

```bash
git clone <your-repository-url>
```

Navigate into the project directory:

```bash
cd <project-directory>
```

### 2. Initialize Terraform

```bash
terraform init
```

This initializes the Terraform working directory and configures the remote S3 backend.

### 3. Review the Execution Plan

```bash
terraform plan
```

Review the proposed infrastructure changes before deployment.

### 4. Deploy the Infrastructure

```bash
terraform apply
```

Review and approve the deployment when prompted.

Terraform will provision the required AWS resources and upload the website files.

### 5. Access the Website

Once the CloudFront distribution has finished deploying, access the website using its default CloudFront domain name.

The CloudFront distribution can take some time to deploy globally.

### 6. Destroy the Infrastructure

When the project is no longer needed, remove the deployed infrastructure to avoid unnecessary AWS charges.

```bash
terraform destroy
```

Review the resources Terraform proposes to remove before confirming.

**Important:** The Terraform backend bucket and state file are separate from the infrastructure managed by this configuration. Do not assume that destroying this project removes the remote backend.

## Future Improvements

The following enhancements are planned for a future iteration of this project.

### 1. Amazon Route 53 – Custom Domain Integration

Currently, the website is accessed through the default CloudFront distribution domain.

The planned enhancement is to integrate Amazon Route 53 to manage a custom domain and route traffic to the CloudFront distribution.

This will allow visitors to access the website using a more recognizable domain name.

### 2. AWS Certificate Manager – Custom SSL/TLS Certificate

The current implementation uses the default CloudFront certificate.

In a future iteration, AWS Certificate Manager (ACM) will be integrated to provision a custom SSL/TLS certificate.

This will allow the website to use HTTPS with its own custom domain.

For CloudFront distributions, the ACM certificate must be requested or imported in the `us-east-1` region.

### 3. Future Architecture

The intended architecture will eventually follow this flow:

```mermaid
flowchart LR
    U[Website Visitors] --> R53[Amazon Route 53]
    R53 --> CF[CloudFront Distribution]
    ACM[AWS Certificate Manager] -. HTTPS Certificate .-> CF
    CF --> OAC[Origin Access Control]
    OAC --> S3[Private S3 Bucket]
    BP[S3 Bucket Policy] -. Access Permission .-> S3
```

## Cost Considerations

This project was designed as a learning and portfolio project, with cost awareness in mind.

AWS services are generally billed according to usage, and deploying resources can introduce charges even for relatively small projects.

The following considerations apply:

| Service | Cost considerations |
|---|---|
| Amazon S3 | Storage, requests and data transfer may incur charges |
| CloudFront | Data transfer and HTTP/HTTPS requests may incur charges |
| Route 53 | Hosted zones and DNS queries may incur charges |
| AWS Certificate Manager | Standard public certificates used with CloudFront are provided at no additional certificate charge |

**Planned additions and their potential costs:**

- Route 53 currently charges $0.50 per hosted zone per month for the first 25 hosted zones, with additional DNS query charges depending on usage.
- A domain name may also require a separate annual registration or renewal fee.
- Standard, non-exportable public ACM certificates used with CloudFront are free. However, the AWS resources associated with the deployment may still incur charges.

These figures are based on AWS's published pricing and may change. Actual costs depend on configuration and usage.

Before implementing the additional services, AWS Pricing Calculator should be used to estimate the expected costs.

## Lessons Learned

Through this project, I explored and gained practical experience with:

- Infrastructure as Code using Terraform.
- Hosting static websites using Amazon S3.
- Configuring CloudFront distributions.
- Securing private S3 buckets using Origin Access Control.
- Implementing resource-based permissions using S3 bucket policies.
- Automating file uploads using Terraform `for_each` and `fileset()`.
- Configuring HTTPS for CloudFront distributions.
- Managing Terraform state remotely using Amazon S3.
- Understanding AWS architecture, security and cost considerations.

## Project Status

**Current status:** Core infrastructure implemented.

**Future enhancements:** Route 53 custom domain integration and AWS Certificate Manager custom certificate integration.

This project will be extended as I continue exploring AWS architecture, security and Infrastructure as Code.

---

**Author:** Ikanyeng Adams

**Focus:** AWS Cloud Engineering | Solutions Architecture | Terraform | Infrastructure as Code

**Disclaimer:** This project is intended for educational and portfolio purposes. Always review AWS resource configurations, security permissions and pricing before deploying infrastructure in a production environment.