variable "aws_region" {
  description = "AWS region where resources will be deployed"
  type        = string
}

variable "instance_name" {
  description = "Name to assign to the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type (e.g. t2.micro)"
  type        = string
}

variable "ami_id" {
  description = "AMI ID to use for the EC2 instance"
  type        = string
}

variable "key_name" {
  description = "Name of the existing EC2 key pair to attach to the instance"
  type        = string
}

variable "environment" {
  description = "Deployment environment (e.g. Development, Staging, Production)"
  type        = string
}

variable "owner" {
  description = "Owner tag for the EC2 inatance"
  type        = string
}
