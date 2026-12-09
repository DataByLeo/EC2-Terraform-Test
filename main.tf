terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1" # Stockholm
}

# Automatically find the latest Ubuntu 24.04 Arm64 AMI
data "aws_ami" "ubuntu_arm" {
  most_recent = true
  owners      = ["099720109477"] # Canonical (Ubuntu)

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"]
  }
}

# Spin up the t4g.micro instance
resource "aws_instance" "test_server" {
  ami                         = data.aws_ami.ubuntu_arm.id
  instance_type               = "t4g.micro"
  associate_public_ip_address = true

  # Optional: Switch to Standard credit mode so you never pay burst overages
  credit_specification {
    cpu_credits = "standard"
  }

  tags = {
    Name = "terraform-test-instance"
  }
}

# Print the public IP when finished
output "instance_public_ip" {
  value = aws_instance.test_server.public_ip
}
