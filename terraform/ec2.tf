# Key Pair
resource "aws_key_pair" "k8s_key" {
  key_name   = "k8s-key"
  public_key = file("~/.ssh/id_rsa.pub")
}

# Master Node
resource "aws_instance" "k8s_master" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.micro"
  key_name              = aws_key_pair.k8s_key.key_name
  vpc_security_group_ids = [aws_security_group.k8s_sg.id]
  subnet_id             = aws_subnet.k8s_subnet.id

  root_block_device {
    volume_size = 8
    volume_type = "gp2"
  }

  user_data = base64encode(templatefile("${path.module}/user-data-master.sh", {
    node_type = "master"
    shutdown_time = "${var.auto_shutdown_hours}h"
  }))

  tags = {
    Name = "k8s-master"
    Type = "master"
  }
}

# Worker Node
resource "aws_instance" "k8s_worker" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t2.micro"
  key_name              = aws_key_pair.k8s_key.key_name
  vpc_security_group_ids = [aws_security_group.k8s_sg.id]
  subnet_id             = aws_subnet.k8s_subnet.id

  root_block_device {
    volume_size = 8
    volume_type = "gp2"
  }

  user_data = base64encode(templatefile("${path.module}/user-data-worker.sh", {
    master_ip = aws_instance.k8s_master.private_ip
    shutdown_time = "${var.auto_shutdown_hours}h"
  }))

  tags = {
    Name = "k8s-worker"
    Type = "worker"
  }

  depends_on = [aws_instance.k8s_master]
}

# Elastic IP
resource "aws_eip" "k8s_eip" {
  instance = aws_instance.k8s_master.id
  domain   = "vpc"

  tags = {
    Name = "k8s-master-eip"
  }

  depends_on = [aws_internet_gateway.k8s_igw]
}

# AMI Data Source
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}