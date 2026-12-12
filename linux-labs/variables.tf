variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
  description = "cidr for vpc"
}

variable "ec2_cidr" {
  type        = string
  default     = "10.0.0.0/24"
  description = "cidr for ec2 subnet"
}

variable "ssh_cidr" {
  type        = string
  description = "Trusted public IPv4 CIDR for SSH access"
}
