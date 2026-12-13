# BANKKIM-9: bastion SG, SSH allowed only from the admin's IP
resource "aws_security_group" "bastion" {
  name        = "${var.project_name}-bastion-sg"
  description = "SSH only from the approved admin IP"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH from admin IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.bastion_ssh_cidr]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-bastion-sg"
  }
}

# BANKKIM-9: application SG, SSH only from the bastion (SG chain)
resource "aws_security_group" "application" {
  name        = "${var.project_name}-application-sg"
  description = "Private app servers; SSH only from the bastion SG"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "SSH from bastion only"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  ingress {
    description     = "App traffic from the ALB only"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  ingress {
    description     = "SSH from Ansible for deployments"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.ansible.id]
  }
  egress {
    description = "All outbound (internet via NAT)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-application-sg"
  }
}

# BANKKIM-9: ALB SG, public web entry point
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Public HTTP/HTTPS to the load balancer"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from internet (redirect to HTTPS)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-alb-sg" }
}

# BANKKIM-9: RDS SG, MySQL only from the app servers
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "MySQL only from application SG"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MySQL from staging app servers only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_staging.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-rds-sg" }
}

# BANKKIM-9: Jenkins SG, UI from admin IP, SSH via bastion
resource "aws_security_group" "jenkins" {
  name        = "${var.project_name}-jenkins-sg"
  description = "Jenkins UI from admin IP; SSH from bastion"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Jenkins UI from admin IP"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.bastion_ssh_cidr]
  }

  ingress {
    description     = "SSH from bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-jenkins-sg" }
}

# BANKKIM-9: SonarQube SG, UI from admin, scans from Jenkins
resource "aws_security_group" "sonarqube" {
  name        = "${var.project_name}-sonarqube-sg"
  description = "SonarQube from admin IP and Jenkins; SSH from bastion"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SonarQube UI from admin IP"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"
    cidr_blocks = [var.bastion_ssh_cidr]
  }

  ingress {
    description     = "SonarQube scans from Jenkins"
    from_port       = 9000
    to_port         = 9000
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins.id]
  }

  ingress {
    description     = "SSH from bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-sonarqube-sg" }
}

# BANKKIM-9: Nexus SG, artifacts from Jenkins (push) and app servers (pull)
resource "aws_security_group" "nexus" {
  name        = "${var.project_name}-nexus-sg"
  description = "Nexus from admin IP, Jenkins and app servers; SSH from bastion"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Nexus UI from admin IP"
    from_port   = 8081
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = [var.bastion_ssh_cidr]
  }

  ingress {
    description     = "Artifact upload from Jenkins"
    from_port       = 8081
    to_port         = 8081
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins.id]
  }

  ingress {
    description     = "Artifact download from app servers"
    from_port       = 8081
    to_port         = 8081
    protocol        = "tcp"
    security_groups = [aws_security_group.application.id]
  }

  ingress {
    description     = "SSH from bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-nexus-sg" }
}

# BANKKIM-9: Ansible control node, reached via bastion; connects out to app servers
resource "aws_security_group" "ansible" {
  name        = "${var.project_name}-ansible-sg"
  description = "Ansible control node; SSH from bastion"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "SSH from bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  egress {
    description = "All outbound (SSH to app servers, package installs)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-ansible-sg" }
}

# BANKKIM-52: marks STAGING app servers only. No rules of its own: RDS trusts this SG.
resource "aws_security_group" "app_staging" {
  name        = "${var.project_name}-app-staging-sg"
  description = "Marks staging app servers; staging RDS allows MySQL from this SG"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "${var.project_name}-app-staging-sg" }
}
