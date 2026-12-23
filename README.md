# CloudWatch log retention

A CoverOps Marketplace kit. CloudWatch keeps logs forever unless a log group has a retention period, and most Lambda and ECS log groups are created without one. This kit gives every log group that has none the retention you choose, every day, so new ones are covered too. Terraform ≥ 1.6 or OpenTofu ≥ 1.6, AWS provider 6.x. Apache 2.0.

> Status: **v0.2.0, tested on 2026-12-17**: applied, re-planned with no changes and destroyed on a sandbox AWS account (ap-south-1), nothing left behind. From v0.2.0 the kit only reports by default (`dry_run = true`); set `dry_run = false` to change anything. Run `terraform plan` before you apply it to your account.

## What it creates

| Resource | Why | Cost |
|---|---|---|
| Lambda function (Python, arm64, 128 MB) that sets retention where none is set | Covers log groups created later, by anyone | Free tier (one short run a day) |
| EventBridge Scheduler schedule, daily at 03:00 IST | Runs the sweep | Free |
| IAM roles for the function and the schedule | The function may list log groups and set retention, nothing else | Free |
| CloudWatch log group for the function, 30 days | Its own log, with what it changed | Free tier |

**Estimated monthly cost: ₹0** (estimate, at AWS list prices). Runs once a day for seconds. The saving is CloudWatch log storage, at US$0.03 per GB a month list price (more in some regions).

## Mandatory tags
The kit's `tags` output is `Project`, `Environment`, `Owner`, `CostCentre`, `ManagedBy` and `Kit`. Put the same tags in your provider's `default_tags` (see the example) so everything you create carries them. The CoverOps Platform reads these tags to say who owns each rupee.

## Use

```hcl
module "log_retention" {
  source = "github.com/Cover-Ops/terraform-aws-log-retention?ref=v0.2.0"

  project        = "acme"
  environment    = "production"
  owner          = "platform@acme.example"
  retention_days = 30
  dry_run        = false # the default (true) only reports; see Good to know
}
```

Full example: [`examples/basic`](examples/basic).

## Inputs

| Name | Description | Default |
|---|---|---|
| `project` | Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens). | required |
| `environment` | Which environment this is: production, staging or development. | required |
| `owner` | Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag. | required |
| `cost_centre` | Cost centre or budget line for the CostCentre tag, e.g. engineering. | `engineering` |
| `retention_days` | Retention to give log groups that have none. Logs older than this are then deleted by CloudWatch. | `30` |
| `log_group_prefixes` | Only log groups whose names start with one of these, e.g. ["/aws/lambda/", "/ecs/"]. [""] means every log group in the region. | `[""]` |
| `dry_run` | Only report which log groups would get a retention (in the function's log), change nothing. Set `false` to apply. | `true` |
| `schedule` | When the sweep runs (EventBridge Scheduler expression, Asia/Kolkata time). | `cron(0 3 * * ? *)` |
| `extra_tags` | More tags to add to everything this kit creates. | `{}` |

## Outputs

| Name | Description |
|---|---|
| `tags` | The mandatory tags. Pass them to your provider's `default_tags` so everything you build carries them. |
| `function_name` | The sweep function. Run it once by hand (Test in the Lambda console) to apply the retention now. |

## Tests

`terraform test` runs plan-only checks: no account, no credentials, nothing created. The AWS provider is real but gets dummy credentials and an overridden account id, so the IAM statements the tests assert on are the ones the provider would really write. The tests need Terraform 1.11 or later; the module itself needs only 1.6. `python test_logretention.py` checks which log groups the sweep would pick.

## Good to know
- **Logs older than the retention are deleted by CloudWatch soon after it is set.** Export anything you must keep first, or start with a longer `retention_days`.
- **By default (`dry_run = true`) it changes nothing**: the function only writes in its log which groups it would change (`would_set`). Read that, then set `dry_run = false` and apply again.
- Use `log_group_prefixes` to cover only some groups, e.g. `["/aws/lambda/", "/ecs/"]`.
- It works in the region it is applied in. Apply it once per region you use.
- Run it now instead of waiting for 03:00: open the function in the Lambda console and press Test.

## Support
Open an issue on GitHub. Want CoverOps engineers to apply it for you? See the setup service on marketplace.coverops.dev.
