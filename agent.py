"""
AgentCore Runtime Agent with S3 Persistent Storage
Demonstrates session management with S3 as a file system for reading/writing data
"""
from bedrock_agentcore import BedrockAgentCoreApp
import boto3
import json
from datetime import datetime

app = BedrockAgentCoreApp()

# Initialize S3 client
s3_client = boto3.client('s3')

# Configuration - update with your bucket name
S3_BUCKET = "agentcore-session-storage-1771399627"  # Change this to your bucket name
S3_PREFIX = "sessions/"


def read_from_s3(session_id: str) -> dict:
    """Read session data from S3"""
    try:
        key = f"{S3_PREFIX}{session_id}.json"
        response = s3_client.get_object(Bucket=S3_BUCKET, Key=key)
        data = json.loads(response['Body'].read().decode('utf-8'))
        return data
    except s3_client.exceptions.NoSuchKey:
        # Session doesn't exist yet
        return {
            "session_id": session_id,
            "messages": [],
            "created_at": datetime.utcnow().isoformat(),
            "message_count": 0
        }
    except Exception as e:
        print(f"Error reading from S3: {e}")
        return None


def write_to_s3(session_id: str, data: dict) -> bool:
    """Write session data to S3"""
    try:
        key = f"{S3_PREFIX}{session_id}.json"
        s3_client.put_object(
            Bucket=S3_BUCKET,
            Key=key,
            Body=json.dumps(data, indent=2),
            ContentType='application/json'
        )
        return True
    except Exception as e:
        print(f"Error writing to S3: {e}")
        return False


@app.entrypoint
def invoke(payload, context):
    """
    Handle requests with S3-backed session storage
    
    Payload format:
    {
        "action": "read" | "write" | "chat" | "read_other" | "list_sessions",
        "message": "user message" (for chat/write),
        "data": {} (for write),
        "target_session_id": "session-id" (for read_other)
    }
    """
    # Get session ID from context
    session_id = context.session_id if hasattr(context, 'session_id') and context.session_id else "default"
    action = payload.get("action", "chat")
    
    # Read current session state from S3
    session_data = read_from_s3(session_id)
    
    if session_data is None:
        return {
            "error": "Failed to read session data from S3",
            "session_id": session_id
        }
    
    # Handle different actions
    if action == "read":
        # Return current session data
        return {
            "action": "read",
            "session_id": session_id,
            "data": session_data,
            "message": "Session data retrieved from S3"
        }
    
    elif action == "write":
        # Write custom data to session
        message = payload.get("message", "")
        custom_data = payload.get("data", {})
        
        session_data["messages"].append({
            "timestamp": datetime.utcnow().isoformat(),
            "message": message,
            "data": custom_data
        })
        session_data["message_count"] += 1
        session_data["last_updated"] = datetime.utcnow().isoformat()
        
        # Persist to S3
        if write_to_s3(session_id, session_data):
            return {
                "action": "write",
                "session_id": session_id,
                "message": "Data written to S3 successfully",
                "message_count": session_data["message_count"]
            }
        else:
            return {
                "error": "Failed to write to S3",
                "session_id": session_id
            }
    
    elif action == "chat":
        # Chat with session history
        message = payload.get("message", "")
        
        session_data["messages"].append({
            "timestamp": datetime.utcnow().isoformat(),
            "role": "user",
            "content": message
        })
        session_data["message_count"] += 1
        session_data["last_updated"] = datetime.utcnow().isoformat()
        
        # Generate response
        response_text = f"Message {session_data['message_count']}: You said '{message}'"
        
        session_data["messages"].append({
            "timestamp": datetime.utcnow().isoformat(),
            "role": "assistant",
            "content": response_text
        })
        
        # Persist to S3
        write_to_s3(session_id, session_data)
        
        return {
            "action": "chat",
            "session_id": session_id,
            "response": response_text,
            "message_count": session_data["message_count"],
            "s3_location": f"s3://{S3_BUCKET}/{S3_PREFIX}{session_id}.json"
        }
    
    elif action == "read_other":
        # Read data from another session
        target_session_id = payload.get("target_session_id")
        
        if not target_session_id:
            return {
                "error": "target_session_id is required for read_other action",
                "session_id": session_id
            }
        
        # Read the target session data
        target_data = read_from_s3(target_session_id)
        
        if target_data is None:
            return {
                "error": f"Failed to read target session: {target_session_id}",
                "session_id": session_id
            }
        
        # Check if target session exists (has messages)
        if target_data.get("message_count", 0) == 0:
            return {
                "error": f"Target session not found or empty: {target_session_id}",
                "session_id": session_id
            }
        
        # Log this access in current session
        session_data["messages"].append({
            "timestamp": datetime.utcnow().isoformat(),
            "action": "read_other",
            "target_session_id": target_session_id,
            "note": f"Accessed data from session {target_session_id}"
        })
        session_data["message_count"] += 1
        session_data["last_updated"] = datetime.utcnow().isoformat()
        write_to_s3(session_id, session_data)
        
        return {
            "action": "read_other",
            "session_id": session_id,
            "target_session_id": target_session_id,
            "target_data": target_data,
            "message": f"Successfully read data from session {target_session_id}"
        }
    
    elif action == "list_sessions":
        # List all available sessions in S3
        try:
            response = s3_client.list_objects_v2(
                Bucket=S3_BUCKET,
                Prefix=S3_PREFIX
            )
            
            sessions = []
            if 'Contents' in response:
                for obj in response['Contents']:
                    session_file = obj['Key'].replace(S3_PREFIX, '').replace('.json', '')
                    sessions.append({
                        "session_id": session_file,
                        "size": obj['Size'],
                        "last_modified": obj['LastModified'].isoformat()
                    })
            
            # Log this action in current session
            session_data["messages"].append({
                "timestamp": datetime.utcnow().isoformat(),
                "action": "list_sessions",
                "note": f"Listed {len(sessions)} sessions"
            })
            session_data["message_count"] += 1
            session_data["last_updated"] = datetime.utcnow().isoformat()
            write_to_s3(session_id, session_data)
            
            return {
                "action": "list_sessions",
                "session_id": session_id,
                "total_sessions": len(sessions),
                "sessions": sessions,
                "message": f"Found {len(sessions)} sessions in S3"
            }
        except Exception as e:
            return {
                "error": f"Failed to list sessions: {str(e)}",
                "session_id": session_id
            }
    
    elif action == "chat":
        # Chat with session history
        message = payload.get("message", "")
        
        session_data["messages"].append({
            "timestamp": datetime.utcnow().isoformat(),
            "role": "user",
            "content": message
        })
        session_data["message_count"] += 1
        session_data["last_updated"] = datetime.utcnow().isoformat()
        
        # Generate response
        response_text = f"Message {session_data['message_count']}: You said '{message}'"
        
        session_data["messages"].append({
            "timestamp": datetime.utcnow().isoformat(),
            "role": "assistant",
            "content": response_text
        })
        
        # Persist to S3
        write_to_s3(session_id, session_data)
        
        return {
            "action": "chat",
            "session_id": session_id,
            "response": response_text,
            "message_count": session_data["message_count"],
            "s3_location": f"s3://{S3_BUCKET}/{S3_PREFIX}{session_id}.json"
        }
    
    else:
        return {
            "error": f"Unknown action: {action}",
            "valid_actions": ["read", "write", "chat", "read_other", "list_sessions"]
        }


if __name__ == "__main__":
    app.run()
