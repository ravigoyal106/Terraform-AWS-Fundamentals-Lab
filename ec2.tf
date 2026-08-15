# Get AMI

data "aws_ami" "amazon_linux" {
    most_recent = true
    owners = [ "amazon" ]

    filter {
      name = "name"
      values = [ "al2023-ami-*x86_64" ]

    }
}

# EC2 Instance

resource "aws_instance" "web" {
  ami = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"
  subnet_id = aws_subnet.public.id
  vpc_security_group_ids = [ aws_security_group.web_sg.id ]

# user_data script
user_data = file("${path.module}/install_httpd.sh")
tags = {
  Name = "Web-Instance"
}
}