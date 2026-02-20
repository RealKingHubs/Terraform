# =========== vpc============

resource "aws_vpc" "network" {
  cidr_block           = "10.123.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "dev"
  }
}

# =========== vpc PUBLIC SUBNET ============

resource "aws_subnet" "network_public_subnet" {
  vpc_id                  = aws_vpc.network.id
  cidr_block              = "10.123.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-west-2a"

  tags = {
    Name = "dev-public"
  }
}

# =========== INTERNET GATEWAY(IGW) ============

resource "aws_internet_gateway" "network_internet_gateway" {
  vpc_id = aws_vpc.network.id

  tags = {
    Name = "dev-igw"
  }
}

# =========== AWS ROUTE TABLES ============

resource "aws_route_table" "network_public_rt" {
  vpc_id = aws_vpc.network.id

  tags = {
    Name = "dev_public_rt"
  }
}

resource "aws_route" "default_route" {
  route_table_id         = aws_route_table.network_public_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.network_internet_gateway.id
}

# =========== AWS ROUTE TABLES ASSOCIATION ============

resource "aws_route_table_association" "network_public_assoc_rt" {
  subnet_id      = aws_subnet.network_public_subnet.id
  route_table_id = aws_route_table.network_public_rt.id
}

# =========== AWS SECURITY GROUP ============

resource "aws_security_group" "network_sg" {
  name        = "dev_sg"
  description = "Allow ssh from my ip and http from the world"
  vpc_id      = aws_vpc.network.id

  #ssh access fom my ip
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["Your-ip/32"]
  }

  #Web traffic (port 80/443) to everyone
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Management access from my home ip"
  }

  #ALLOW ALL OUT GOING TRAFFIC
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outgoing traffic"
  }
}

#===========KEY PAYS=========

resource "aws_key_pair" "network_auth" {
  key_name   = "mykey"
  public_key = file("~/.ssh/mykey.pub")
}

#========= AWS INSTANCE==========

resource "aws_instance" "dev_node" {
  instance_type               = "t3.micro"
  ami                         = data.aws_ami.server_ami.id
  key_name                    = aws_key_pair.network_auth.id
  vpc_security_group_ids      = [aws_security_group.network_sg.id]
  subnet_id                   = aws_subnet.network_public_subnet.id
  user_data_replace_on_change = true
  user_data                   = file("userdata.tpl")

  root_block_device {
    volume_size = 10
  }

  tags = {
    Name = "dev-node"
  }

  provisioner "local-exec" {
    command = templatefile("${var.host_os}-ssh-config.tpl", {
      hostname     = self.public_ip
      user         = "ubuntu"
      identityfile = "~/.ssh/mykey"
    })

    interpreter = var.host_os == "windows" ? ["Powershell", "-Command"] : ["bash", "-c"]
  }
}