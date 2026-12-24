######################################################
# Triggering Lambda via an SQS Queue
# Active when trigger_type = "sqs"
######################################################

resource "aws_sqs_queue" "lambda_trigger_queue" {
  count = var.trigger_type == "sqs" ? 1 : 0

  name = var.APP_IDENT
  visibility_timeout_seconds = var.APP_TIMEOUT * 6 # AWS guidance: 6x the function timeout

  # Encrypted at rest with an SQS-owned key (AES-256). Stated so it cannot drift off.
  sqs_managed_sse_enabled = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq[0].arn
    maxReceiveCount     = 3
  })
}

resource "aws_sqs_queue" "dlq" {
  count = var.trigger_type == "sqs" ? 1 : 0

  name                      = "${var.APP_IDENT}-dlq"
  message_retention_seconds = 1209600 # 14 days, the maximum: time to notice and replay

  # Encrypted at rest with an SQS-owned key (AES-256). Stated so it cannot drift off.
  sqs_managed_sse_enabled = true
}

resource "aws_lambda_event_source_mapping" "lambda_sqs_trigger" {
  count = var.trigger_type == "sqs" ? 1 : 0

  event_source_arn  = aws_sqs_queue.lambda_trigger_queue[0].arn
  function_name     = aws_lambda_function.lambda_function.function_name
  enabled           = true
  batch_size        = 10
  maximum_batching_window_in_seconds = 1

  # The handler reports which messages failed, so one bad message does not make SQS
  # redeliver the whole batch. The handler must return batchItemFailures.
  function_response_types = ["ReportBatchItemFailures"]
}

resource "aws_iam_policy" "sqs_permissions_policy" {
  count = var.trigger_type == "sqs" ? 1 : 0

  name   = "${var.APP_IDENT}_sqs_permissions"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = aws_sqs_queue.lambda_trigger_queue[0].arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sqs_permissions_policy_attachment" {
  count = var.trigger_type == "sqs" ? 1 : 0

  role       = aws_iam_role.lambda_exec.name
  policy_arn = aws_iam_policy.sqs_permissions_policy[0].arn
}
