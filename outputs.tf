output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id  # Reference to VPC resource added later
}

output "alb_dns_name" {
  description = "DNS name of the ALB"
  value       = aws_lb.web.dns_name  # Reference to ALB resource added later
}

output "db_endpoint" {
 description = "RDS endpoint"
  value       = aws_db_instance.main.endpoint  # Reference to RDS added later
  sensitive   = true
}
