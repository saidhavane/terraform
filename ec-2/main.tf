data "aws_vpc" "default" {
    default = true
}

resource "aws_security_group" "sg" {
    name = "security_group"
    description = "sg"
    vpc_id = data.aws_vpc.default.id

    ingress  {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]

    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        
    }


    tags = {
        Name = "security_group"
    }
}




resource "aws_instance" "ec2" {
    ami = var.ami
    instance_type = var.instance_type
    key_name = "dummy"
    vpc_security_group_ids = [aws_security_group.sg.id]

    user_data = file("/root/terraform/ec-2/user.sh")
    root_block_device {

        volume_size = 8
        volume_type = "gp3"
    }

    tags = {
        Name = "server"
    }
}