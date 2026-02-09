variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
  
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Environment must be production, staging, or development."
  }
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "cloudsprint"
}

# VPC Configuration
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Number of availability zones to use"
  type        = number
  default     = 3
  
  validation {
    condition     = var.availability_zones >= 2 && var.availability_zones <= 3
    error_message = "Must use 2 or 3 availability zones."
  }
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use single NAT Gateway for all private subnets (cost optimization)"
  type        = bool
  default     = true
  
  depends_on = [var.enable_nat_gateway]
}

# EC2 / Auto Scaling Configuration
variable "instance_type" {
  description = "EC2 instance type (t3.small keeps costs low for internship)"
  type        = string
  default     = "t3.small"
  
  validation {
    condition     = can(regex("^t[34]\\.(micro|small|medium)$", var.instance_type))
    error_message = "Instance type must be t3 or t4g (micro, small, or medium)."
  }
}

variable "min_size" {
  description = "Minimum EC2 instances (1 for learning, 2 for testing under load)"
  type        = number
  default     = 1
  
  validation {
    condition     = var.min_size >= 1 && var.min_size <= 3
    error_message = "Min size must be between 1 and 3 for internship project."
  }
}

variable "max_size" {
  description = "Maximum EC2 instances (cap at 3 to prevent cost overruns)"
  type        = number
  default     = 3
  
  validation {
    condition     = var.max_size >= var.min_size && var.max_size <= 3
    error_message = "Max size must be >= min_size and <= 3."
  }
}

variable "desired_capacity" {
  description = "Desired number of EC2 instances to start with"
  type        = number
  default     = 1
}

variable "cpu_target_tracking" {
  description = "Target CPU utilization for auto scaling"
  type        = number
  default     = 70.0
  
  validation {
    condition     = var.cpu_target_tracking > 0 && var.cpu_target_tracking < 100
    error_message = "CPU target must be between 0 and 100."
  }
}

# RDS Configuration
variable "db_allocated_storage" {
  description = "RDS storage in GB (10GB sufficient for internship project)"
  type        = number
  default     = 10
  
  validation {
    condition     = var.db_allocated_storage >= 10 && var.db_allocated_storage <= 100
    error_message = "Allocated storage must be between 10 and 100 GB."
  }
}

variable "db_engine_version" {
  description = "MySQL engine version"
  type        = string
  default     = "8.0.35"
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  description = "Enable RDS Multi-AZ for high availability"
  type        = bool
  default     = false  # Set to true in production
}

variable "db_backup_retention_days" {
  description = "Number of days to retain database backups"
  type        = number
  default     = 7
  
  validation {
    condition     = var.db_backup_retention_days >= 1 && var.db_backup_retention_days <= 35
    error_message = "Backup retention must be between 1 and 35 days."
  }
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "wordpress"
  
  validation {
    condition     = can(regex("^[a-zA-Z0-9_]+$", var.db_name))
    error_message = "Database name must contain only alphanumeric characters and underscores."
  }
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "admin"
  
  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]*$", var.db_username))
    error_message = "Username must start with a letter and contain only alphanumeric characters and underscores."
  }
}

# ALB Configuration
variable "enable_https" {
  description = "Enable HTTPS on ALB"
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "ARN of SSL certificate for HTTPS (required if enable_https is true)"
  type        = string
  default     = null
}

# Tag Configuration
variable "tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default = {
    Owner      = "CloudSprint Team"
    Purpose    = "WordPress Deployment"
    CostCenter = "Engineering"
  }
}

# General Configuration
variable "enable_monitoring" {
  description = "Enable CloudWatch monitoring and detailed metrics"
  type        = bool
  default     = true
}

variable "enable_logs" {
  description = "Enable CloudWatch Logs"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention in days"
  type        = number
  default     = 7
  
  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1827, 3653], var.log_retention_days)
    error_message = "Log retention must be a valid CloudWatch value."
  }
}
