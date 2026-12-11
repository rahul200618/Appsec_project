resource "aws_instance" "ems" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.ems_web.id]
  iam_instance_profile        = aws_iam_instance_profile.ems.name
  ebs_optimized               = true
  associate_public_ip_address = false
  monitoring                  = true

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = { Name = "ems-server" }
}
