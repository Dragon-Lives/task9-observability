import json
import logging
import traceback
import time
import os
import urllib.request

# SETUP LOGGING
logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    # Base log structure
    log_base = {
        "timestamp": time.strftime('%Y-%m-%dT%H:%M:%SZ', time.gmtime()),
        "request_id": context.aws_request_id,
        "level": "INFO",
        "outcome": "PENDING"
    }

    try:
        # PARSE INPUT
        body = json.loads(event.get('body', '{}'))
        message = body.get('message', {})
        chat_id = message.get('chat', {}).get('id')
        text = message.get('text', '')
        
        # Add user context to logs
        log_base.update({
            "user_id": message.get('from', {}).get('id', 'unknown'),
            "command": text
        })

        # --- TRIGGER ERROR FOR ASSIGNMENT ---
        if text == "/error":
            raise Exception("Intentional Failure for Task 9 Observation")

        # ECHO LOGIC
        if chat_id:
            reply_text = f"Observability Bot: Received '{text}'"
            send_telegram_message(chat_id, reply_text)

        # LOG SUCCESS
        log_base.update({"outcome": "SUCCESS", "message": "Processed successfully"})
        logger.info(json.dumps(log_base))
        
        return {"statusCode": 200, "body": "OK"}

    except Exception as e:
        # LOG ERROR (Triggers Alarm)
        log_base.update({
            "level": "ERROR",
            "outcome": "FAILURE",
            "error_details": str(e),
            "stack_trace": traceback.format_exc()
        })
        logger.error(json.dumps(log_base))
        
        return {"statusCode": 500, "body": "Error"}

def send_telegram_message(chat_id, text):
    token = os.environ.get('TELEGRAM_TOKEN')
    if not token:
        return
        
    url = f"https://api.telegram.org/bot{token}/sendMessage"
    payload = {"chat_id": chat_id, "text": text}
    data = json.dumps(payload).encode('utf-8')
    
    req = urllib.request.Request(url, data=data, headers={'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(req) as response:
            return response.read()
    except Exception as e:
        print(f"Failed to send message: {e}")