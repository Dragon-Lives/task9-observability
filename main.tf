provider "aws" {
  region = "us-east-1"
}

# 1. ZIP THE CODE AUTOMATICALLY
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda_function.py"
  output_path = "lambda_function.zip"
}

# 2. FIND EXISTING LAB ROLE
data "aws_iam_role" "lab_role" {
  name = "LabRole"
}

# 3. CREATE LAMBDA
resource "aws_lambda_function" "observability_bot" {
  function_name = "task9-observability-bot"
  filename      = data.archive_file.lambda_zip.output_path
  role          = data.aws_iam_role.lab_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.9"
  timeout       = 10

  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  environment {
    variables = {
      TELEGRAM_TOKEN = "8219270553:AAEMWnGgt5Qf4nf0D-zZx3IWCx-ltrYh5Js" 
    }
  }
}

# 4. LOG GROUP (Retention: 14 Days)
resource "aws_cloudwatch_log_group" "bot_logs" {
  name              = "/aws/lambda/${aws_lambda_function.observability_bot.function_name}"
  retention_in_days = 14
}

# 5. METRIC FILTER (The Sensor)
resource "aws_cloudwatch_log_metric_filter" "error_filter" {
  name           = "ErrorFilter"
  pattern        = "{ $.level = \"ERROR\" }"
  log_group_name = aws_cloudwatch_log_group.bot_logs.name

  metric_transformation {
    name      = "ErrorCount"
    namespace = "Task9Bot"
    value     = "1"
  }
}

# 6. ALARM (The Siren)
resource "aws_cloudwatch_metric_alarm" "error_alarm" {
  alarm_name          = "Task9-Error-Alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = "1"
  metric_name         = "ErrorCount"
  namespace           = "Task9Bot"
  period              = "60"  # 1 Minute
  statistic           = "Sum"
  threshold           = "1"
  alarm_description   = "Triggers on bot error"
  treat_missing_data  = "notBreaching"
}

# 7. FUNCTION URL (Public access for Telegram)
resource "aws_lambda_function_url" "bot_url" {
  function_name      = aws_lambda_function.observability_bot.function_name
  authorization_type = "NONE"
}

output "webhook_url" {
  value = aws_lambda_function_url.bot_url.function_url
}