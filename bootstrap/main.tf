resource "aws_s3_bucket" "project_1_bucket_bootstrap" {
  bucket = "sentinel-project-1-state-20261218"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "project_1_bucket_bootstrap" {
  bucket = aws_s3_bucket.project_1_bucket_bootstrap.id

  versioning_configuration {
    status = "Enabled"
  }
}

# SSE-S3 (AES256) instead of a customer-managed KMS key to stay within the $5/month lab budget.
# Switch to a KMS CMK in production if key access must be audited separately.
# trivy:ignore:AVD-AWS-0132
resource "aws_s3_bucket_server_side_encryption_configuration" "project_1_bucket_bootstrap" {
  bucket = aws_s3_bucket.project_1_bucket_bootstrap.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "project_1_bucket_bootstrap" {
  bucket = aws_s3_bucket.project_1_bucket_bootstrap.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_dynamodb_table" "project_1_dynamotable_bootstrap" {
  name         = "sentinel-tf-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
