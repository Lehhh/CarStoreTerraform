terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.61.0"
    }
  }

  required_version = ">= 1.3.0"

  backend "s3" {
    bucket = "carstore-terraform-state"
    key    = "carstore/terraform.tfstate"
    region = "us-east-2"
  }
}

provider "aws" {
  region = var.region
}
