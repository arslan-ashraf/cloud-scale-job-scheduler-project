data "aws_ami" "ubuntu_ami" {
  # Canonical's account ID, ensures the image is from Canonical and not
  # community or elsewhere
  owners      = ["099720109477"]
  most_recent = true

  filter {
    name = "name" # the AMI name field in AWS
    # to find the string inside the values array, use:
    # aws ec2 describe-images --region us-east-1 --image-ids ami-0ec10929233384c7f
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-20260313"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

}

resource "aws_instance" "nat_instance" {
  for_each                    = var.ec2_nat_instance_config
  availability_zone           = each.value.availability_zone
  instance_type               = each.value.instance_type
  ami                         = data.aws_ami.ubuntu_ami
  # element() uses modulo wrap-around (index % length(list)) which prevents
  # out-of-bounds crashes if you create 4 instances in only 2 subnets
  subnet_id                   = element(aws_subnet.subnets_in_main_vpc[*].id, each.value.subnet_index)
  associate_public_ip_address = true
  key_name                    = aws_key_pair.public_SSH_key.key_name
  user_data                   = file("${path.module}/nat_instance_user_data.sh")

  # without source_dest_check = false, this EC2 instance won't be 
  # able to serve as a NAT device and will simply drop packets coming 
  # its way instead of forwarding them outbound to the internet gateway
  source_dest_check = false

  vpc_security_group_ids = [
    aws_security_group.security_group_for_NAT_instance.id
  ]

  tags = { Name = "NAT-Instance", AMI = "ubuntu-ami" }
}

resource "aws_eip" "NAT_elastic_IP" {
  domain = "vpc"
  tags   = { Name = "${each.key}-NAT-eip" }
}

resource "aws_eip" "web" {
  for_each = aws_instance.nat_instance
  domain   = "vpc"
  instance = each.value.id
  depends_on = [aws_internet_gateway.igw_for_main_vpc]
  tags   = { Name = "${each.key}-NAT-eip" }
}

resource "aws_key_pair" "public_SSH_key" {
  key_name   = "key-for-ec2-connection"
  public_key = file("~/.ssh/key-for-ec2-connection.pub")
}