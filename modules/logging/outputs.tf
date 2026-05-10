# ---------------------------------------------------------------------------
# Logging module outputs
# ---------------------------------------------------------------------------

output "central_log_bucket_arn" {
  description = "ARN of the centralized logging S3 bucket"
  value       = aws_s3_bucket.central_logs.arn
}

output "cloudtrail_arn" {
  description = "ARN of the organization CloudTrail"
  value       = aws_cloudtrail.org_trail.arn
}

output "config_aggregator_name" {
  description = "Name of the AWS Config organization aggregator"
  value       = aws_config_configuration_aggregator.org.name
}
