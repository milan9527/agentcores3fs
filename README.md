# AgentCore Runtime with S3 Persistent Storage

This project demonstrates an Amazon Bedrock AgentCore Runtime agent that uses S3 as a persistent file system for session data storage, with support for cross-session data access.

## Agent Information

- **Agent Name**: `s3_storage_agent`
- **Agent ARN**: `arn:aws:bedrock-agentcore:us-east-1:632930644527:runtime/s3_storage_agent-zzJYl2HN5A`
- **S3 Bucket**: `agentcore-session-storage-1771399627`
- **Region**: `us-east-1`
- **Memory**: Disabled (S3-only storage)

## Features

- ✅ Session management with unique session IDs
- ✅ S3 as persistent storage backend
- ✅ Chat with conversation history
- ✅ Write custom data structures
- ✅ Read complete session state
- ✅ **Cross-session data access** - Read data from other sessions
- ✅ **Session discovery** - List all available sessions
- ✅ Automatic session state persistence
- ✅ JSON-based data storage
- ✅ Access logging and audit trail
- ✅ No AgentCore Memory required

## Supported Actions

| Action | Description | Use Case |
|--------|-------------|----------|
| `chat` | Conversational interface with history | Interactive conversations |
| `write` | Store custom data structures | Save user preferences, state |
| `read` | Retrieve own session data | Get conversation history |
| `read_other` | Read another session's data | Shared data, collaboration |
| `list_sessions` | List all available sessions | Discovery, auditing |

## Quick Start

### 1. Create S3 Bucket

```bash
# Create a bucket for session storage
aws s3 mb s3://agentcore-session-storage --region us-east-1

# Or use an existing bucket by updating the S3_BUCKET variable in agent.py
```

### 2. Update Configuration

Edit `agent.py` and set your S3 bucket name:

```python
S3_BUCKET = "your-bucket-name"  # Change this
```

### 3. Install AgentCore CLI

```bash
pip install bedrock-agentcore-starter-toolkit
```

### 4. Configure the Agent

```bash
agentcore configure --entrypoint agent.py --name s3_storage_agent --disable-memory --non-interactive
```

This creates a `.bedrock_agentcore.yaml` configuration file.

### 5. Deploy to AWS

```bash
agentcore launch
```

### 6. Add S3 Permissions

```bash
# Update the IAM policy with your bucket name in iam-policy.json
aws iam put-role-policy \
  --role-name AmazonBedrockAgentCoreSDKRuntime-us-east-1-XXXXXXXX \
  --policy-name S3SessionStoragePolicy \
  --policy-document file://iam-policy.json
```

### 7. Test It

```bash
# Quick test
./test_quick.sh

# Or manually
SESSION_ID="test-$(uuidgen | tr '[:upper:]' '[:lower:]')"
agentcore invoke '{"action": "chat", "message": "Hello!"}' \
  --session-id "$SESSION_ID" --agent s3_storage_agent
```

## Usage Examples

### Generate Session ID

Session IDs must be at least 33 characters long:

```bash
SESSION_ID="session-$(uuidgen | tr '[:upper:]' '[:lower:]')"
```

### 1. Chat with Session History

```bash
# Start a conversation
agentcore invoke '{"action": "chat", "message": "Hello, AgentCore!"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent

# Continue the conversation (session persisted in S3)
agentcore invoke '{"action": "chat", "message": "How are you?"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent
```

**Response:**
```json
{
  "action": "chat",
  "session_id": "session-...",
  "response": "Message 1: You said 'Hello, AgentCore!'",
  "message_count": 1,
  "s3_location": "s3://bucket/sessions/session-....json"
}
```

### 2. Write Custom Data to S3

```bash
agentcore invoke '{
  "action": "write",
  "message": "Saving user preferences",
  "data": {
    "theme": "dark",
    "language": "en",
    "notifications": true
  }
}' --session-id "$SESSION_ID" --agent s3_storage_agent
```

**Response:**
```json
{
  "action": "write",
  "session_id": "session-...",
  "message": "Data written to S3 successfully",
  "message_count": 2
}
```

### 3. Read Session Data from S3

```bash
agentcore invoke '{"action": "read"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent
```

**Response:**
```json
{
  "action": "read",
  "session_id": "session-...",
  "data": {
    "session_id": "session-...",
    "messages": [...],
    "created_at": "2026-02-18T08:00:00.000000",
    "last_updated": "2026-02-18T08:05:00.000000",
    "message_count": 2
  },
  "message": "Session data retrieved from S3"
}
```

### 4. Cross-Session Data Access

Read data from another session:

```bash
# List all available sessions
agentcore invoke '{"action": "list_sessions"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent

# Read data from another session
agentcore invoke '{"action": "read_other", "target_session_id": "other-session-id"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent
```

**Response:**
```json
{
  "action": "read_other",
  "session_id": "your-session-id",
  "target_session_id": "other-session-id",
  "target_data": {
    "session_id": "other-session-id",
    "messages": [...],
    "message_count": 5
  },
  "message": "Successfully read data from session other-session-id"
}
```

### 5. List All Sessions

```bash
agentcore invoke '{"action": "list_sessions"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent
```

**Response:**
```json
{
  "action": "list_sessions",
  "session_id": "your-session-id",
  "total_sessions": 10,
  "sessions": [
    {
      "session_id": "session-1",
      "size": 1024,
      "last_modified": "2026-02-18T08:00:00+00:00"
    }
  ],
  "message": "Found 10 sessions in S3"
}
```

## Use Cases

### 1. Shared Configuration Repository

```bash
# Config session stores shared settings
agentcore invoke '{"action": "write", "message": "API config", "data": {"api_url": "https://api.example.com", "timeout": 30}}' \
  --session-id "config-session-..." --agent s3_storage_agent

# Worker sessions read the config
agentcore invoke '{"action": "read_other", "target_session_id": "config-session-..."}' \
  --session-id "worker-session-..." --agent s3_storage_agent
```

### 2. Multi-User Collaboration

```bash
# Alice shares project data
agentcore invoke '{"action": "write", "message": "Project update", "data": {"status": "in-progress", "tasks": [...]}}' \
  --session-id "alice-project-..." --agent s3_storage_agent

# Bob reads Alice's project
agentcore invoke '{"action": "read_other", "target_session_id": "alice-project-..."}' \
  --session-id "bob-session-..." --agent s3_storage_agent
```

### 3. Session Auditing

```bash
# List all sessions for audit
agentcore invoke '{"action": "list_sessions"}' \
  --session-id "audit-session-..." --agent s3_storage_agent

# Audit specific session
agentcore invoke '{"action": "read_other", "target_session_id": "user-session-..."}' \
  --session-id "audit-session-..." --agent s3_storage_agent
```

## Testing

We provide multiple test scripts to validate all operations:

| Script | Duration | Description |
|--------|----------|-------------|
| `test_quick.sh` | ~10s | Quick smoke test (chat, write, read) |
| `test_s3_agent.sh` | ~30s | Comprehensive test suite |
| `test_s3_operations.py` | ~20s | Python test with S3 verification |
| `test_advanced.sh` | ~60s | Advanced real-world scenarios |
| `test_cross_session.sh` | ~45s | Cross-session access testing |
| `demo_cross_session.sh` | ~10s | Simple cross-session demo |

```bash
# Quick validation
./test_quick.sh

# Full test suite
./test_s3_agent.sh

# Cross-session demo
./demo_cross_session.sh
```

See [TESTING.md](TESTING.md) for detailed testing documentation.

## S3 Storage Structure

Data is stored in S3 with the following structure:

```
s3://agentcore-session-storage-1771399627/
└── sessions/
    ├── session-1.json
    ├── session-2.json
    └── session-3.json
```

### Session File Format

Each session file contains:

```json
{
  "session_id": "session-id",
  "messages": [
    {
      "timestamp": "2026-02-18T10:30:00.000Z",
      "role": "user",
      "content": "Hello!"
    },
    {
      "timestamp": "2026-02-18T10:30:01.000Z",
      "role": "assistant",
      "content": "Message 1: You said 'Hello!'"
    },
    {
      "timestamp": "2026-02-18T10:31:00.000Z",
      "message": "Custom data",
      "data": {
        "key": "value"
      }
    },
    {
      "timestamp": "2026-02-18T10:32:00.000Z",
      "action": "read_other",
      "target_session_id": "other-session",
      "note": "Accessed data from session other-session"
    }
  ],
  "created_at": "2026-02-18T10:30:00.000Z",
  "last_updated": "2026-02-18T10:32:00.000Z",
  "message_count": 3
}
```

### Verify S3 Data

```bash
# List all sessions
aws s3 ls s3://agentcore-session-storage-1771399627/sessions/

# Download and view session
aws s3 cp s3://agentcore-session-storage-1771399627/sessions/$SESSION_ID.json - | python3 -m json.tool

# Count total sessions
aws s3 ls s3://agentcore-session-storage-1771399627/sessions/ | wc -l
```

## IAM Permissions

Your AgentCore execution role needs these S3 permissions (see `iam-policy.json`):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::agentcore-session-storage-1771399627",
        "arn:aws:s3:::agentcore-session-storage-1771399627/*"
      ]
    }
  ]
}
```

Apply the policy:

```bash
aws iam put-role-policy \
  --role-name AmazonBedrockAgentCoreSDKRuntime-us-east-1-XXXXXXXX \
  --policy-name S3SessionStoragePolicy \
  --policy-document file://iam-policy.json
```

## Monitoring & Observability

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

## Commands Reference

```bash
# Configure agent
agentcore configure --entrypoint agent.py --name s3_storage_agent --disable-memory --non-interactive

# Deploy to AWS
agentcore launch

# Update existing deployment
agentcore launch --auto-update-on-conflict

# Invoke agent
agentcore invoke '{"action": "chat", "message": "Hello"}' --session-id "$SESSION_ID" --agent s3_storage_agent

# Check status
agentcore status --agent s3_storage_agent

# Stop a session
agentcore stop-session --session-id "$SESSION_ID" --agent s3_storage_agent

# Destroy deployment
agentcore destroy --agent s3_storage_agent
```

## Troubleshooting

### S3 Access Denied

**Cause**: Missing S3 permissions on execution role

**Solution**:
```bash
aws iam put-role-policy \
  --role-name AmazonBedrockAgentCoreSDKRuntime-us-east-1-XXXXXXXX \
  --policy-name S3SessionStoragePolicy \
  --policy-document file://iam-policy.json
```

### Bucket Not Found

**Cause**: Bucket name mismatch

**Solution**: Verify the bucket name in `agent.py` matches your actual S3 bucket

### Session ID Too Short

**Cause**: Session IDs must be 33+ characters

**Solution**: Use UUID-based session IDs:
```bash
SESSION_ID="session-$(uuidgen | tr '[:upper:]' '[:lower:]')"
```

### Session Not Persisting

**Cause**: S3 write errors

**Solution**: Check CloudWatch logs:
```bash
aws logs tail /aws/bedrock-agentcore/runtimes/s3_storage_agent-zzJYl2HN5A-DEFAULT \
  --since 5m
```

### Target Session Not Found (read_other)

**Cause**: Target session doesn't exist or is empty

**Solution**: Use `list_sessions` to verify available sessions first

## Documentation

- **[README.md](README.md)** - This file, main documentation
- **[TESTING.md](TESTING.md)** - Comprehensive testing guide
- **[CROSS_SESSION_ACCESS.md](CROSS_SESSION_ACCESS.md)** - Cross-session features
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - Command cheat sheet
- **[PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)** - Project overview
- **[INDEX.md](INDEX.md)** - File navigation guide

## Next Steps & Enhancements

- [ ] Add S3 encryption at rest for sensitive data
- [ ] Implement session expiration and cleanup policies
- [ ] Add access control and permissions system
- [ ] Use DynamoDB for faster session lookups
- [ ] Implement session search and filtering
- [ ] Add session metadata (owner, tags, timestamps)
- [ ] Create session analytics dashboard
- [ ] Add cross-region session replication
- [ ] Integrate with AgentCore Memory for semantic search
- [ ] Implement rate limiting per session

## Resources

- **[AgentCore Documentation](https://aws.github.io/bedrock-agentcore-starter-toolkit/)** - Official docs
- **[Session Management Example](https://aws.github.io/bedrock-agentcore-starter-toolkit/examples/session-management.md)** - Session patterns
- **[S3 Boto3 Documentation](https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/s3.html)** - S3 Python SDK
- **[CloudWatch Dashboard](https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#gen-ai-observability/agent-core)** - Observability

## Project Files

- `agent.py` - Main agent implementation
- `requirements.txt` - Python dependencies
- `iam-policy.json` - IAM policy template
- `test_*.sh` - Test scripts
- `test_s3_operations.py` - Python tests
- `*.md` - Documentation files

---

**Agent Status**: ✅ Running  
**Last Updated**: 2026-02-18  
**Version**: 1.1 (with cross-session access)
