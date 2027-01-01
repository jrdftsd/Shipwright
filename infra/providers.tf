terraform {
  required_version = "~> 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

# Every request goes to Floci on this computer, never to real AWS.
# "test" is a fake key that Floci accepts, not a secret.
provider "aws" {
  region     = "us-east-1"
  access_key = "test"
  secret_key = "test"

  # Skip the start-up checks that only make sense on real AWS.
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    ec2 = "http://localhost:4566"
    ecr = "http://localhost:4566"
    iam = "http://localhost:4566"
    ssm = "http://localhost:4566"
    sts = "http://localhost:4566"
  }
}
