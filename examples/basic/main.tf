# 30-day retention for every Lambda and ECS log group that has none, in a startup's production account.
locals {
  project     = "acme"
  environment = "production"
  owner       = "platform@acme.example"
}

provider "aws" {
  region = "ap-south-2"

  # The same mandatory tags on everything else you create with this provider.
  default_tags {
    tags = {
      Project     = local.project
      Environment = local.environment
      Owner       = local.owner
      CostCentre  = "engineering"
      ManagedBy   = "terraform"
    }
  }
}

module "log_retention" {
  source = "../.."
  # After publishing: source = "github.com/Cover-Ops/terraform-aws-log-retention?ref=v0.2.0"

  project            = local.project
  environment        = local.environment
  owner              = local.owner
  log_group_prefixes = ["/aws/lambda/", "/ecs/"]
  dry_run            = true # report only; read the function's log, then set false to apply
}
