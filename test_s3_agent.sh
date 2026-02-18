#!/bin/bash

# Comprehensive test script for AgentCore Runtime with S3 storage
# Tests all S3 operations: chat, write, read

set -e

AGENT_NAME="s3_storage_agent"
S3_BUCKET="agentcore-session-storage-1771399627"

echo "=========================================="
echo "AgentCore Runtime S3 Storage Test Suite"
echo "=========================================="
echo ""
echo "Agent: $AGENT_NAME"
echo "S3 Bucket: $S3_BUCKET"
echo ""

# Generate unique session ID (must be 33+ characters)
SESSION_ID="test-session-$(uuidgen | tr '[:upper:]' '[:lower:]')"
echo "Generated Session ID: $SESSION_ID"
echo ""

# Test 1: Chat Action - First Message
echo "----------------------------------------"
echo "Test 1: Chat - First Message"
echo "----------------------------------------"
agentcore invoke \
  '{"action": "chat", "message": "Hello! This is my first message."}' \
  --session-id "$SESSION_ID" \
  --agent "$AGENT_NAME"
echo ""

# Test 2: Chat Action - Continue Conversation
echo "----------------------------------------"
echo "Test 2: Chat - Continue Conversation"
echo "----------------------------------------"
agentcore invoke \
  '{"action": "chat", "message": "This is my second message in the conversation."}' \
  --session-id "$SESSION_ID" \
  --agent "$AGENT_NAME"
echo ""

# Test 3: Write Custom Data
echo "----------------------------------------"
echo "Test 3: Write Custom Data to S3"
echo "----------------------------------------"
agentcore invoke \
  '{"action": "write", "message": "Saving user preferences", "data": {"theme": "dark", "language": "en", "notifications": true, "timezone": "UTC"}}' \
  --session-id "$SESSION_ID" \
  --agent "$AGENT_NAME"
echo ""

# Test 4: Write More Complex Data
echo "----------------------------------------"
echo "Test 4: Write Complex Nested Data"
echo "----------------------------------------"
agentcore invoke \
  '{"action": "write", "message": "Saving application state", "data": {"user": {"id": 12345, "name": "TestUser"}, "settings": {"privacy": "high", "features": ["feature1", "feature2"]}, "metadata": {"version": "1.0.0", "timestamp": "2026-02-18T00:00:00Z"}}}' \
  --session-id "$SESSION_ID" \
  --agent "$AGENT_NAME"
echo ""

# Test 5: Read All Session Data
echo "----------------------------------------"
echo "Test 5: Read Complete Session Data"
echo "----------------------------------------"
agentcore invoke \
  '{"action": "read"}' \
  --session-id "$SESSION_ID" \
  --agent "$AGENT_NAME"
echo ""

# Test 6: Verify S3 Storage
echo "----------------------------------------"
echo "Test 6: Verify Data in S3 Bucket"
echo "----------------------------------------"
echo "Listing S3 objects..."
aws s3 ls "s3://$S3_BUCKET/sessions/" | grep "$SESSION_ID" || echo "Session file not found yet"
echo ""

echo "Downloading session data from S3..."
aws s3 cp "s3://$S3_BUCKET/sessions/${SESSION_ID}.json" - 2>/dev/null | python3 -m json.tool || echo "Could not retrieve session file"
echo ""

# Test 7: New Session (Isolation Test)
echo "----------------------------------------"
echo "Test 7: Create New Isolated Session"
echo "----------------------------------------"
SESSION_ID_2="test-session-$(uuidgen | tr '[:upper:]' '[:lower:]')"
echo "New Session ID: $SESSION_ID_2"
agentcore invoke \
  '{"action": "chat", "message": "This is a completely different session!"}' \
  --session-id "$SESSION_ID_2" \
  --agent "$AGENT_NAME"
echo ""

# Test 8: Verify Session Isolation
echo "----------------------------------------"
echo "Test 8: Verify Session Isolation"
echo "----------------------------------------"
echo "Reading first session..."
agentcore invoke \
  '{"action": "read"}' \
  --session-id "$SESSION_ID" \
  --agent "$AGENT_NAME" | grep -o "message_count.*" | head -1
echo ""

echo "Reading second session..."
agentcore invoke \
  '{"action": "read"}' \
  --session-id "$SESSION_ID_2" \
  --agent "$AGENT_NAME" | grep -o "message_count.*" | head -1
echo ""

# Test 9: List All Sessions in S3
echo "----------------------------------------"
echo "Test 9: List All Sessions in S3"
echo "----------------------------------------"
echo "All session files in S3:"
aws s3 ls "s3://$S3_BUCKET/sessions/" | awk '{print $4}' | head -10
echo ""

# Test 10: Agent Status
echo "----------------------------------------"
echo "Test 10: Check Agent Status"
echo "----------------------------------------"
agentcore status --agent "$AGENT_NAME"
echo ""

echo "=========================================="
echo "Test Suite Complete!"
echo "=========================================="
echo ""
echo "Summary:"
echo "- Session 1: $SESSION_ID"
echo "- Session 2: $SESSION_ID_2"
echo "- S3 Bucket: s3://$S3_BUCKET/sessions/"
echo ""
echo "To view session data in S3:"
echo "aws s3 cp s3://$S3_BUCKET/sessions/${SESSION_ID}.json - | python3 -m json.tool"
