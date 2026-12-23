variable "project" {
  description = "Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens)."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.project))
    error_message = "Use 2-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Which environment this is: production, staging or development."
  type        = string
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Use production, staging or development."
  }
}

variable "owner" {
  description = "Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag."
  type        = string
}

variable "cost_centre" {
  description = "Cost centre or budget line for the CostCentre tag, e.g. engineering."
  type        = string
  default     = "engineering"
}

variable "retention_days" {
  description = "Retention to give log groups that have none. Logs older than this are then deleted by CloudWatch."
  type        = number
  default     = 30
  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.retention_days)
    error_message = "Use a value CloudWatch accepts: 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288 or 3653."
  }
}

variable "log_group_prefixes" {
  description = "Only log groups whose names start with one of these, e.g. [\"/aws/lambda/\", \"/ecs/\"]. [\"\"] means every log group in the region."
  type        = list(string)
  default     = [""]
  validation {
    # An empty list would leave the function's IAM policy with no resources and fail at apply.
    condition     = length(var.log_group_prefixes) > 0
    error_message = "Give at least one prefix. Use [\"\"] for every log group in the region."
  }
}

variable "dry_run" {
  description = "Only report which log groups would get a retention (in the function's log), change nothing. Set false to apply."
  type        = bool
  default     = true
}

variable "schedule" {
  description = "When the sweep runs (EventBridge Scheduler expression, Asia/Kolkata time)."
  type        = string
  default     = "cron(0 3 * * ? *)"
  validation {
    condition     = can(regex("^(cron|rate|at)\\(.+\\)$", var.schedule))
    error_message = "Use an EventBridge Scheduler expression: cron(...), rate(...) or at(...)."
  }
}

variable "extra_tags" {
  description = "More tags to add to everything this kit creates."
  type        = map(string)
  default     = {}
}
