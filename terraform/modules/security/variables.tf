variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "management_cidr" {
  description = "CIDR block for management access (SSH)"
  type        = string
  default     = "10.0.0.0/16"
}