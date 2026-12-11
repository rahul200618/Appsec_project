resource "aws_security_group" "ems_web" {
  name        = "ems-web-security-group"
  description = "Hardened EMS application security group"
  vpc_id      = aws_vpc.ems.id

  ingress {
    description = "HTTPS access from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.ems.cidr_block]
  }

  ingress {
    description = "SSH access (restrict or remove public access)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound HTTPS access for MongoDB Atlas and package updates"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
