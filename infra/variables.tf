variable "aws_region" {
  description = "AWS region for the demo infrastructure."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_id" {
  description = "VPC in which the EC2 instance will be created."
  type        = string
}

variable "subnet_id" {
  description = "Subnet with outbound internet access for package and ECR downloads."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the demo."
  type        = string
  default     = "t3.micro"
}

variable "allowed_http_cidr" {
  description = "CIDR allowed to reach the demo HTTP endpoint. Restrict this for testing."
  type        = string
  default     = "0.0.0.0/0"
}
