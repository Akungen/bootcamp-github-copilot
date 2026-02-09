# Application Load Balancer Security Group
resource "aws_security_group" "alb" {
  name_prefix = "${var.project_name}-alb-"
  vpc_id      = aws_vpc.main.id

  description = "Security group for Application Load Balancer"

  tags = {
    Name = "${var.project_name}-alb-sg"
  }
}

# ALB Ingress Rules
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP from anywhere"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "http"
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  count             = var.enable_https ? 1 : 0
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTPS from anywhere"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "https"
  }
}

# ALB Egress Rule
resource "aws_vpc_security_group_egress_rule" "alb_default" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow all outbound traffic"
  from_port         = 0
  to_port           = 0
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "all-outbound"
  }
}

# EC2 Instances Security Group
resource "aws_security_group" "ec2" {
  name_prefix = "${var.project_name}-ec2-"
  vpc_id      = aws_vpc.main.id

  description = "Security group for EC2 instances running WordPress"

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}

# EC2 Ingress from ALB
resource "aws_vpc_security_group_ingress_rule" "ec2_from_alb" {
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow HTTP from ALB"
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.alb.id
  tags = {
    Name = "http-from-alb"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ec2_from_alb_https" {
  count                        = var.enable_https ? 1 : 0
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow HTTPS from ALB"
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.alb.id
  tags = {
    Name = "https-from-alb"
  }
}

# EC2 Egress Rule
resource "aws_vpc_security_group_egress_rule" "ec2_default" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow all outbound traffic"
  from_port         = 0
  to_port           = 0
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "all-outbound"
  }
}

# RDS Security Group
resource "aws_security_group" "rds" {
  name_prefix = "${var.project_name}-rds-"
  vpc_id      = aws_vpc.main.id

  description = "Security group for RDS MySQL database"

  tags = {
    Name = "${var.project_name}-rds-sg"
  }
}

# RDS Ingress from EC2
resource "aws_vpc_security_group_ingress_rule" "rds_from_ec2" {
  security_group_id            = aws_security_group.rds.id
  description                  = "Allow MySQL from EC2 instances"
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.ec2.id
  tags = {
    Name = "mysql-from-ec2"
  }
}

# RDS Egress Rule (usually not needed but good practice)
resource "aws_vpc_security_group_egress_rule" "rds_default" {
  security_group_id = aws_security_group.rds.id
  description       = "Allow all outbound traffic"
  from_port         = 0
  to_port           = 0
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    Name = "all-outbound"
  }
}

# Optional: Bastion Host Security Group (for admin access)
# Uncomment if you want to set up a bastion/jump host
# resource "aws_security_group" "bastion" {
#   name_prefix = "${var.project_name}-bastion-"
#   vpc_id      = aws_vpc.main.id
#
#   description = "Security group for bastion host"
#
#   tags = {
#     Name = "${var.project_name}-bastion-sg"
#   }
# }
#
# resource "aws_vpc_security_group_ingress_rule" "bastion_ssh" {
#   security_group_id = aws_security_group.bastion.id
#   description       = "Allow SSH from office"
#   from_port         = 22
#   to_port           = 22
#   ip_protocol       = "tcp"
#   cidr_ipv4         = "0.0.0.0/0"  # Change to your office IP
#   tags = {
#     Name = "ssh"
#   }
# }
#
# resource "aws_vpc_security_group_egress_rule" "bastion_default" {
#   security_group_id = aws_security_group.bastion.id
#   description       = "Allow all outbound traffic"
#   from_port         = 0
#   to_port           = 0
#   ip_protocol       = "-1"
#   cidr_ipv4         = "0.0.0.0/0"
#   tags = {
#     Name = "all-outbound"
#   }
# }
