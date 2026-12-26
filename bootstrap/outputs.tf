output "state_bucket_output" {
  description = "Name of the S3 bucket that stores Terraform remote state."
  value       = aws_s3_bucket.project_1_bucket_bootstrap.bucket
}

output "state_dynamodb_output" {
  description = "Name of the DynamoDB table used for Terraform state locking."
  value       = aws_dynamodb_table.project_1_dynamotable_bootstrap.name
}
