# AgentCore Runtime with S3 Persistent Storage

This example demonstrates how to create an Amazon Bedrock AgentCore Runtime session that uses S3 as a persistent file system for reading and writing data.

## Agent Information

- **Agent Name**: `s3_storage_agent`
- **Agent ARN**: `arn:aws:bedrock-agentcore:us-east-1:632930644527:runtime/s3_storage_agent-zzJYl2HN5A`
- **S3 Bucket**: `agentcore-session-storage-1771399627`
- **Region**: `us-east-1`
- **Memory**: Disabled (S3-only storage)

## Features

- Session management with unique session IDs
- S3 as persistent storage backend
- Read, write, and chat operations
- **Cross-session data access** - Read data from other sessions
- **Session discovery** - List all available sessions
- Automatic session state persistence
- JSON-based data storage
- Access logging and audit trail

## Prerequisites

1. AWS CLI configured with credentials
2. Python 3.10 or higher
3. S3 bucket for storage (create one or use existing)
4. IAM permissions for S3 read/write operations

## Setup

### 1. Create S3 Bucket

```bash
# Create a bucket for session storage
aws s3 mb s3://agentcore-session-storage --region us-west-2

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

### 5. Test Locally (Optional)

```bash
# Start local development server
agentcore dev

# In another terminal, test locally
agentcore invoke '{"action": "chat", "message": "Hello!"}' --session-id test-session --local
```

### 6. Deploy to AWS

```bash
agentcore launch
```

## Testing

We provide multiple test scripts to validate S3 operations:

### Quick Test (10 seconds)
```bash
./test_quick.sh
```

### Comprehensive Test (30-45 seconds)
```bash
./test_s3_agent.sh
```

### Python Test (20-30 seconds)
```bash
python3 test_s3_operations.py
```

### Advanced Scenarios (60 seconds)
```bash
./test_advanced.sh
```

See [TESTING.md](TESTING.md) for detailed testing documentation.

## Usage

### Chat with Session History

```bash
# Generate a valid session ID (must be 33+ characters)
SESSION_ID="my-session-$(uuidgen | tr '[:upper:]' '[:lower:]')"

# Start a conversation
agentcore invoke '{"action": "chat", "message": "Hello, AgentCore!"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent

# Continue the conversation (session persisted in S3)
agentcore invoke '{"action": "chat", "message": "How are you?"}' \
  --session-id "$SESSION_ID" \
  --agent s3_storage_agent
```

### Write Custom Data to S3

```bash
agentcore invoke '{
  "action": "write",
  "message": "Saving user preferences",
  "data": {
    "theme": "dark",
    "language": "en",
    "notifications": true
  }
}' --session-id user123
```

### Read Session Data from S3

```bash
agentcore invoke '{"action": "read"}' --session-id user123
```

### Multiple Sessions

```bash
# Session 1
agentcore invoke '{"action": "chat", "message": "Session 1 message"}' --session-id session1

# Session 2 (independent)
agentcore invoke '{"action": "chat", "message": "Session 2 message"}' --session-id session2
```

### Cross-Session Data Access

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

See [CROSS_SESSION_ACCESS.md](CROSS_SESSION_ACCESS.md) for detailed documentation.

## S3 Storage Structure

Data is stored in S3 with the following structure:

```
s3://agentcore-session-storage/
└── sessions/
    ├── session1.json
    ├── session2.json
    └── user123.json
```

Each session file contains:

```json
{
  "session_id": "session1",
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
    }
  ],
  "created_at": "2026-02-18T10:30:00.000Z",
  "last_updated": "2026-02-18T10:30:01.000Z",
  "message_count": 1
}
```

## IAM Permissions

Your AgentCore execution role needs these S3 permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::agentcore-session-storage",
        "arn:aws:s3:::agentcore-session-storage/*"
      ]
    }
  ]
}
```

## Commands Reference

```bash
# Configure agent
agentcore configure --entrypoint agent.py

# Start local dev server
agentcore dev

# Deploy to AWS
agentcore launch

# Invoke agent
agentcore invoke '{"action": "chat", "message": "Hello"}' --session-id my-session

# Check status
agentcore status

# Stop a session
agentcore stop-session --session-id my-session

# Destroy deployment
agentcore destroy
```

## Troubleshooting

### S3 Access Denied

Ensure your execution role has S3 permissions. Update the role in `.bedrock_agentcore.yaml` or add permissions to the auto-created role.

### Bucket Not Found

Verify the bucket name in `agent.py` matches your actual S3 bucket name and region.

### Session Not Persisting

Check CloudWatch logs for S3 errors:
```bash
agentcore status --verbose
```

## Next Steps

- Integrate with AgentCore Memory for semantic search
- Add encryption for sensitive session data
- Implement session expiration/cleanup
- Use DynamoDB for faster session lookups
- Add authentication with AgentCore Identity

## Resources

- [AgentCore Documentation](https://aws.github.io/bedrock-agentcore-starter-toolkit/)
- [Session Management Example](https://aws.github.io/bedrock-agentcore-starter-toolkit/examples/session-management.md)
- [S3 Boto3 Documentation](https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/s3.html)
