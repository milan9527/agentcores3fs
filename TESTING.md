# AgentCore Runtime S3 Storage - Testing Guide

## Overview

This guide covers testing the AgentCore Runtime agent (`s3_storage_agent`) that uses S3 as persistent storage for session data.

## Agent Details

- **Agent Name**: `s3_storage_agent`
- **Agent ARN**: `arn:aws:bedrock-agentcore:us-east-1:632930644527:runtime/s3_storage_agent-zzJYl2HN5A`
- **S3 Bucket**: `agentcore-session-storage-1771399627`
- **Region**: `us-east-1`
- **Memory**: Disabled (using S3 only)

## Test Scripts

### 1. Quick Test (`test_quick.sh`)

Fast validation of basic S3 operations.

```bash
./test_quick.sh
```

**What it tests:**
- Chat action (single message)
- Write action (custom data)
- Read action (retrieve session)

**Duration**: ~10 seconds

### 2. Comprehensive Test (`test_s3_agent.sh`)

Full test suite covering all features and edge cases.

```bash
./test_s3_agent.sh
```

**What it tests:**
- Multiple chat messages
- Simple and complex data writes
- Session data retrieval
- S3 storage verification
- Session isolation
- Agent status check

**Duration**: ~30-45 seconds

### 3. Python Test (`test_s3_operations.py`)

Programmatic testing with direct S3 verification.

```bash
python3 test_s3_operations.py
```

**What it tests:**
- Agent invocation via subprocess
- Direct S3 read operations
- Session listing
- Sequential message handling
- Data structure validation

**Duration**: ~20-30 seconds

**Requirements:**
```bash
pip install boto3
```

## Manual Testing

### Basic Chat

```bash
SESSION_ID="my-session-$(uuidgen | tr '[:upper:]' '[:lower:]')"

agentcore invoke \
  '{"action": "chat", "message": "Hello!"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent
```

### Write Custom Data

```bash
agentcore invoke \
  '{"action": "write", "message": "Saving data", "data": {"key": "value"}}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent
```

### Read Session Data

```bash
agentcore invoke \
  '{"action": "read"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent
```

## Verify S3 Storage

### List All Sessions

```bash
aws s3 ls s3://agentcore-session-storage-1771399627/sessions/
```

### Download Session Data

```bash
SESSION_ID="your-session-id"
aws s3 cp "s3://agentcore-session-storage-1771399627/sessions/${SESSION_ID}.json" - | python3 -m json.tool
```

### Count Total Sessions

```bash
aws s3 ls s3://agentcore-session-storage-1771399627/sessions/ | wc -l
```

## Session ID Requirements

Session IDs must be:
- At least 33 characters long
- Can contain letters, numbers, hyphens, underscores

**Good examples:**
```bash
# Using UUID
"session-$(uuidgen | tr '[:upper:]' '[:lower:]')"

# Manual
"user-12345-session-2026-02-18-001"
```

**Bad examples:**
```bash
"short-id"           # Too short
"test"               # Too short
```

## Expected Responses

### Chat Action

```json
{
  "action": "chat",
  "session_id": "session-id",
  "response": "Message 1: You said 'Hello!'",
  "message_count": 1,
  "s3_location": "s3://bucket/sessions/session-id.json"
}
```

### Write Action

```json
{
  "action": "write",
  "session_id": "session-id",
  "message": "Data written to S3 successfully",
  "message_count": 2
}
```

### Read Action

```json
{
  "action": "read",
  "session_id": "session-id",
  "data": {
    "session_id": "session-id",
    "messages": [...],
    "created_at": "2026-02-18T07:00:00.000000",
    "last_updated": "2026-02-18T07:05:00.000000",
    "message_count": 2
  },
  "message": "Session data retrieved from S3"
}
```

## S3 Data Structure

Each session is stored as a JSON file:

```
s3://agentcore-session-storage-1771399627/
└── sessions/
    ├── session-1.json
    ├── session-2.json
    └── session-3.json
```

**Session file format:**

```json
{
  "session_id": "session-id",
  "messages": [
    {
      "timestamp": "2026-02-18T07:00:00.000000",
      "role": "user",
      "content": "Hello!"
    },
    {
      "timestamp": "2026-02-18T07:00:01.000000",
      "role": "assistant",
      "content": "Message 1: You said 'Hello!'"
    },
    {
      "timestamp": "2026-02-18T07:01:00.000000",
      "message": "Custom data",
      "data": {
        "key": "value"
      }
    }
  ],
  "created_at": "2026-02-18T07:00:00.000000",
  "last_updated": "2026-02-18T07:01:00.000000",
  "message_count": 2
}
```

## Monitoring

### Check Agent Status

```bash
agentcore status --agent s3_storage_agent
```

### View CloudWatch Logs

```bash
aws logs tail \
  /aws/bedrock-agentcore/runtimes/s3_storage_agent-zzJYl2HN5A-DEFAULT \
  --log-stream-name-prefix "2026/02/18/[runtime-logs" \
  --follow
```

### GenAI Observability Dashboard

[View Dashboard](https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#gen-ai-observability/agent-core)

## Troubleshooting

### Error: "Failed to read session data from S3"

**Cause**: Missing S3 permissions

**Solution**:
```bash
aws iam put-role-policy \
  --role-name AmazonBedrockAgentCoreSDKRuntime-us-east-1-f92dc83436 \
  --policy-name S3SessionStoragePolicy \
  --policy-document file://iam-policy.json
```

### Error: "Invalid length for parameter runtimeSessionId"

**Cause**: Session ID too short (must be 33+ characters)

**Solution**: Use UUID-based session IDs:
```bash
SESSION_ID="session-$(uuidgen | tr '[:upper:]' '[:lower:]')"
```

### Session Not Found in S3

**Possible causes:**
1. Session hasn't been created yet (no messages sent)
2. S3 write failed (check CloudWatch logs)
3. Wrong bucket name

**Debug:**
```bash
# Check if bucket exists
aws s3 ls s3://agentcore-session-storage-1771399627/

# Check CloudWatch logs for errors
aws logs tail /aws/bedrock-agentcore/runtimes/s3_storage_agent-zzJYl2HN5A-DEFAULT \
  --since 5m
```

## Performance Notes

- **First invocation**: ~2-3 seconds (cold start)
- **Subsequent invocations**: ~500ms-1s
- **S3 write latency**: ~100-200ms
- **S3 read latency**: ~50-100ms

## Cleanup

### Stop a Session

```bash
agentcore stop-session --session-id "session-id" --agent s3_storage_agent
```

### Delete Session from S3

```bash
aws s3 rm "s3://agentcore-session-storage-1771399627/sessions/session-id.json"
```

### Destroy Agent

```bash
agentcore destroy --agent s3_storage_agent
```

## Best Practices

1. **Use descriptive session IDs**: Include user ID, timestamp, or purpose
2. **Implement session cleanup**: Delete old sessions periodically
3. **Monitor S3 costs**: Track storage and request costs
4. **Add encryption**: Use S3 encryption for sensitive data
5. **Implement retry logic**: Handle transient S3 errors
6. **Set lifecycle policies**: Auto-delete old sessions after N days

## Next Steps

- Add S3 lifecycle policies for automatic cleanup
- Implement session expiration logic
- Add encryption at rest
- Create session search/query functionality
- Integrate with DynamoDB for faster lookups
- Add session analytics and metrics
