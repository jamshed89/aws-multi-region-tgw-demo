# main.tf - SINGLE REGION ONLY
data "aws_availability_zones" "available" {}

resource "aws_vpc" "this" {
  for_each = var.vpcs

  cidr_block           = each.value.cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.name_prefix}-${each.key}"
  }
}

resource "aws_internet_gateway" "this" {
  for_each = aws_vpc.this

  vpc_id = each.value.id
  tags = {
    Name = "${var.name_prefix}-igw-${each.key}"
  }
}

resource "aws_subnet" "public" {
  for_each = aws_vpc.this

  vpc_id                  = each.value.id
  cidr_block              = cidrsubnet(each.value.cidr_block, 8, 10)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.name_prefix}-public-${each.key}"
  }
}

resource "aws_route_table" "public" {
  for_each = aws_vpc.this

  vpc_id = each.value.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this[each.key].id
  }

  tags = {
    Name = "${var.name_prefix}-public-rt-${each.key}"
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public[each.key].id
}

resource "aws_ec2_transit_gateway" "main" {
  description = "Transit Gateway for multi-VPC demo"

  tags = {
    Name = "${var.name_prefix}-tgw"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  for_each = aws_vpc.this

  subnet_ids         = [aws_subnet.public[each.key].id]
  transit_gateway_id = aws_ec2_transit_gateway.main.id
  vpc_id             = each.value.id

  tags = {
    Name = "${var.name_prefix}-tgw-attach-${each.key}"
  }
}

resource "aws_security_group" "instance" {
  for_each = aws_vpc.this

  name        = "${var.name_prefix}-sg-${each.key}"
  vpc_id      = each.value.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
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
    Name = "${var.name_prefix}-sg-${each.key}"
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023*-x86_64"]
  }
}

resource "aws_instance" "this" {
  for_each = aws_vpc.this

  ami           = data.aws_ami.amazon_linux.id
  instance_type = var.vpcs[each.key].instance_type
  subnet_id     = aws_subnet.public[each.key].id

  vpc_security_group_ids = [aws_security_group.instance[each.key].id]
  # key_name               = var.ssh_key_name

  user_data = file("${path.module}/scripts/user_data.sh")

  tags = {
    Name = "${var.name_prefix}-instance-${each.key}"
    Role = var.vpcs[each.key].instance_role
  }
}