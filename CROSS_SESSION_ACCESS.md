# Cross-Session Data Access

## Overview

The AgentCore Runtime agent now supports cross-session data access, allowing one session to read data stored by another session in S3. This enables powerful use cases like:

- Shared data repositories
- Multi-user collaboration
- Session auditing and monitoring
- Data aggregation across sessions
- Permission-based data sharing

## New Actions

### 1. `read_other` - Read Another Session's Data

Access data from a different session.

**Request:**
```json
{
  "action": "read_other",
  "target_session_id": "session-id-to-read"
}
```

**Response:**
```json
{
  "action": "read_other",
  "session_id": "your-session-id",
  "target_session_id": "session-id-to-read",
  "target_data": {
    "session_id": "session-id-to-read",
    "messages": [...],
    "created_at": "...",
    "last_updated": "...",
    "message_count": 5
  },
  "message": "Successfully read data from session ..."
}
```

**Example:**
```bash
agentcore invoke \
  '{"action": "read_other", "target_session_id": "session-a-12345..."}' \
  --session-id "session-b-67890..." \
  --agent s3_storage_agent
```

### 2. `list_sessions` - List All Available Sessions

Discover all sessions stored in S3.

**Request:**
```json
{
  "action": "list_sessions"
}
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
    },
    ...
  ],
  "message": "Found 10 sessions in S3"
}
```

**Example:**
```bash
agentcore invoke \
  '{"action": "list_sessions"}' \
  --session-id "your-session-id" \
  --agent s3_storage_agent
```

## Use Cases

### 1. Shared Data Repository

Multiple sessions can write data that others can read:

```bash
# Session A writes shared data
agentcore invoke \
  '{"action": "write", "message": "Shared config", "data": {"api_key": "xxx", "endpoint": "https://api.example.com"}}' \
  --session-id "config-session-..." \
  --agent s3_storage_agent

# Session B reads the shared config
agentcore invoke \
  '{"action": "read_other", "target_session_id": "config-session-..."}' \
  --session-id "worker-session-..." \
  --agent s3_storage_agent
```

### 2. Multi-User Collaboration

Users can share data with each other:

```bash
# Alice's session
agentcore invoke \
  '{"action": "write", "message": "Project data", "data": {"status": "in-progress", "tasks": [...]}}' \
  --session-id "alice-project-..." \
  --agent s3_storage_agent

# Bob reads Alice's project data
agentcore invoke \
  '{"action": "read_other", "target_session_id": "alice-project-..."}' \
  --session-id "bob-session-..." \
  --agent s3_storage_agent
```

### 3. Session Auditing

Monitor and audit other sessions:

```bash
# Audit session lists all sessions
agentcore invoke \
  '{"action": "list_sessions"}' \
  --session-id "audit-session-..." \
  --agent s3_storage_agent

# Read specific session for audit
agentcore invoke \
  '{"action": "read_other", "target_session_id": "user-session-..."}' \
  --session-id "audit-session-..." \
  --agent s3_storage_agent
```

### 4. Data Aggregation

Collect data from multiple sessions:

```bash
# Aggregator session reads multiple sources
for session in session-1 session-2 session-3; do
  agentcore invoke \
    "{\"action\": \"read_other\", \"target_session_id\": \"$session\"}" \
    --session-id "aggregator-session-..." \
    --agent s3_storage_agent
done
```

## Access Logging

All cross-session access is automatically logged in the accessing session:

```json
{
  "timestamp": "2026-02-18T08:00:00.000000",
  "action": "read_other",
  "target_session_id": "session-that-was-read",
  "note": "Accessed data from session session-that-was-read"
}
```

This creates an audit trail of who accessed what data and when.

## Complete Example

```bash
#!/bin/bash

# Create Session A with user data
SESSION_A="user-alice-$(uuidgen | tr '[:upper:]' '[:lower:]')"
agentcore invoke \
  '{"action": "write", "message": "User profile", "data": {"name": "Alice", "role": "admin"}}' \
  --session-id "$SESSION_A" \
  --agent s3_storage_agent

# Create Session B with different data
SESSION_B="user-bob-$(uuidgen | tr '[:upper:]' '[:lower:]')"
agentcore invoke \
  '{"action": "write", "message": "User profile", "data": {"name": "Bob", "role": "viewer"}}' \
  --session-id "$SESSION_B" \
  --agent s3_storage_agent

# Session B reads Session A's data
agentcore invoke \
  "{\"action\": \"read_other\", \"target_session_id\": \"$SESSION_A\"}" \
  --session-id "$SESSION_B" \
  --agent s3_storage_agent

# List all sessions
agentcore invoke \
  '{"action": "list_sessions"}' \
  --session-id "$SESSION_B" \
  --agent s3_storage_agent
```

## Test Script

Run the comprehensive cross-session test:

```bash
./test_cross_session.sh
```

This test demonstrates:
- Creating multiple sessions with different data
- Cross-session data reading
- Session listing
- Access logging
- S3 verification

## Security Considerations

### Current Implementation

- **No access control**: Any session can read any other session
- **All data visible**: Complete session data is returned
- **Audit trail**: Access is logged in the accessing session

### Recommended Enhancements

1. **Add authentication**: Verify session ownership
2. **Implement permissions**: Role-based access control
3. **Data filtering**: Return only authorized fields
4. **Encryption**: Encrypt sensitive data in S3
5. **Rate limiting**: Prevent abuse

### Example Permission System

```python
# Future enhancement - not implemented yet
def check_permission(accessing_session, target_session):
    # Check if accessing_session has permission to read target_session
    # Could use IAM, custom ACLs, or session metadata
    pass
```

## Error Handling

### Target Session Not Found

```json
{
  "error": "Target session not found or empty: session-id",
  "session_id": "your-session-id"
}
```

### Missing Target Session ID

```json
{
  "error": "target_session_id is required for read_other action",
  "session_id": "your-session-id"
}
```

### S3 Access Error

```json
{
  "error": "Failed to read target session: session-id",
  "session_id": "your-session-id"
}
```

## Performance

- **List sessions**: ~100-200ms (depends on number of sessions)
- **Read other session**: ~150-250ms (S3 GET + processing)
- **Access logging**: ~50ms overhead (S3 PUT)

## Limitations

1. **No pagination**: `list_sessions` returns all sessions (max 1000 by default)
2. **No filtering**: Cannot filter sessions by criteria
3. **No access control**: All sessions can read all other sessions
4. **Full data return**: Cannot request specific fields only

## Future Enhancements

- [ ] Add pagination for session listing
- [ ] Implement access control/permissions
- [ ] Add session search/filtering
- [ ] Support partial data retrieval
- [ ] Add session metadata (owner, tags, etc.)
- [ ] Implement session expiration
- [ ] Add cross-region session access
- [ ] Support session data encryption

## API Summary

| Action | Purpose | Required Fields | Optional Fields |
|--------|---------|----------------|-----------------|
| `read_other` | Read another session | `target_session_id` | - |
| `list_sessions` | List all sessions | - | - |
| `read` | Read own session | - | - |
| `write` | Write to own session | `message`, `data` | - |
| `chat` | Chat in own session | `message` | - |

## Related Files

- `agent.py` - Implementation
- `test_cross_session.sh` - Test script
- `README.md` - Main documentation
- `TESTING.md` - Testing guide
