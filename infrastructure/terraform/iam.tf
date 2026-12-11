resource "aws_iam_role" "ems" {
  name = "ems-application-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_instance_profile" "ems" {
  name = "ems-application-profile"
  role = aws_iam_role.ems.name
}

resource "aws_iam_role_policy" "ems" {
  name = "ems-s3-documents-policy"
  role = aws_iam_role.ems.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject"
      ]
      Resource = "${aws_s3_bucket.ems_documents.arn}/*"
    }]
  })
}
