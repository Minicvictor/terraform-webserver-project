output "instance_id" {
  description = "The ID of the EC2 instance"
  value       = module.ec2_server.instance_id
}

output "public_ip" {
  description = "The public IP address of the EC2 instance"
  value       = module.ec2_server.public_ip
}

output "public_dns" {
  description = "The public DNS name of the EC2 instance"
  value       = module.ec2_server.public_dns
}

output "availability_zone" {
  description = "The availability zone the EC2 instance is running in"
  value       = module.ec2_server.availability_zone
}
