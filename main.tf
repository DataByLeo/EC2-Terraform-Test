terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1" # Stockholm (Nordic region)
}

# Fetch the latest official Ubuntu 24.04 Arm64 image
data "aws_ami" "ubuntu_arm" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"]
  }
}

# Spin up a cost-effective t4g.micro in Standard mode (no burst surcharges)
resource "aws_instance" "ephemeral_worker" {
  ami                         = data.aws_ami.ubuntu_arm.id
  instance_type               = "t4g.micro"
  associate_public_ip_address = true

  credit_specification {
    cpu_credits = "standard"
  }

  tags = {
    Name        = "github-actions-ephemeral-test"
    ManagedBy   = "Terraform"
    Environment = "CI-Test"
  }
}

output "instance_id" {
  value = aws_instance.ephemeral_worker.id
}

output "public_ip" {
  value = aws_instance.ephemeral_worker.public_ip
}
