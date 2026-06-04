provider "aws" {
  region = "eu-central-1"
}
 
variable "alert_email" {
  description = "Email address for budget notifications"
  type        = string
}
 
variable "monthly_budget_amount" {
  description = "Monthly budget limit in USD"
  type        = string
  default     = "50"
}
 
resource "aws_sns_topic" "budget_alerts" {
  name = "budget-alerts-tf"
}
 
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.budget_alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}
 
resource "aws_budgets_budget" "monthly" {
  name         = "Monthly-Dev-Budget-TF"
  budget_type  = "COST"
  limit_amount = var.monthly_budget_amount
  limit_unit   = "USD"
  time_unit    = "MONTHLY"
 
  cost_types {
    include_tax          = true
    include_subscription = true
    use_blended          = false
    include_refund       = false
    include_credit       = false
    include_upfront      = true
    include_recurring    = true
    include_support      = true
    include_discount     = true
    use_amortized        = false
  }
 
  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 50
    threshold_type            = "PERCENTAGE"
    notification_type         = "ACTUAL"
    subscriber_sns_topic_arns = [aws_sns_topic.budget_alerts.arn]
  }
 
  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 80
    threshold_type            = "PERCENTAGE"
    notification_type         = "ACTUAL"
    subscriber_sns_topic_arns = [aws_sns_topic.budget_alerts.arn]
  }
 
  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 100
    threshold_type            = "PERCENTAGE"
    notification_type         = "ACTUAL"
    subscriber_sns_topic_arns = [aws_sns_topic.budget_alerts.arn]
  }
 
  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 100
    threshold_type            = "PERCENTAGE"
    notification_type         = "FORECASTED"
    subscriber_sns_topic_arns = [aws_sns_topic.budget_alerts.arn]
  }
}
 
output "sns_topic_arn" {
  value = aws_sns_topic.budget_alerts.arn
}
 
output "budget_name" {
  value = aws_budgets_budget.monthly.name
}