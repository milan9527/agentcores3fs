#!/bin/bash

# Quick test script for AgentCore Runtime S3 operations
# Simple and fast validation

AGENT_NAME="s3_storage_agent"
SESSION_ID="quick-test-$(uuidgen | tr '[:upper:]' '[:lower:]')"

echo "Quick Test - AgentCore Runtime with S3"
echo "======================================"
echo "Session: $SESSION_ID"
echo ""

# Test 1: Chat
echo "1. Testing chat..."
agentcore invoke '{"action": "chat", "message": "Quick test message"}' \
  --session-id "$SESSION_ID" --agent "$AGENT_NAME"

# Test 2: Write
echo ""
echo "2. Testing write..."
agentcore invoke '{"action": "write", "message": "Test data", "data": {"test": true}}' \
  --session-id "$SESSION_ID" --agent "$AGENT_NAME"

# Test 3: Read
echo ""
echo "3. Testing read..."
agentcore invoke '{"action": "read"}' \
  --session-id "$SESSION_ID" --agent "$AGENT_NAME"

echo ""
echo "Quick test complete!"
echo "Session ID: $SESSION_ID"
