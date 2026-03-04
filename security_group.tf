#Security Group
#Lambda Security Group
resource "aws_security_group" "lambda" {
  name        = "${var.project}-${var.environment}-lambda"
  description = "lambda"
  vpc_id      = aws_vpc.vpc.id

  tags = {
    Name    = "${var.project}-${var.environment}-lambda"
    project = var.project
    Env     = var.environment
  }
}

resource "aws_security_group" "rds" {
  name        = "${var.project}-${var.environment}-rds"
  description = "rds"
  vpc_id      = aws_vpc.vpc.id

  tags = {
    Name    = "${var.project}-${var.environment}-rds"
    project = var.project
    Env     = var.environment
  }
}

resource "aws_security_group" "ec2" {
  name        = "${var.project}-${var.environment}-ec2"
  description = "ec2"
  vpc_id      = aws_vpc.vpc.id

  tags = {
    Name    = "${var.project}-${var.environment}-ec2"
    project = var.project
    Env     = var.environment
  }
}

resource "aws_security_group" "secretsmanager" {
  name        = "${var.project}-${var.environment}-secretsmanager"
  description = "secretsmanager"
  vpc_id      = aws_vpc.vpc.id

  tags = {
    Name    = "${var.project}-${var.environment}-secretsmanager"
    project = var.project
    Env     = var.environment
  }
}


resource "aws_security_group_rule" "lambda_out" {
  security_group_id        = aws_security_group.lambda.id
  type                     = "egress"
  protocol                 = "tcp"
  from_port                = 5432
  to_port                  = 5432
  source_security_group_id = aws_security_group.rds.id
}

resource "aws_security_group_rule" "lambda_out_secretsmanager" {
  security_group_id        = aws_security_group.lambda.id
  type                     = "egress"
  protocol                 = "tcp"
  from_port                = 443
  to_port                  = 443
  source_security_group_id = aws_security_group.secretsmanager.id
}

resource "aws_security_group_rule" "rds_in" {
  security_group_id        = aws_security_group.rds.id
  type                     = "ingress"
  protocol                 = "tcp"
  from_port                = 5432
  to_port                  = 5432
  source_security_group_id = aws_security_group.lambda.id
}

resource "aws_security_group_rule" "ec2_in" {
  security_group_id = aws_security_group.ec2.id
  type              = "ingress"
  protocol          = "-1"
  from_port         = 0
  to_port           = 0
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "ec2_out" {
  security_group_id = aws_security_group.ec2.id
  type              = "egress"
  protocol          = "-1"
  from_port         = 0
  to_port           = 0
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_security_group_rule" "secretsmanager_in" {
  security_group_id        = aws_security_group.secretsmanager.id
  type                     = "ingress"
  protocol                 = "tcp"
  from_port                = 443
  to_port                  = 443
  source_security_group_id = aws_security_group.lambda.id
}

resource "aws_security_group_rule" "secretsmanager_out" {
  security_group_id        = aws_security_group.secretsmanager.id
  type                     = "egress"
  protocol                 = "tcp"
  from_port                = 443
  to_port                  = 443
  source_security_group_id = aws_security_group.lambda.id
}






