terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.47"
    }
  }

    backend "s3" {
    bucket  = "gig-diary-terraform-state"
    key     = "terraform.tfstate"
    region  = "eu-west-1"
    encrypt = true
    # No dynamodb_table = fine for solo projects
    }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project = "GigDiary"
    }
  }
}

