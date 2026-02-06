# Task 9: Observability with CloudWatch

## Overview
This project adds production-grade observability to an AWS Lambda Telegram bot using Terraform and Python. It implements structured JSON logging, log retention policies, and automated error alerting.

## Observability Implementation
* Log Format: Structured JSON logging implemented via Python json.dumps for automated CloudWatch parsing.
* Fields Captured: level, timestamp, request_id, user_id, command, outcome, and stack_trace.
* Retention Policy: Managed via Terraform; logs are retained for 14 days to ensure cost-efficiency.
* Metric Filter: Pattern { $.level = "ERROR" } extracts error counts from structured logs.
* Alarm Threshold: Configured to trigger if ≥ 1 error occurs within any 1-minute evaluation period.
* Monitoring: Real-time observability is achieved through the CloudWatch Metrics dashboard and Alarm History.

## How to Verify
1.  Success Logs: Send any message (e.g., "Hello") to the bot. View CloudWatch Logs to see the JSON structure with "outcome": "SUCCESS".
2.  Error Alarm: Send the command /error to the bot. This triggers an intentional exception.
3.  Alarm State: View the "Task9-Error-Alarm" in CloudWatch. It will transition to the ALARM state within 1 minute.