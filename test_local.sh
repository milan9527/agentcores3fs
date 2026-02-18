#!/bin/bash

# Test script for local AgentCore agent with S3 storage
# Make sure to run 'agentcore dev' in another terminal first

echo "Testing AgentCore Agent with S3 Storage"
echo "========================================"
echo ""

SESSION_ID="test-$(date +%s)"

echo "Using session ID: $SESSION_ID"
echo ""

echo "1. Testing CHAT action..."
agentcore invoke "{\"action\": \"chat\", \"message\": \"Hello, this is my first message!\"}" --session-id "$SESSION_ID" --local
echo ""

echo "2. Testing CHAT action (continuing conversation)..."
agentcore invoke "{\"action\": \"chat\", \"message\": \"This is my second message.\"}" --session-id "$SESSION_ID" --local
echo ""

echo "3. Testing WRITE action (custom data)..."
agentcore invoke "{\"action\": \"write\", \"message\": \"Saving preferences\", \"data\": {\"theme\": \"dark\", \"lang\": \"en\"}}" --session-id "$SESSION_ID" --local
echo ""

echo "4. Testing READ action (retrieve session data)..."
agentcore invoke "{\"action\": \"read\"}" --session-id "$SESSION_ID" --local
echo ""

echo "Test complete! Check S3 bucket for session data at:"
echo "s3://agentcore-session-storage/sessions/$SESSION_ID.json"
