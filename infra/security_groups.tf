resource "aws_security_group" "core_service" {
  name        = "${var.project_name}-core-sg"
  description = "Security group for CarCore (Core Service)"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH — restrict to your IP in production (see allowed_ssh_cidr variable)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "CarCore application port"
    from_port   = var.core_app_port
    to_port     = var.core_app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-core-sg"
    Project = var.project_name
  }
}

resource "aws_security_group" "view_service" {
  name        = "${var.project_name}-view-sg"
  description = "Security group for CarStoreView (Sales Service)"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH — restrict to your IP in production (see allowed_ssh_cidr variable)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "CarStoreView application port"
    from_port   = var.view_app_port
    to_port     = var.view_app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.project_name}-view-sg"
    Project = var.project_name
  }
}
