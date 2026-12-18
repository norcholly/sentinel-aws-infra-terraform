output "state_bucket_output" {
  value = aws_s3_bucket.project_1_bucket_bootstrap.bucket
}

output "state_dynamodb_output" {
  value = aws_dynamodb_table.project_1_dynamotable_bootstrap.name
}
