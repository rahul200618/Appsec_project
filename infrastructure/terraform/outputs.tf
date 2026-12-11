output "vpc_id" {
  value = aws_vpc.ems.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "instance_id" {
  value = aws_instance.ems.id
}

output "security_group_id" {
  value = aws_security_group.ems_web.id
}

output "storage_bucket" {
  value = aws_s3_bucket.ems_documents.id
}
