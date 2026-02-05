variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "auto_shutdown_hours" {
  description = "Hours after which instances auto-shutdown"
  type        = number
  default     = 48
}