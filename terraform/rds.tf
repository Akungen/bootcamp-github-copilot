# Generate random password for RDS
resource "random_password" "db_password" {
  length  = 16
  special = true
  # Avoid characters that might cause issues in connection strings
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Store password in AWS Secrets Manager
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${var.project_name}/rds/wordpress/password"
  description             = "RDS WordPress database password"
  recovery_window_in_days = 7

  tags = {
    Name = "${var.project_name}-db-password"
  }
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_password.result
    engine   = "mysql"
    host     = aws_db_instance.wordpress.endpoint
    port     = 3306
    dbname   = var.db_name
  })
}

# RDS Parameter Group for WordPress
resource "aws_db_parameter_group" "wordpress" {
  family      = "mysql8.0"
  name_prefix = "${var.project_name}-wordpress-"
  description = "Parameter group for WordPress MySQL database"

  # WordPress-optimized parameters
  parameter {
    name  = "max_connections"
    value = "1000"
  }

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  parameter {
    name  = "collation_server"
    value = "utf8mb4_unicode_ci"
  }

  parameter {
    name  = "slow_query_log"
    value = "1"
  }

  parameter {
    name  = "long_query_time"
    value = "2"
  }

  tags = {
    Name = "${var.project_name}-wordpress-params"
  }
}

# RDS Instance
resource "aws_db_instance" "wordpress" {
  identifier     = "${var.project_name}-wordpress-db"
  engine         = "mysql"
  engine_version = var.db_engine_version
  instance_class = var.db_instance_class

  # Storage Configuration
  allocated_storage  = var.db_allocated_storage
  storage_type       = "gp3"
  storage_encrypted  = true

  # Database Configuration
  db_name  = var.db_name
  username = var.db_username
  password = random_password.db_password.result

  # Network Configuration
  db_subnet_group_name   = aws_db_subnet_group.wordpress.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false

  # Backup Configuration
  backup_retention_period      = var.db_backup_retention_days
  backup_window                = "03:00-04:00"  # UTC, 3am
  copy_tags_to_snapshot        = true
  skip_final_snapshot          = false  # Important: creates final snapshot before deletion
  final_snapshot_identifier    = "${var.project_name}-db-final-snapshot-${formatdate("YYYYMMDD-hhmm", timestamp())}"

  # Maintenance Configuration
  maintenance_window       = "sun:04:00-sun:05:00"  # UTC, Sunday 4am
  auto_minor_version_upgrade = true

  # Performance Insights
  performance_insights_enabled          = var.db_instance_class != "db.t3.micro" ? true : false
  performance_insights_retention_period = var.db_instance_class != "db.t3.micro" ? 7 : null

  # High Availability
  multi_az = var.db_multi_az

  # Monitoring
  enabled_cloudwatch_logs_exports = ["error", "general", "slowquery"]
  monitoring_interval              = var.enable_monitoring ? 60 : 0
  monitoring_role_arn              = var.enable_monitoring ? aws_iam_role.rds_monitoring[0].arn : null

  # Parameter Group
  parameter_group_name = aws_db_parameter_group.wordpress.name

  # Additional Options
  deletion_protection = false  # Set to true in production
  skip_final_snapshot = false

  tags = {
    Name = "${var.project_name}-wordpress-db"
  }

  depends_on = [
    aws_db_subnet_group.wordpress,
    aws_security_group.rds
  ]
}

# IAM Role for RDS Monitoring
resource "aws_iam_role" "rds_monitoring" {
  count = var.enable_monitoring ? 1 : 0
  name  = "${var.project_name}-rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "monitoring.rds.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-rds-monitoring-role"
  }
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  count      = var.enable_monitoring ? 1 : 0
  role       = aws_iam_role.rds_monitoring[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# CloudWatch Log Group for RDS (for slow query logs, etc.)
resource "aws_cloudwatch_log_group" "rds_slowquery" {
  count             = var.enable_logs ? 1 : 0
  name              = "/aws/rds/instance/${aws_db_instance.wordpress.identifier}/slowquery"
  retention_in_days = var.log_retention_days

  tags = {
    Name = "${var.project_name}-rds-slowquery"
  }
}

# RDS Subnet Group (already created in vpc.tf, but shown here for reference)
# This allows the RDS instance to be deployed across multiple AZs

# Output RDS endpoint for Ansible/WordPress
output "rds_endpoint" {
  value       = aws_db_instance.wordpress.endpoint
  description = "RDS instance endpoint"
}

output "rds_address" {
  value       = aws_db_instance.wordpress.address
  description = "RDS instance hostname"
}

output "db_password_secret_arn" {
  value       = aws_secretsmanager_secret.db_password.arn
  description = "ARN of the RDS password secret in Secrets Manager"
  sensitive   = true
}
