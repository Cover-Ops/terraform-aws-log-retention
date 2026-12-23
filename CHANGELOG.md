# Changelog

Semantic versions. Every release lists its sandbox test result.

## Unreleased

- `log_group_prefixes` must name at least one prefix. An empty list used to leave the function's IAM policy with no resources and fail at apply.
- `schedule` must be a `cron(...)`, `rate(...)` or `at(...)` expression.
- `terraform test`: plan-only checks that the sweep still ships in dry run and that `logs:PutRetentionPolicy` stays limited to the prefixes given. No AWS account needed.
- Not sandbox-tested since 0.2.0; no resource arguments changed.

## 0.2.0 (2026-12-17)
- **Behaviour change:** `dry_run` now defaults to `true`, so a fresh apply only reports. Set `dry_run = false` to give log groups a retention (and let CloudWatch delete older logs). If you used 0.1.0 without setting `dry_run`, add `dry_run = false` to keep it working.
- In a dry run the function's log lists the groups it would change (`would_set`), not just a count.
- Sandbox test: **passed 2026-12-17** (AWS ap-south-1: apply, re-plan with no changes, destroy, nothing left).

## 0.1.0 (2026-11-18)
- First release: Every log group with no retention gets one (30 days by default), now and as new ones appear. Retention someone already set is never changed.
- Sandbox test: **passed 2026-11-18** (AWS ap-south-1: apply, re-plan with no changes, destroy, nothing left).
