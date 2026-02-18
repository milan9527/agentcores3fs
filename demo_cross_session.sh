#!/bin/bash

# Simple demo of cross-session data access

AGENT_NAME="s3_storage_agent"

echo "Cross-Session Data Access Demo"
echo "==============================="
echo ""

# Create two sessions
SESSION_1="demo-session-1-$(uuidgen | tr '[:upper:]' '[:lower:]')"
SESSION_2="demo-session-2-$(uuidgen | tr '[:upper:]' '[:lower:]')"

echo "Session 1: $SESSION_1"
echo "Session 2: $SESSION_2"
echo ""

# Session 1 stores some data
echo "1. Session 1 stores data..."
agentcore invoke \
  '{"action": "write", "message": "Config data", "data": {"api_url": "https://api.example.com", "timeout": 30}}' \
  --session-id "$SESSION_1" --agent "$AGENT_NAME" | grep "successfully"

echo ""

# Session 2 reads Session 1's data
echo "2. Session 2 reads Session 1's data..."
agentcore invoke \
  "{\"action\": \"read_other\", \"target_session_id\": \"$SESSION_1\"}" \
  --session-id "$SESSION_2" --agent "$AGENT_NAME" | grep -A 1 "target_data"

echo ""
echo "✓ Demo complete!"
echo ""
echo "Session 1 ID: $SESSION_1"
echo "Session 2 ID: $SESSION_2"
