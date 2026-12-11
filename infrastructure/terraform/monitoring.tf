resource "aws_cloudwatch_log_group" "ems_app" {
  name              = "/aws/ems/application"
  retention_in_days = 365
  kms_key_id        = aws_kms_key.ems.arn
  tags              = { Name = "ems-application-logs" }
}

resource "aws_sns_topic" "ems_alerts" {
  name              = "ems-security-alerts"
  kms_master_key_id = aws_kms_key.ems.arn
  tags              = { Name = "ems-security-alerts" }
}
