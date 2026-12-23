terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}



# resource "aws_instance" "myserver" {
#     ami = "ami-0800008c5fef0f4e7"
#     instance_type = "t3.micro"


#     tags = {
#       Name = "SampleServerViaTerraform"
#     }
# }


data "aws_vpc" "default" {
  default = true
}
resource "tls_private_key" "windows" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "aws_key_pair" "windows" {
  key_name   = "windows-new-key"
  public_key = tls_private_key.windows.public_key_openssh
}

resource "local_sensitive_file" "windows_private_key" {
  content         = tls_private_key.windows.private_key_pem
  filename        = "${path.module}/windows-new-key.pem"
  file_permission = "0600"
}

resource "aws_security_group" "windows_rdp" {
  name        = "windows-rdp"
  description = "Allow RDP from my IP"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "RDP"
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "Abhay-Iam-Role" {
  name = "Abhay-IAM-Rolee"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = join(".", ["ec2", "amazonaws", "com"]) }
    }]
  })
}

resource "aws_iam_instance_profile" "Abhay-Iam-Instance-Profile" {
  name = "Abhay-IAM-Instance-Profile"
  role = aws_iam_role.Abhay-Iam-Role.name
}

resource "aws_instance" "abhay-devops-session-3-bucket" {
  ami                         = "ami-0800008c5fef0f4e7"
  instance_type               = "t3.medium"
  key_name                    = aws_key_pair.windows.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.windows_rdp.id]
  iam_instance_profile        = aws_iam_instance_profile.Abhay-Iam-Instance-Profile.name


  tags = {
    Name = "SampleServerViaTerraform"
  }
}