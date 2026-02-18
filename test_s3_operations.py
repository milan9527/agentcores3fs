#!/usr/bin/env python3
"""
Python test script for AgentCore Runtime with S3 storage
Demonstrates programmatic access to the agent and S3 verification
"""

import json
import subprocess
import uuid
import boto3
from datetime import datetime

# Configuration
AGENT_NAME = "s3_storage_agent"
S3_BUCKET = "agentcore-session-storage-1771399627"
S3_PREFIX = "sessions/"

# Initialize boto3 S3 client
s3_client = boto3.client('s3')


def invoke_agent(payload, session_id):
    """Invoke the AgentCore agent"""
    cmd = [
        "agentcore", "invoke",
        json.dumps(payload),
        "--session-id", session_id,
        "--agent", AGENT_NAME
    ]
    
    result = subprocess.run(cmd, capture_output=True, text=True)
    
    # Extract response from output
    lines = result.stdout.split('\n')
    response_started = False
    response_lines = []
    
    for line in lines:
        if line.strip() == "Response:":
            response_started = True
            continue
        if response_started and line.strip():
            response_lines.append(line)
    
    response_text = '\n'.join(response_lines)
    
    try:
        return json.loads(response_text)
    except json.JSONDecodeError:
        return {"raw_response": response_text}


def read_from_s3(session_id):
    """Read session data directly from S3"""
    try:
        key = f"{S3_PREFIX}{session_id}.json"
        response = s3_client.get_object(Bucket=S3_BUCKET, Key=key)
        data = json.loads(response['Body'].read().decode('utf-8'))
        return data
    except Exception as e:
        print(f"Error reading from S3: {e}")
        return None


def list_s3_sessions():
    """List all session files in S3"""
    try:
        response = s3_client.list_objects_v2(
            Bucket=S3_BUCKET,
            Prefix=S3_PREFIX
        )
        
        if 'Contents' in response:
            return [obj['Key'].replace(S3_PREFIX, '').replace('.json', '') 
                    for obj in response['Contents']]
        return []
    except Exception as e:
        print(f"Error listing S3 objects: {e}")
        return []


def run_tests():
    """Run comprehensive test suite"""
    print("=" * 60)
    print("AgentCore Runtime S3 Storage - Python Test Suite")
    print("=" * 60)
    print()
    
    # Generate session ID
    session_id = f"python-test-{str(uuid.uuid4())}"
    print(f"Session ID: {session_id}")
    print()
    
    # Test 1: Chat
    print("-" * 60)
    print("Test 1: Chat Action")
    print("-" * 60)
    response = invoke_agent(
        {"action": "chat", "message": "Hello from Python test!"},
        session_id
    )
    print(f"Response: {json.dumps(response, indent=2)}")
    print()
    
    # Test 2: Write Data
    print("-" * 60)
    print("Test 2: Write Custom Data")
    print("-" * 60)
    response = invoke_agent(
        {
            "action": "write",
            "message": "Python test data",
            "data": {
                "test_run": datetime.utcnow().isoformat(),
                "environment": "test",
                "metrics": {
                    "requests": 100,
                    "success_rate": 0.95
                }
            }
        },
        session_id
    )
    print(f"Response: {json.dumps(response, indent=2)}")
    print()
    
    # Test 3: Read via Agent
    print("-" * 60)
    print("Test 3: Read Data via Agent")
    print("-" * 60)
    response = invoke_agent(
        {"action": "read"},
        session_id
    )
    print(f"Message Count: {response.get('data', {}).get('message_count', 'N/A')}")
    print(f"Messages: {len(response.get('data', {}).get('messages', []))}")
    print()
    
    # Test 4: Verify S3 Storage
    print("-" * 60)
    print("Test 4: Verify S3 Storage Directly")
    print("-" * 60)
    s3_data = read_from_s3(session_id)
    if s3_data:
        print(f"✓ Session found in S3")
        print(f"  Created: {s3_data.get('created_at')}")
        print(f"  Last Updated: {s3_data.get('last_updated')}")
        print(f"  Message Count: {s3_data.get('message_count')}")
        print(f"  Total Messages: {len(s3_data.get('messages', []))}")
    else:
        print("✗ Session not found in S3")
    print()
    
    # Test 5: List All Sessions
    print("-" * 60)
    print("Test 5: List All Sessions in S3")
    print("-" * 60)
    sessions = list_s3_sessions()
    print(f"Total sessions: {len(sessions)}")
    print(f"Recent sessions:")
    for session in sessions[-5:]:
        print(f"  - {session}")
    print()
    
    # Test 6: Multiple Messages
    print("-" * 60)
    print("Test 6: Multiple Sequential Messages")
    print("-" * 60)
    for i in range(3):
        response = invoke_agent(
            {"action": "chat", "message": f"Sequential message {i+1}"},
            session_id
        )
        print(f"Message {i+1}: {response.get('response', 'N/A')}")
    print()
    
    # Test 7: Final State
    print("-" * 60)
    print("Test 7: Final Session State")
    print("-" * 60)
    s3_data = read_from_s3(session_id)
    if s3_data:
        print(json.dumps(s3_data, indent=2))
    print()
    
    print("=" * 60)
    print("Test Suite Complete!")
    print("=" * 60)
    print()
    print(f"Session ID: {session_id}")
    print(f"S3 Location: s3://{S3_BUCKET}/{S3_PREFIX}{session_id}.json")
    print()


if __name__ == "__main__":
    run_tests()
