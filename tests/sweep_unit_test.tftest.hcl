# Plan-only: nothing is created and no AWS call is made. The account id is overridden rather
# than looked up, and the provider gets dummy credentials, so this runs with no AWS access.
# The provider is real, not mocked, so the IAM policy documents below are the ones it would write.
provider "aws" {
  region                      = "ap-south-1"
  access_key                  = "mock_access_key"
  secret_key                  = "mock_secret_key"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

variables {
  project     = "acme"
  environment = "production"
  owner       = "platform@acme.example"
}

override_data {
  target          = data.aws_caller_identity.this
  override_during = plan
  values = {
    account_id = "123456789012"
  }
}

run "ships_in_dry_run" {
  command = plan

  assert {
    condition     = aws_lambda_function.fn.environment[0].variables["DRY_RUN"] == "true"
    error_message = "The kit must report only until the operator sets dry_run = false."
  }

  assert {
    condition     = aws_lambda_function.fn.environment[0].variables["RETENTION_DAYS"] == "30"
    error_message = "Default retention should be 30 days."
  }

  assert {
    condition     = aws_scheduler_schedule.daily.schedule_expression_timezone == "Asia/Kolkata"
    error_message = "The schedule should run in IST, as documented."
  }
}

run "retention_is_scoped_to_the_prefixes_given" {
  command = plan

  variables {
    log_group_prefixes = ["/aws/lambda/", "/ecs/"]
    dry_run            = false
  }

  assert {
    condition     = aws_lambda_function.fn.environment[0].variables["PREFIXES"] == "/aws/lambda/,/ecs/"
    error_message = "The function should be told exactly the prefixes to sweep."
  }

  assert {
    condition = alltrue(flatten([
      for s in data.aws_iam_policy_document.fn.statement :
      s.sid != "SetRetention" ? [true] : [
        for r in s.resources : endswith(r, ":log-group:/aws/lambda/*") || endswith(r, ":log-group:/ecs/*")
      ]
    ]))
    error_message = "PutRetentionPolicy must be limited to the named prefixes, never every log group."
  }
}

run "rejects_a_retention_cloudwatch_cannot_store" {
  command = plan

  variables {
    retention_days = 45
  }

  expect_failures = [var.retention_days]
}

run "rejects_an_empty_prefix_list" {
  command = plan

  variables {
    log_group_prefixes = []
  }

  expect_failures = [var.log_group_prefixes]
}
