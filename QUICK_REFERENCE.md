# Quick Reference Card

## Agent Info
```
Name: s3_storage_agent
ARN:  arn:aws:bedrock-agentcore:us-east-1:632930644527:runtime/s3_storage_agent-zzJYl2HN5A
S3:   s3://agentcore-session-storage-1771399627/sessions/
```

## Generate Session ID
```bash
SESSION_ID="session-$(uuidgen | tr '[:upper:]' '[:lower:]')"
```

## Invoke Actions

### Chat
```bash
agentcore invoke '{"action": "chat", "message": "Hello!"}' \
  --session-id "$SESSION_ID" --agent s3_storage_agent
```

### Write
```bash
agentcore invoke '{"action": "write", "message": "note", "data": {"key": "value"}}' \
  --session-id "$SESSION_ID" --agent s3_storage_agent
```

### Read
```bash
agentcore invoke '{"action": "read"}' \
  --session-id "$SESSION_ID" --agent s3_storage_agent
```

### Read Other Session
```bash
agentcore invoke '{"action": "read_other", "target_session_id": "other-session-id"}' \
  --session-id "$SESSION_ID" --agent s3_storage_agent
```

### List Sessions
```bash
agentcore invoke '{"action": "list_sessions"}' \
  --session-id "$SESSION_ID" --agent s3_storage_agent
```

## Test Scripts
```bash
./test_quick.sh           # 10 sec - Quick validation
./test_s3_agent.sh        # 30 sec - Comprehensive
python3 test_s3_operations.py  # 20 sec - Python
./test_advanced.sh        # 60 sec - Advanced scenarios
```

## S3 Operations
```bash
# List sessions
aws s3 ls s3://agentcore-session-storage-1771399627/sessions/

# View session
aws s3 cp s3://agentcore-session-storage-1771399627/sessions/$SESSION_ID.json - | python3 -m json.tool

# Delete session
aws s3 rm s3://agentcore-session-storage-1771399627/sessions/$SESSION_ID.json
```

## Monitoring
```bash
# Status
agentcore status --agent s3_storage_agent

# Logs
aws logs tail /aws/bedrock-agentcore/runtimes/s3_storage_agent-zzJYl2HN5A-DEFAULT \
  --log-stream-name-prefix "2026/02/18/[runtime-logs" --follow

# Dashboard
open "https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#gen-ai-observability/agent-core"
```

## Common Issues

### Session ID too short
```bash
# ✗ Bad
--session-id "test"

# ✓ Good (33+ chars)
--session-id "session-$(uuidgen | tr '[:upper:]' '[:lower:]')"
```

### S3 Access Denied
```bash
aws iam put-role-policy \
  --role-name AmazonBedrockAgentCoreSDKRuntime-us-east-1-f92dc83436 \
  --policy-name S3SessionStoragePolicy \
  --policy-document file://iam-policy.json
```

## Response Formats

### Chat Response
```json
{
  "action": "chat",
  "session_id": "...",
  "response": "Message 1: You said '...'",
  "message_count": 1,
  "s3_location": "s3://..."
}
```

### Write Response
```json
{
  "action": "write",
  "session_id": "...",
  "message": "Data written to S3 successfully",
  "message_count": 2
}
```

### Read Response
```json
{
  "action": "read",
  "session_id": "...",
  "data": {
    "session_id": "...",
    "messages": [...],
    "created_at": "...",
    "last_updated": "...",
    "message_count": 2
  },
  "message": "Session data retrieved from S3"
}
```

## Files
- `agent.py` - Main agent code
- `requirements.txt` - Dependencies
- `README.md` - Full documentation
- `TESTING.md` - Testing guide
- `PROJECT_SUMMARY.md` - Project overview
- `test_*.sh` - Test scripts
- `test_s3_operations.py` - Python tests
- `iam-policy.json` - IAM policy

## Deployment
```bash
# Configure
agentcore configure --entrypoint agent.py --name s3_storage_agent --disable-memory --non-interactive

# Deploy
agentcore launch

# Update
agentcore launch --auto-update-on-conflict

# Destroy
agentcore destroy --agent s3_storage_agent
```
