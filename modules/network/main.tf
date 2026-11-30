# Network module: VPC, public and private subnets, internet gateway and route tables

# Available availability zones in the region
data "aws_availability_zones" "available" {
  state = "available"
}

# 1. VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support   = var.enable_dns_support

  tags = merge(
    var.tags,
    {
      Name        = "vpc-${var.environment}"
      Environment = var.environment
    }
  )
}

# 2. Internet gateway: gives public subnets internet access
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name        = "igw-${var.environment}"
      Environment = var.environment
    }
  )
}

# 3. Public subnets, spread across availability zones
resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true # Auto-assign a public IP to instances

  tags = merge(
    var.tags,
    {
      Name        = "subnet-public-${var.environment}-${count.index + 1}"
      Tier        = "Public"
      Environment = var.environment
    }
  )
}

# 4. Public route table: send internet traffic (0.0.0.0/0) to the IGW
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = merge(
    var.tags,
    {
      Name        = "rt-public-${var.environment}"
      Environment = var.environment
    }
  )
}

# 5. Associate the route table with the public subnets
resource "aws_route_table_association" "public" {
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# 6. Private subnets: no public IPs and no route to the internet
resource "aws_subnet" "private" {
  count                   = length(var.private_subnet_cidrs)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidrs[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = false

  tags = merge(
    var.tags,
    {
      Name        = "subnet-private-${var.environment}-${count.index + 1}"
      Tier        = "Private"
      Environment = var.environment
    }
  )
}

# 7. Private route table: only the local VPC route, no internet route
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name        = "rt-private-${var.environment}"
      Environment = var.environment
    }
  )
}

# 8. Associate the private route table with the private subnets
resource "aws_route_table_association" "private" {
  count          = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}
