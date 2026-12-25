resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.42.1.0/24"
  availability_zone       = var.azs[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "dme-public-a"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.42.2.0/24"
  availability_zone       = var.azs[1]
  map_public_ip_on_launch = false

  tags = {
    Name = "dme-public-b"
  }
}

resource "aws_subnet" "public_c" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.42.3.0/24"
  availability_zone       = var.azs[2]
  map_public_ip_on_launch = false

  tags = {
    Name = "dme-public-c"
  }
}

resource "aws_subnet" "private_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.42.11.0/24"
  availability_zone       = var.azs[0]
  map_public_ip_on_launch = false

  tags = {
    Name = "dme-private-a"
  }
}

resource "aws_subnet" "private_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.42.12.0/24"
  availability_zone       = var.azs[1]
  map_public_ip_on_launch = false

  tags = {
    Name = "dme-private-b"
  }
}

resource "aws_subnet" "private_c" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.42.13.0/24"
  availability_zone       = var.azs[2]
  map_public_ip_on_launch = false

  tags = {
    Name = "dme-private-c"
  }
}
