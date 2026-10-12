# Configure the AWS provider to call LocalStack, not a real AWS account.
# The endpoint input accepts only the laptop's explicit loopback gateway.
provider "aws" {
  # These credentials identify a local emulator account. They are not AWS credentials.
  access_key = "test"
  # The matching dummy secret is intentionally public lab configuration.
  secret_key = "test"
  # Supply a dummy session token so an inherited real session token is not selected.
  token = "test"
  # Select the emulated region used by the existing LocalStack storage checks.
  region = "us-east-1"
  # Do not validate dummy credentials against AWS STS during initialization.
  skip_credentials_validation = true
  # Do not request credentials from an EC2 instance metadata endpoint.
  skip_metadata_api_check = true
  # Do not request a real AWS account ID through provider initialization.
  skip_requesting_account_id = true
  # Skip AWS region validation for this local-only configuration.
  skip_region_validation = true
  # Use URL paths for S3 bucket names. This supports the numeric loopback host.
  s3_use_path_style = true
  # Explicitly select the local API for every service used by this configuration.
  endpoints {
    # Object-storage requests go to the local gateway.
    s3 = var.localstack_endpoint
    # Table and record-storage requests go to that same gateway.
    dynamodb = var.localstack_endpoint
    # Queue requests go to that same gateway.
    sqs = var.localstack_endpoint
    # Keep any provider STS request local as well. STS is the Security Token Service.
    sts = var.localstack_endpoint
  } # End service endpoint settings.
}   # End the local AWS provider.
