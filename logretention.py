"""CoverOps kit aws-log-retention: give log groups with no retention ("never expire") a retention period.

Env: RETENTION_DAYS (int), PREFIXES (comma-separated; empty = every log group), DRY_RUN ("true" = report only).
Never shortens or changes a retention someone already set.
"""
import json
import os

import boto3


def to_set(groups, prefixes):
    """Names of the log groups that have no retention and match one of the prefixes."""
    return [g["logGroupName"] for g in groups
            if "retentionInDays" not in g and any(g["logGroupName"].startswith(p) for p in prefixes)]


def handler(event, context):
    days = int(os.environ["RETENTION_DAYS"])
    prefixes = [p for p in os.environ.get("PREFIXES", "").split(",")] or [""]
    dry = os.environ.get("DRY_RUN") == "true"
    logs = boto3.client("logs")
    groups = []
    for prefix in set(prefixes):
        kw = {"logGroupNamePrefix": prefix} if prefix else {}
        for page in logs.get_paginator("describe_log_groups").paginate(**kw):
            groups += page["logGroups"]
    names = sorted(set(to_set(groups, prefixes)))
    failed = []
    for name in names:
        if dry:
            continue
        try:
            logs.put_retention_policy(logGroupName=name, retentionInDays=days)
        except Exception as e:  # keep going; report at the end
            failed.append(f"{name}: {type(e).__name__}")
    print(json.dumps({"retention_days": days, "dry_run": dry, "set": 0 if dry else len(names) - len(failed),
                      "would_set" if dry else "names": names, "failed": failed}))
    if failed:
        raise RuntimeError(f"{len(failed)} log groups not updated")
    return {"set": names}
