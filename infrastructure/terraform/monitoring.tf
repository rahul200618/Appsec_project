resource "aws_cloudwatch_log_group" "ems_app" {
  name              = "/aws/ems/application"
  retention_in_days = 7
  tags              = { Name = "ems-application-logs" }
}

resource "aws_sns_topic" "ems_alerts" {
  name = "ems-security-alerts"
  tags = { Name = "ems-security-alerts" }
}
