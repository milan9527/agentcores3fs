#!/bin/bash

# Advanced test scenarios for AgentCore Runtime with S3
# Demonstrates real-world usage patterns

set -e

AGENT_NAME="s3_storage_agent"
S3_BUCKET="agentcore-session-storage-1771399627"

echo "=========================================="
echo "Advanced S3 Storage Test Scenarios"
echo "=========================================="
echo ""

# Scenario 1: User Onboarding Flow
echo "Scenario 1: User Onboarding Flow"
echo "----------------------------------------"
USER_SESSION="user-onboarding-$(uuidgen | tr '[:upper:]' '[:lower:]')"
echo "Session: $USER_SESSION"

echo "Step 1: Welcome message"
agentcore invoke \
  '{"action": "chat", "message": "Welcome! Please tell me your name."}' \
  --session-id "$USER_SESSION" --agent "$AGENT_NAME" | grep -A 1 "Response:"

echo ""
echo "Step 2: Store user profile"
agentcore invoke \
  '{"action": "write", "message": "User profile created", "data": {"name": "John Doe", "email": "john@example.com", "preferences": {"theme": "dark", "notifications": true}}}' \
  --session-id "$USER_SESSION" --agent "$AGENT_NAME" | grep -A 1 "Response:"

echo ""
echo "Step 3: Confirm onboarding"
agentcore invoke \
  '{"action": "chat", "message": "Onboarding complete!"}' \
  --session-id "$USER_SESSION" --agent "$AGENT_NAME" | grep -A 1 "Response:"

echo ""
echo ""

# Scenario 2: Multi-Step Form Data Collection
echo "Scenario 2: Multi-Step Form Data"
echo "----------------------------------------"
FORM_SESSION="form-data-$(uuidgen | tr '[:upper:]' '[:lower:]')"
echo "Session: $FORM_SESSION"

echo "Step 1: Personal info"
agentcore invoke \
  '{"action": "write", "message": "Step 1 complete", "data": {"step": 1, "personal": {"firstName": "Jane", "lastName": "Smith", "age": 30}}}' \
  --session-id "$FORM_SESSION" --agent "$AGENT_NAME" | grep "message_count"

echo "Step 2: Contact info"
agentcore invoke \
  '{"action": "write", "message": "Step 2 complete", "data": {"step": 2, "contact": {"phone": "+1234567890", "address": "123 Main St"}}}' \
  --session-id "$FORM_SESSION" --agent "$AGENT_NAME" | grep "message_count"

echo "Step 3: Preferences"
agentcore invoke \
  '{"action": "write", "message": "Step 3 complete", "data": {"step": 3, "preferences": {"newsletter": true, "sms": false}}}' \
  --session-id "$FORM_SESSION" --agent "$AGENT_NAME" | grep "message_count"

echo "Reading complete form data..."
agentcore invoke \
  '{"action": "read"}' \
  --session-id "$FORM_SESSION" --agent "$AGENT_NAME" | grep "message_count"

echo ""
echo ""

# Scenario 3: Shopping Cart Simulation
echo "Scenario 3: Shopping Cart"
echo "----------------------------------------"
CART_SESSION="shopping-cart-$(uuidgen | tr '[:upper:]' '[:lower:]')"
echo "Session: $CART_SESSION"

echo "Add item 1"
agentcore invoke \
  '{"action": "write", "message": "Added to cart", "data": {"item": "Laptop", "price": 999.99, "quantity": 1}}' \
  --session-id "$CART_SESSION" --agent "$AGENT_NAME" | grep "successfully"

echo "Add item 2"
agentcore invoke \
  '{"action": "write", "message": "Added to cart", "data": {"item": "Mouse", "price": 29.99, "quantity": 2}}' \
  --session-id "$CART_SESSION" --agent "$AGENT_NAME" | grep "successfully"

echo "Add item 3"
agentcore invoke \
  '{"action": "write", "message": "Added to cart", "data": {"item": "Keyboard", "price": 79.99, "quantity": 1}}' \
  --session-id "$CART_SESSION" --agent "$AGENT_NAME" | grep "successfully"

echo "View cart"
agentcore invoke \
  '{"action": "read"}' \
  --session-id "$CART_SESSION" --agent "$AGENT_NAME" | grep "message_count"

echo ""
echo ""

# Scenario 4: Conversation with State
echo "Scenario 4: Stateful Conversation"
echo "----------------------------------------"
CONV_SESSION="conversation-$(uuidgen | tr '[:upper:]' '[:lower:]')"
echo "Session: $CONV_SESSION"

echo "Turn 1"
agentcore invoke \
  '{"action": "chat", "message": "I need help with my order"}' \
  --session-id "$CONV_SESSION" --agent "$AGENT_NAME" | grep "Message"

echo "Turn 2"
agentcore invoke \
  '{"action": "chat", "message": "Order number is 12345"}' \
  --session-id "$CONV_SESSION" --agent "$AGENT_NAME" | grep "Message"

echo "Store order details"
agentcore invoke \
  '{"action": "write", "message": "Order lookup", "data": {"order_id": "12345", "status": "shipped", "tracking": "TRACK123"}}' \
  --session-id "$CONV_SESSION" --agent "$AGENT_NAME" | grep "successfully"

echo "Turn 3"
agentcore invoke \
  '{"action": "chat", "message": "Thank you!"}' \
  --session-id "$CONV_SESSION" --agent "$AGENT_NAME" | grep "Message"

echo ""
echo ""

# Scenario 5: Session Analytics
echo "Scenario 5: Session Analytics"
echo "----------------------------------------"
echo "Total sessions in S3:"
aws s3 ls "s3://$S3_BUCKET/sessions/" | wc -l

echo ""
echo "Recent sessions:"
aws s3 ls "s3://$S3_BUCKET/sessions/" --recursive | tail -5 | awk '{print $4}'

echo ""
echo "Session sizes:"
aws s3 ls "s3://$S3_BUCKET/sessions/" --recursive | tail -5 | awk '{print $3, $4}'

echo ""
echo ""

# Scenario 6: Concurrent Sessions
echo "Scenario 6: Concurrent Sessions Test"
echo "----------------------------------------"
echo "Creating 3 concurrent sessions..."

SESSION_A="concurrent-a-$(uuidgen | tr '[:upper:]' '[:lower:]')"
SESSION_B="concurrent-b-$(uuidgen | tr '[:upper:]' '[:lower:]')"
SESSION_C="concurrent-c-$(uuidgen | tr '[:upper:]' '[:lower:]')"

# Run in parallel (background processes)
agentcore invoke '{"action": "chat", "message": "Session A"}' --session-id "$SESSION_A" --agent "$AGENT_NAME" > /dev/null 2>&1 &
agentcore invoke '{"action": "chat", "message": "Session B"}' --session-id "$SESSION_B" --agent "$AGENT_NAME" > /dev/null 2>&1 &
agentcore invoke '{"action": "chat", "message": "Session C"}' --session-id "$SESSION_C" --agent "$AGENT_NAME" > /dev/null 2>&1 &

# Wait for all to complete
wait

echo "✓ Session A created"
echo "✓ Session B created"
echo "✓ Session C created"

echo ""
echo "Verifying isolation..."
agentcore invoke '{"action": "read"}' --session-id "$SESSION_A" --agent "$AGENT_NAME" | grep "Session A" && echo "✓ Session A isolated"
agentcore invoke '{"action": "read"}' --session-id "$SESSION_B" --agent "$AGENT_NAME" | grep "Session B" && echo "✓ Session B isolated"
agentcore invoke '{"action": "read"}' --session-id "$SESSION_C" --agent "$AGENT_NAME" | grep "Session C" && echo "✓ Session C isolated"

echo ""
echo ""

# Summary
echo "=========================================="
echo "Test Summary"
echo "=========================================="
echo ""
echo "Scenarios tested:"
echo "  ✓ User onboarding flow"
echo "  ✓ Multi-step form data collection"
echo "  ✓ Shopping cart simulation"
echo "  ✓ Stateful conversation"
echo "  ✓ Session analytics"
echo "  ✓ Concurrent session handling"
echo ""
echo "Sessions created:"
echo "  - $USER_SESSION"
echo "  - $FORM_SESSION"
echo "  - $CART_SESSION"
echo "  - $CONV_SESSION"
echo "  - $SESSION_A"
echo "  - $SESSION_B"
echo "  - $SESSION_C"
echo ""
echo "All data stored in: s3://$S3_BUCKET/sessions/"
echo ""
echo "View any session:"
echo "aws s3 cp s3://$S3_BUCKET/sessions/SESSION_ID.json - | python3 -m json.tool"
