#Network
resource "aws_vpc" "vpc" {
  cidr_block                       = "10.0.0.0/23"
  instance_tenancy                 = "default"
  enable_dns_hostnames             = true
  enable_dns_support               = true
  assign_generated_ipv6_cidr_block = false

  tags = {
    Name    = "${var.project}-${var.environment}-vpc"
    project = var.project
    Env     = var.environment
  }
}

#subnet
resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.vpc.id
  availability_zone = "ap-northeast-1a"
  cidr_block        = "10.0.0.0/27"


  tags = {
    Name    = "${var.project}-${var.environment}-public"
    project = var.project
    Env     = var.environment
  }
}

resource "aws_subnet" "private_1c" {
  vpc_id            = aws_vpc.vpc.id
  availability_zone = "ap-northeast-1c"
  cidr_block        = "10.0.1.0/27"


  tags = {
    Name    = "${var.project}-${var.environment}-private_1c"
    project = var.project
    Env     = var.environment
  }
}

resource "aws_subnet" "private_1d" {
  vpc_id            = aws_vpc.vpc.id
  availability_zone = "ap-northeast-1d"
  cidr_block        = "10.0.1.32/27"


  tags = {
    Name    = "${var.project}-${var.environment}-private-1d"
    project = var.project
    Env     = var.environment
  }
}

#routetable
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name    = "${var.project}-${var.environment}-public_rt"
    project = var.project
    Env     = var.environment
  }
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name    = "${var.project}-${var.environment}-private_rt"
    project = var.project
    Env     = var.environment
  }
}

resource "aws_route_table_association" "public_rt_1a" {
  route_table_id = aws_route_table.public_rt.id
  subnet_id      = aws_subnet.public.id
}

resource "aws_route_table_association" "private_rt_1c" {
  route_table_id = aws_route_table.private_rt.id
  subnet_id      = aws_subnet.private_1c.id
}

resource "aws_route_table_association" "private_rt_1d" {
  route_table_id = aws_route_table.private_rt.id
  subnet_id      = aws_subnet.private_1d.id
}

#IGW
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name    = "${var.project}-${var.environment}-igw"
    project = var.project
    Env     = var.environment
  }
}

resource "aws_route" "public_rt_igw" {
  route_table_id         = aws_route_table.public_rt.id
  gateway_id             = aws_internet_gateway.igw.id
  destination_cidr_block = "0.0.0.0/0"
}

#VPC Endpoint
resource "aws_vpc_endpoint" "secretsmanager" {
  vpc_id            = aws_vpc.vpc.id
  service_name      = "com.amazonaws.ap-northeast-1.secretsmanager"
  vpc_endpoint_type = "Interface"

  subnet_ids = [
    aws_subnet.private_1c.id,
    aws_subnet.private_1d.id
  ]

  security_group_ids = [
    aws_security_group.secretsmanager.id
  ]

  private_dns_enabled = true

  tags = {
    Name    = "${var.project}-${var.environment}-secretsmanager"
    project = var.project
    Env     = var.environment
  }
}
