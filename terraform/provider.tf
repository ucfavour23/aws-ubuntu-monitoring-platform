# Configure Terraform and the AWS provider used by this project.
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# All infrastructure is deployed into us-east-1 unless the variable is changed.
provider "aws" {
  region = var.aws_region
}
