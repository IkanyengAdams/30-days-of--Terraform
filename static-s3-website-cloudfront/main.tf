
# ============================================================
# 1. AMAZON S3 BUCKET
# ============================================================
# Creates an S3 bucket that will store the static website files.
# The bucket name is supplied through the bucket_name variable.
#
# This bucket acts as the origin for the CloudFront distribution.
# CloudFront will retrieve website content from this bucket.

resource "aws_s3_bucket" "demobucket" {
  bucket = var.bucket_name
}


# ============================================================
# 2. S3 PUBLIC ACCESS BLOCK
# ============================================================
# Enables all four S3 Block Public Access settings.
#
# WHY?
# We don't want users accessing the S3 bucket directly through
# public URLs. Instead, website content should be delivered
# through CloudFront.
#
# This helps prevent accidental public exposure of S3 objects.

resource "aws_s3_bucket_public_access_block" "block" {
  bucket = aws_s3_bucket.demobucket.id

  # Prevents public ACLs from granting public access.
  block_public_acls = true

  # Prevents public bucket policies from being applied.
  block_public_policy = true

  # Ignores public ACLs that may already exist.
  ignore_public_acls = true

  # Restricts public access through bucket policies.
  restrict_public_buckets = true
}


# ============================================================
# 3. CLOUDFRONT ORIGIN ACCESS CONTROL (OAC)
# ============================================================
# Creates an Origin Access Control for CloudFront.
#
# OAC allows CloudFront to securely access the private S3 bucket
# without making the bucket publicly accessible.
#
# OAC is the recommended approach over the older Origin Access
# Identity (OAI).
#
# Signing behavior "always" means CloudFront signs every request
# sent to the S3 origin.
#
# Signing protocol "sigv4" uses AWS Signature Version 4 to
# authenticate requests.

resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "demo-oac"
  description                       = "OAC for static website"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}


# ============================================================
# 4. S3 BUCKET POLICY
# ============================================================
# Defines who is allowed to access objects inside the S3 bucket.
#
# In this case, we grant CloudFront permission to retrieve
# objects from the bucket.
#
# IMPORTANT:
# The CloudFront service principal is allowed to perform
# s3:GetObject, but only when the request originates from
# our specific CloudFront distribution.
#
# The AWS:SourceArn condition restricts access to this
# particular CloudFront distribution.
#
# depends_on ensures the S3 public access block is created
# before this bucket policy is applied.
#
# jsonencode() converts the Terraform object into valid JSON,
# which is required by the S3 bucket policy argument.

resource "aws_s3_bucket_policy" "allow_cf" {
  bucket = aws_s3_bucket.demobucket.id
  depends_on = [ aws_s3_bucket_public_access_block.block ]

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"

        # Identifies CloudFront as the AWS service
        # that is allowed to access the bucket.
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }

        # Allows CloudFront to retrieve S3 objects.
        Action = "s3:GetObject"

        # Applies permission to all objects in this bucket.
        Resource = "${aws_s3_bucket.demobucket.arn}/*"

        # Restricts access to our specific CloudFront distribution.
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.s3_distribution.arn
          }
        }
      }
    ]
  })
}


# ============================================================
# 5. UPLOAD WEBSITE FILES TO S3
# ============================================================
# Automatically uploads all files found inside the local www
# directory into the S3 bucket.
#
# fileset() identifies files inside the specified directory.
# The **/* pattern recursively includes files in subdirectories.
#
# for_each creates an individual S3 object resource for every
# file discovered by fileset().
#
# each.value represents the relative path of the current file.
#
# key:
# Determines the object's name/path inside the S3 bucket.
#
# source:
# Specifies the actual location of the file on your computer.
#
# etag:
# Uses an MD5 hash of the local file to help Terraform detect
# file changes and determine when an object needs updating.
#
# content_type:
# Sets the correct MIME type based on the file extension.
# This helps browsers interpret HTML, CSS, JavaScript, images,
# and other website files correctly.
#
# lookup() searches the extension-to-MIME-type mapping.
# If the extension is not found, it uses
# application/octet-stream as the default.

resource "aws_s3_object" "object" {
  for_each = fileset("${path.module}/www","**/*")

  bucket = aws_s3_bucket.demobucket.id

  key = each.value

  source = "${path.module}/www/${each.value}"

  etag = filemd5("${path.module}/www/${each.value}")

  content_type = lookup({
    "html" = "text/html",
    "css"  = "text/css",
    "js"   = "application/javascript",
    "json" = "application/json",
    "png"  = "image/png",
    "jpg"  = "image/jpeg",
    "jpeg" = "image/jpeg",
    "gif"  = "image/gif",
    "svg"  = "image/svg+xml",
    "ico"  = "image/x-icon",
    "txt"  = "text/plain"
  }, split(".", each.value)[length(split(".", each.value)) - 1], "application/octet-stream")
}


# ============================================================
# 6. AMAZON CLOUDFRONT DISTRIBUTION
# ============================================================
# Creates a CloudFront distribution to deliver the static
# website content to users through AWS's global edge network.
#
# CloudFront acts as the Content Delivery Network (CDN).
#
# Instead of users accessing S3 directly, CloudFront retrieves
# content from S3 and caches it at edge locations.
#
# This improves website delivery performance and reduces
# repeated requests to the S3 origin.

resource "aws_cloudfront_distribution" "s3_distribution" {

  # ----------------------------------------------------------
  # ORIGIN CONFIGURATION
  # ----------------------------------------------------------
  # Defines the S3 bucket as the origin of the distribution.
  #
  # domain_name:
  # Uses the regional S3 bucket domain name.
  #
  # origin_access_control_id:
  # Connects the distribution to the OAC created earlier.
  #
  # origin_id:
  # Uses a local value to identify this origin.
  #
  # The origin ID is referenced again in the cache behavior.

  origin {
    domain_name              = aws_s3_bucket.demobucket.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
    origin_id                = local.origin_id
  }

  # Enables the CloudFront distribution.
  enabled = true

  # Allows users to access the distribution using IPv6.
  is_ipv6_enabled = true

  # A descriptive comment associated with the distribution.
  comment = "Some comment"

  # Serves index.html when users access the distribution root.
  # Example: https://your-cloudfront-domain/
  default_root_object = "index.html"


  # ----------------------------------------------------------
  # DEFAULT CACHE BEHAVIOR
  # ----------------------------------------------------------
  # Controls how CloudFront handles incoming viewer requests
  # and communicates with the S3 origin.

  default_cache_behavior {

    # Only allows GET and HEAD requests.
    allowed_methods = ["GET", "HEAD"]

    # Specifies which methods CloudFront should cache.
    cached_methods = ["GET", "HEAD"]

    # Connects this behavior to the previously defined origin.
    target_origin_id = local.origin_id

    # Controls which request information is forwarded
    # from viewers to the S3 origin.
    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }

    # Redirects HTTP requests to HTTPS.
    viewer_protocol_policy = "redirect-to-https"

    # Minimum time an object can remain cached (seconds).
    min_ttl = 0

    # Default cache duration: 3600 seconds (1 hour).
    default_ttl = 3600

    # Maximum cache duration: 86400 seconds (24 hours).
    max_ttl = 86400
  }


  # ----------------------------------------------------------
  # CLOUDFRONT PRICE CLASS
  # ----------------------------------------------------------
  # PriceClass_100 uses a limited selection of CloudFront
  # edge locations, primarily covering North America and Europe.
  #
  # This can help control CloudFront delivery costs.

  price_class = "PriceClass_100"


  # ----------------------------------------------------------
  # GEOGRAPHIC RESTRICTIONS
  # ----------------------------------------------------------
  # Controls whether viewers from particular countries
  # can access the distribution.
  #
  # "none" means no geographic restrictions are applied.

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }


  # ----------------------------------------------------------
  # SSL/TLS CERTIFICATE
  # ----------------------------------------------------------
  # Uses the default CloudFront SSL certificate.
  #
  # This allows users to access the distribution using HTTPS
  # through its default CloudFront domain name.
  #
  # A custom domain would require additional certificate
  # configuration.

  viewer_certificate {
    cloudfront_default_certificate = true
  }
}
