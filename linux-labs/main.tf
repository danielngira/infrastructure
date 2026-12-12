provider "aws" {
  region = "us-west-2"
}

data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  owners = ["099720109477"]
}

# Register public key in aws
resource "aws_key_pair" "deployer" {
  key_name   = "linux_labs_key"
  public_key = file(pathexpand("~/.ssh/linux-labs-key.pub"))
}

# VPC
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.21.0"

  name = "linux_labs_vpc"
  cidr = var.vpc_cidr

  azs            = ["us-west-2a"]
  public_subnets = [var.ec2_cidr]

  enable_nat_gateway   = false
  enable_dns_hostnames = true

  tags = {
    Terraform   = "true"
    Environment = "sandbox"
    Project     = "linux_labs"
  }
}

# Security Group
resource "aws_security_group" "linux_labs_ssh" {
  name        = "linux_labs_sg"
  description = "Allow SSH inbound traffic only"
  vpc_id      = module.vpc.vpc_id

  tags = {
    Name        = "linux_labs_sg"
    Environment = "sandbox"
    Project     = "linux_labs"
  }
}

# Ingress rule
resource "aws_vpc_security_group_ingress_rule" "linux_labs_allow_ssh" {
  security_group_id = aws_security_group.linux_labs_ssh.id
  description       = "SSH from trusted IP"
  cidr_ipv4         = var.ssh_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

# Egress rule
resource "aws_vpc_security_group_egress_rule" "linux_labs_allow_outbound" {
  security_group_id = aws_security_group.linux_labs_ssh.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# EC2
module "ec2_instance" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "5.8.0"

  name = "linux_labs"
  ami  = data.aws_ami.ubuntu.id

  instance_type = "t3.micro"
  key_name      = aws_key_pair.deployer.key_name
  monitoring    = false

  subnet_id                   = module.vpc.public_subnets[0]
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.linux_labs_ssh.id]

  cpu_credits        = "standard"
  ignore_ami_changes = true

  metadata_options = {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device = [
    {
      volume_type           = "gp3"
      volume_size           = 10
      encrypted             = true
      delete_on_termination = true
    }
  ]

  tags = {
    Terraform   = "true"
    Environment = "sandbox"
    Project     = "linux_labs"
  }
}

