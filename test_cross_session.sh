#!/bin/bash

# Test cross-session data access
# Demonstrates one session reading data from another session

set -e

AGENT_NAME="s3_storage_agent"

echo "=========================================="
echo "Cross-Session Data Access Test"
echo "=========================================="
echo ""

# Create Session A with some data
echo "Step 1: Create Session A with data"
echo "----------------------------------------"
SESSION_A="session-a-$(uuidgen | tr '[:upper:]' '[:lower:]')"
echo "Session A ID: $SESSION_A"
echo ""

echo "Adding messages to Session A..."
agentcore invoke \
  '{"action": "chat", "message": "Hello from Session A!"}' \
  --session-id "$SESSION_A" --agent "$AGENT_NAME"

echo ""
agentcore invoke \
  '{"action": "write", "message": "Session A data", "data": {"user": "Alice", "role": "admin", "permissions": ["read", "write", "delete"]}}' \
  --session-id "$SESSION_A" --agent "$AGENT_NAME"

echo ""
echo ""

# Create Session B with different data
echo "Step 2: Create Session B with data"
echo "----------------------------------------"
SESSION_B="session-b-$(uuidgen | tr '[:upper:]' '[:lower:]')"
echo "Session B ID: $SESSION_B"
echo ""

echo "Adding messages to Session B..."
agentcore invoke \
  '{"action": "chat", "message": "Hello from Session B!"}' \
  --session-id "$SESSION_B" --agent "$AGENT_NAME"

echo ""
agentcore invoke \
  '{"action": "write", "message": "Session B data", "data": {"user": "Bob", "role": "viewer", "permissions": ["read"]}}' \
  --session-id "$SESSION_B" --agent "$AGENT_NAME"

echo ""
echo ""

# List all sessions
echo "Step 3: List all available sessions"
echo "----------------------------------------"
agentcore invoke \
  '{"action": "list_sessions"}' \
  --session-id "$SESSION_A" --agent "$AGENT_NAME"

echo ""
echo ""

# Session B reads Session A's data
echo "Step 4: Session B reads Session A's data"
echo "----------------------------------------"
echo "Session B accessing Session A's data..."
agentcore invoke \
  "{\"action\": \"read_other\", \"target_session_id\": \"$SESSION_A\"}" \
  --session-id "$SESSION_B" --agent "$AGENT_NAME"

echo ""
echo ""

# Session A reads Session B's data
echo "Step 5: Session A reads Session B's data"
echo "----------------------------------------"
echo "Session A accessing Session B's data..."
agentcore invoke \
  "{\"action\": \"read_other\", \"target_session_id\": \"$SESSION_B\"}" \
  --session-id "$SESSION_A" --agent "$AGENT_NAME"

echo ""
echo ""

# Create Session C to read both
echo "Step 6: Session C reads both A and B"
echo "----------------------------------------"
SESSION_C="session-c-$(uuidgen | tr '[:upper:]' '[:lower:]')"
echo "Session C ID: $SESSION_C"
echo ""

echo "Session C reading Session A..."
agentcore invoke \
  "{\"action\": \"read_other\", \"target_session_id\": \"$SESSION_A\"}" \
  --session-id "$SESSION_C" --agent "$AGENT_NAME" | grep -A 2 "message"

echo ""
echo "Session C reading Session B..."
agentcore invoke \
  "{\"action\": \"read_other\", \"target_session_id\": \"$SESSION_B\"}" \
  --session-id "$SESSION_C" --agent "$AGENT_NAME" | grep -A 2 "message"

echo ""
echo ""

# Verify Session C's own data shows access history
echo "Step 7: Verify Session C's access history"
echo "----------------------------------------"
echo "Reading Session C's own data (should show access logs)..."
agentcore invoke \
  '{"action": "read"}' \
  --session-id "$SESSION_C" --agent "$AGENT_NAME"

echo ""
echo ""

# Verify in S3
echo "Step 8: Verify data in S3"
echo "----------------------------------------"
echo "Session A in S3:"
aws s3 ls s3://agentcore-session-storage-1771399627/sessions/ | grep "$SESSION_A"

echo ""
echo "Session B in S3:"
aws s3 ls s3://agentcore-session-storage-1771399627/sessions/ | grep "$SESSION_B"

echo ""
echo "Session C in S3:"
aws s3 ls s3://agentcore-session-storage-1771399627/sessions/ | grep "$SESSION_C"

echo ""
echo ""

echo "=========================================="
echo "Test Complete!"
echo "=========================================="
echo ""
echo "Summary:"
echo "  Session A: $SESSION_A (Alice - admin)"
echo "  Session B: $SESSION_B (Bob - viewer)"
echo "  Session C: $SESSION_C (accessed both A and B)"
echo ""
echo "Cross-session access demonstrated:"
echo "  ✓ Session B read Session A's data"
echo "  ✓ Session A read Session B's data"
echo "  ✓ Session C read both A and B"
echo "  ✓ All access logged in respective sessions"
echo ""
echo "View any session data:"
echo "  aws s3 cp s3://agentcore-session-storage-1771399627/sessions/$SESSION_A.json - | python3 -m json.tool"
