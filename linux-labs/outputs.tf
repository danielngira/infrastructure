output "public_ip" {
  description = "Public IPv4 address of the EC2 instance"
  value       = module.ec2_instance.public_ip
}

output "private_ip" {
  description = "Private IPv4 address of the EC2 instance"
  value       = module.ec2_instance.private_ip
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = module.ec2_instance.id
}
