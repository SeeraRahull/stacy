# provider "aws" {
#   region = "us-east-1"
#  }
# # resource "aws_s3_bucket" "hey" {
# #   bucket = "sas567"
  
# # }
# data "aws_s3_bucket" "hello"{
#    bucket = "sas567"
# }
# resource "aws_s3_object" "whe" {
#   bucket = data.aws_s3_bucket.hello.id
#   key = "swag.tf"
  
# }

provider "aws" {
  region = "us-east-1" # Change to your region
}

# ---------- S3 Bucket ----------
resource "aws_s3_bucket" "my" {
  bucket = "liouy565y" # Must be globally unique
}

# ---------- IAM Role ----------
resource "aws_iam_role" "ec2_role" {
  name = "ec2-s3-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# ---------- IAM Policy (S3 Full Access) ----------
resource "aws_iam_role_policy" "s3_access_policy" {
  name = "ec2-s3-access-policy"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:*"
        ]
        Resource = [
          aws_s3_bucket.my.arn,
          "${aws_s3_bucket.my.arn}/*"
        ]
      }
    ]
  })
}

# ---------- IAM Instance Profile ----------
resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "ec2-s3-access-instance-profile"
  role = aws_iam_role.ec2_role.name
}


# ---------- EC2 Instance ----------
resource "aws_instance" "ec2_with_s3_access" {

  ami           = "ami-00ca32bbc84273381" # Example Amazon Linux 2 AMI (change per region)
  instance_type = "t3.micro"
           # Replace with your key pair
  subnet_id     = "subnet-0e792ee9f5b3dae74"       # Change to your subnet ID
  security_groups = ["sg-01cd6e32f80ddf154"]

  iam_instance_profile = aws_iam_instance_profile.ec2_instance_profile.name

  tags = {
    Name = "EC2-S3-Access-Instance"
  }
}
