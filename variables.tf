variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "instance_type" {
  description = "EC2 instance type for tiers"
  type        = string
  default     = "t3.micro"
}

variable "db_username" {
  description = "RDS database master username"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "RDS database master password"
  type        = string
  sensitive   = true
  default     = "SecurePass123!"  # Change to a secure value
}

# Additional variables for subnets, AZs, etc., will be added in later steps
