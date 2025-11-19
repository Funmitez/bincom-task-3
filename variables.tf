variable "aws_region" {
  default = "us-east-1"
}

variable "ami_id" {
  # Amazon Linux 2
  default = "ami-0c02fb55956c7d316"
}

variable "dynamodb_table_name" {
  default = "FileTable"
}

variable "s3_bucket_name" {
  default = "serverless-upload-bucket-12345"
}
