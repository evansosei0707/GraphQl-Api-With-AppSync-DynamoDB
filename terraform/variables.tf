variable "aws_region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for resource naming and tagging"
  type        = string
  default     = "graphql-todo-api"
}

variable "api_key_expiration_days" {
  description = "Number of days until the AppSync API key expires"
  type        = number
  default     = 365
}
