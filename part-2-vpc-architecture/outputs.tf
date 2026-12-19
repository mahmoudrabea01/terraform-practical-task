output "frontend_public_ip" {
  description = "Public IP of the frontend EC2 instance"
  value       = module.vpc_stack.frontend_public_ip
}

output "backend_private_ip" {
  description = "Private IP of the backend EC2 instance"
  value       = module.vpc_stack.backend_private_ip
}

output "database_private_ip" {
  description = "Private IP of the database EC2 instance"
  value       = module.vpc_stack.database_private_ip
}

output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc_stack.vpc_id
}