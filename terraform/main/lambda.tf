# For Custom VPC
# resource "aws_security_group" "lambda_sg" {
#   name   = "${var.APP_IDENT}_lambda_sg"
#   vpc_id = data.aws_vpc.selected.id

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
# }

# Created here so logs expire. Lambda would otherwise create it with no expiry.
resource "aws_cloudwatch_log_group" "lambda_log_group" {
  name              = "/aws/lambda/${var.APP_IDENT}"
  retention_in_days = var.LOG_RETENTION_DAYS
}

resource "aws_lambda_function" "lambda_function" {
  depends_on = [null_resource.push_image, aws_cloudwatch_log_group.lambda_log_group]
  function_name = var.APP_IDENT
  role          = aws_iam_role.lambda_exec.arn
  package_type  = "Image"
  image_uri = "${aws_ecr_repository.ecr_repository.repository_url}:${null_resource.push_image.triggers.code_hash}"
  timeout = var.APP_TIMEOUT
  memory_size = var.APP_MEMORY
  architectures = [var.CPU_ARCHITECTURE == "ARM64" ? "arm64" : "x86_64"]

  # For Custom VPC
  # Note: Use the vpc setting here if you need access to private resources like RDS
  #       instances but note that accessing general internet resources will not work
  #       unless your VPC has a NAT setup.
  # vpc_config {
  #   subnet_ids         = data.aws_subnets.private.ids
  #   security_group_ids = [aws_security_group.lambda_sg.id]
  # }

  environment {
    variables = {
      ENVIRONMENT = var.ENVIRONMENT,
      APP_IDENT = var.APP_IDENT
    }
  }
}

resource "aws_iam_role" "lambda_exec" {
  name = "${var.APP_IDENT}_lambda_exec_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Principal = {
          Service = "lambda.amazonaws.com",
        },
        Effect = "Allow",
      },
    ],
  })
}

resource "aws_iam_role_policy_attachment" "lambda_exec_policy" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Permissions for the function itself. Add only what the code uses, on named resources.
resource "aws_iam_policy" "lambda_policy" {
  name = "${var.APP_IDENT}_Policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        # PutMetricData does not support resource-level permissions.
        Effect   = "Allow"
        Action   = ["cloudwatch:PutMetricData"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cloudwatch_put_metric_policy_attachment" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

# For Lambda deployed in a VPC: uncomment together with vpc_config above, so Lambda can manage
# the function's network interfaces. Not needed (and not granted) otherwise.
# resource "aws_iam_role_policy_attachment" "lambda_vpc_access" {
#   role       = aws_iam_role.lambda_exec.name
#   policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
# }
