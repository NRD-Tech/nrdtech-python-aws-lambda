# Alarm text only, nothing sensitive. The free AWS-managed key (alias/aws/sns) must not be used
# here: CloudWatch cannot publish through it, so alarms would silently stop arriving.
#trivy:ignore:AWS-0095
resource "aws_sns_topic" "sns_topic" {
  name = "${var.APP_IDENT}-alerts"
}

# Add a CloudWatch alarm for Lambda function failures
resource "aws_cloudwatch_metric_alarm" "failure_metric_alarm" {
  count = var.ENVIRONMENT == "prod" ? 1 : 0
  alarm_name          = "${var.APP_IDENT}-failure-alarm"
  alarm_description   = "Alarm when ${var.APP_IDENT} encounters any failures"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1  # Trigger after 1 evaluation period
  datapoints_to_alarm = 1  # Alarm if at least 1 failure is detected
  threshold           = 0  # Threshold for failures is >0
  alarm_actions       = [aws_sns_topic.sns_topic.arn]
  treat_missing_data  = "notBreaching"

  metric_query {
    id = "e1"
    metric {
      metric_name = "Errors"
      namespace   = "AWS/Lambda"
      period      = 60  # 1-minute granularity
      stat        = "Sum"
      dimensions = {
        FunctionName = aws_lambda_function.lambda_function.function_name
      }
    }
    return_data = true
  }
}

resource "aws_sns_topic_subscription" "alerts_email" {
  count = var.ENVIRONMENT == "prod" && var.ALERT_EMAIL != "" ? 1 : 0

  topic_arn = aws_sns_topic.sns_topic.arn
  protocol  = "email"
  endpoint  = var.ALERT_EMAIL
}
