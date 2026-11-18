output "tags" {
  description = "The mandatory tags. Pass them to your provider's default_tags so everything you build carries them."
  value       = local.tags
}

output "function_name" {
  description = "The sweep function. Run it once by hand (Test in the Lambda console) to apply the retention now."
  value       = aws_lambda_function.fn.function_name
}
