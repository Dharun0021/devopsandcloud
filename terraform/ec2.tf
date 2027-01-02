# Latest Ubuntu 22.04 LTS AMI (automatic-ah Sydney region-la eduthukkum)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# CI/CD EC2 Server (Jenkins, SonarQube, Trivy)
resource "aws_instance" "cicd_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  key_name               = "proshop-key" # un exact Key Pair name
  subnet_id              = aws_subnet.public_1.id
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.jenkins_profile.name

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  tags = {
    Name    = "proshop-cicd-server"
    Project = "proshop"
  }

  # Production Safety Rules: Pudhu AMI vandhaalum server replace aagaadhu, accidental delete-um block aagum
  lifecycle {
    ignore_changes  = [ami]
    prevent_destroy = true
  }
}

# Output Public IP (easy-ah copy panna)
output "cicd_server_public_ip" {
  value = aws_instance.cicd_server.public_ip
}