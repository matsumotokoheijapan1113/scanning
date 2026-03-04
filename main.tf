#Terraform Configuration
terraform {
  required_version = "~>1.13.1"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~>5.0"
    }
  }
}

#Providers
provider "aws" {
  profile = "terraform"
  region  = "ap-northeast-1"
}

#Variable
variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "region" {
  type = string
}