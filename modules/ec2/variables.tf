variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "EC2 key pair name"
  type        = string
}

variable "instance_name" {
  description = "Name tag for the EC2 instance"
  type        = string
}

variable "environment" {
  description = "Environment tag (e.g. Development, Staging, Production)"
  type        = string
}

variable "owner" {
  description = "Owner tag for the EC2 instance"
  type        = string
  default     = "YourName"
}
