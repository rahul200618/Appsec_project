
resource "aws_vpc" "ems" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "ems-vpc" }
}

resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.ems.id
}

resource "aws_kms_key" "ems" {
  description             = "KMS key for EMS logs and S3 encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableIAMRootPermissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchLogs"
        Effect = "Allow"
        Principal = {
          Service = "logs.${data.aws_region.current.region}.amazonaws.com"
        }
        Action = [
          "kms:Encrypt*",
          "kms:Decrypt*",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:Describe*"
        ]
        Resource = "*"
        Condition = {
          ArnEquals = {
            "kms:EncryptionContext:aws:logs:arn" = "arn:aws:logs:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/vpc/ems-flow-logs"
          }
        }
      }
    ]
  })

  tags = { Name = "ems-kms-key" }
}

resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/aws/vpc/ems-flow-logs"
  retention_in_days = 365
  kms_key_id        = aws_kms_key.ems.arn
  tags              = { Name = "ems-vpc-flow-logs" }
}

resource "aws_iam_role" "vpc_flow_logs" {
  name = "ems-vpc-flow-logs-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "vpc-flow-logs.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "vpc_flow_logs" {
  name = "ems-vpc-flow-logs-policy"
  role = aws_iam_role.vpc_flow_logs.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams"
      ]
      Resource = "${aws_cloudwatch_log_group.vpc_flow_logs.arn}:*"
    }]
  })
}

resource "aws_flow_log" "ems" {
  vpc_id               = aws_vpc.ems.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.vpc_flow_logs.arn
  iam_role_arn         = aws_iam_role.vpc_flow_logs.arn
  tags                 = { Name = "ems-vpc-flow-log" }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.ems.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = false
  tags                    = { Name = "ems-public-subnet" }
}

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.ems.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = false
  tags                    = { Name = "ems-private-subnet" }
}

resource "aws_internet_gateway" "ems" {
  vpc_id = aws_vpc.ems.id
  tags   = { Name = "ems-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.ems.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.ems.id
  }
  tags = { Name = "ems-public-route-table" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.ems.id
  tags   = { Name = "ems-private-route-table" }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}
