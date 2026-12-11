resource "aws_s3_bucket" "ems_documents" {
  bucket = var.bucket_name
  tags   = { Name = "ems-documents" }
}

resource "aws_s3_bucket_versioning" "ems_documents" {
  bucket = aws_s3_bucket.ems_documents.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "ems_documents" {
  bucket = aws_s3_bucket.ems_documents.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.ems.arn
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "ems_documents" {
  bucket = aws_s3_bucket.ems_documents.id

  depends_on = [aws_s3_bucket_versioning.ems_documents]

  rule {
    id     = "ems-documents-lifecycle"
    status = "Enabled"

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}

resource "aws_sns_topic" "s3_events" {
  name              = "ems-s3-events"
  kms_master_key_id = aws_kms_key.ems.arn
}

resource "aws_sns_topic_policy" "s3_events" {
  arn = aws_sns_topic.s3_events.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowS3Publish"
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sns:Publish"
      Resource  = aws_sns_topic.s3_events.arn
      Condition = {
        ArnLike = {
          "aws:SourceArn" = [
            aws_s3_bucket.ems_documents.arn,
            aws_s3_bucket.ems_logs.arn,
          ]
        }
      }
    }]
  })
}

resource "aws_s3_bucket_notification" "ems_documents" {
  bucket = aws_s3_bucket.ems_documents.id

  topic {
    topic_arn = aws_sns_topic.s3_events.arn
    events    = ["s3:ObjectCreated:*", "s3:ObjectRemoved:*"]
  }

  depends_on = [aws_sns_topic_policy.s3_events]
}

resource "aws_s3_bucket" "ems_logs" {
  bucket = "${var.bucket_name}-logs"
  tags   = { Name = "ems-documents-logs" }
}

resource "aws_s3_bucket_public_access_block" "ems_logs" {
  bucket                  = aws_s3_bucket.ems_logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "ems_logs" {
  bucket = aws_s3_bucket.ems_logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "ems_logs" {
  bucket = aws_s3_bucket.ems_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.ems.arn
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "ems_logs" {
  bucket = aws_s3_bucket.ems_logs.id

  depends_on = [aws_s3_bucket_versioning.ems_logs]

  rule {
    id     = "ems-logs-lifecycle"
    status = "Enabled"

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    expiration {
      days = 365
    }
  }
}

resource "aws_s3_bucket_logging" "ems_documents" {
  bucket        = aws_s3_bucket.ems_documents.id
  target_bucket = aws_s3_bucket.ems_logs.id
  target_prefix = "ems-documents/"
}

resource "aws_s3_bucket_notification" "ems_logs" {
  bucket = aws_s3_bucket.ems_logs.id

  topic {
    topic_arn = aws_sns_topic.s3_events.arn
    events    = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_sns_topic_policy.s3_events]
}

resource "aws_kms_key" "ems_dr" {
  provider                = aws.dr
  description             = "KMS key for EMS DR S3 replication"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "EnableIAMRootPermissions"
      Effect = "Allow"
      Principal = {
        AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      }
      Action   = "kms:*"
      Resource = "*"
    }]
  })

  tags = { Name = "ems-dr-kms-key" }
}

resource "aws_s3_bucket" "ems_dr" {
  provider = aws.dr
  bucket   = "${var.bucket_name}-dr"
  tags     = { Name = "ems-documents-dr" }
}

resource "aws_s3_bucket_public_access_block" "ems_dr" {
  provider                = aws.dr
  bucket                  = aws_s3_bucket.ems_dr.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "ems_dr" {
  provider = aws.dr
  bucket   = aws_s3_bucket.ems_dr.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "ems_dr" {
  provider = aws.dr
  bucket   = aws_s3_bucket.ems_dr.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.ems_dr.arn
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "ems_dr" {
  provider   = aws.dr
  bucket     = aws_s3_bucket.ems_dr.id
  depends_on = [aws_s3_bucket_versioning.ems_dr]

  rule {
    id     = "ems-dr-lifecycle"
    status = "Enabled"

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}

resource "aws_s3_bucket_logging" "ems_dr" {
  provider      = aws.dr
  bucket        = aws_s3_bucket.ems_dr.id
  target_bucket = aws_s3_bucket.ems_dr.id
  target_prefix = "access-logs/"
}

resource "aws_sns_topic" "s3_events_dr" {
  provider          = aws.dr
  name              = "ems-s3-events-dr"
  kms_master_key_id = aws_kms_key.ems_dr.arn
}

resource "aws_sns_topic_policy" "s3_events_dr" {
  provider = aws.dr
  arn      = aws_sns_topic.s3_events_dr.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowS3Publish"
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sns:Publish"
      Resource  = aws_sns_topic.s3_events_dr.arn
      Condition = {
        ArnLike = {
          "aws:SourceArn" = aws_s3_bucket.ems_dr.arn
        }
      }
    }]
  })
}

resource "aws_s3_bucket_notification" "ems_dr" {
  provider = aws.dr
  bucket   = aws_s3_bucket.ems_dr.id

  topic {
    topic_arn = aws_sns_topic.s3_events_dr.arn
    events    = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_sns_topic_policy.s3_events_dr]
}

resource "aws_iam_role" "s3_replication" {
  name = "ems-s3-replication-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "s3_replication" {
  name = "ems-s3-replication-policy"
  role = aws_iam_role.s3_replication.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetReplicationConfiguration",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.ems_documents.arn,
          aws_s3_bucket.ems_logs.arn,
          aws_s3_bucket.ems_dr.arn
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObjectVersionForReplication",
          "s3:GetObjectVersionAcl",
          "s3:GetObjectVersionTagging"
        ]
        Resource = [
          "${aws_s3_bucket.ems_documents.arn}/*",
          "${aws_s3_bucket.ems_logs.arn}/*",
          "${aws_s3_bucket.ems_dr.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags"
        ]
        Resource = [
          "${aws_s3_bucket.ems_dr.arn}/*",
          "${aws_s3_bucket.ems_documents.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_s3_bucket_replication_configuration" "ems_documents" {
  bucket     = aws_s3_bucket.ems_documents.id
  role       = aws_iam_role.s3_replication.arn
  depends_on = [aws_s3_bucket_versioning.ems_documents]

  rule {
    id     = "replicate-documents-to-dr"
    status = "Enabled"

    destination {
      bucket        = aws_s3_bucket.ems_dr.arn
      storage_class = "STANDARD_IA"
    }
  }
}

resource "aws_s3_bucket_replication_configuration" "ems_logs" {
  bucket     = aws_s3_bucket.ems_logs.id
  role       = aws_iam_role.s3_replication.arn
  depends_on = [aws_s3_bucket_versioning.ems_logs]

  rule {
    id     = "replicate-logs-to-dr"
    status = "Enabled"

    destination {
      bucket        = aws_s3_bucket.ems_dr.arn
      storage_class = "STANDARD_IA"
    }
  }
}

resource "aws_s3_bucket_replication_configuration" "ems_dr" {
  provider   = aws.dr
  bucket     = aws_s3_bucket.ems_dr.id
  role       = aws_iam_role.s3_replication.arn
  depends_on = [aws_s3_bucket_versioning.ems_dr]

  rule {
    id     = "replicate-dr-to-primary"
    status = "Enabled"

    destination {
      bucket        = aws_s3_bucket.ems_documents.arn
      storage_class = "STANDARD_IA"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "ems" {
  bucket                  = aws_s3_bucket.ems_documents.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = false
}
