
# ============================================================
# TERRAFORM REMOTE BACKEND CONFIGURATION
# ============================================================
# Configures Amazon S3 as the remote storage location
# for Terraform state.
#
# Instead of keeping terraform.tfstate only on your local
# machine, Terraform stores the state file in an S3 bucket.
#
# This is useful for collaboration, state persistence,
# and maintaining infrastructure state remotely.

terraform {
  backend "s3" {

    # Existing S3 bucket used to store Terraform state.
    bucket = "techtutorialswithika-bucket-12345"

    # Location/path of the Terraform state file inside the bucket.
    key = "dev/terraform.tfstate"

    # AWS region where the backend S3 bucket exists.
    region = "us-east-1"

    # Enables native S3 state locking using a .tflock file.
    # Helps prevent multiple Terraform operations from
    # modifying the same state simultaneously.
    use_lockfile = true

    # Encrypts the Terraform state file at rest in S3.
    encrypt = true
  }
}

# Your supplied backend.tf snippet also contains:
# default = "dev-demo-bucket-909098"
#
# This appears to be the default value intended for
# the bucket_name variable, rather than backend configuration.
# I have left it untouched, as requested.
