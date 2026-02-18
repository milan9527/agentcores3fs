# AgentCore Runtime with S3 Storage - File Index

## 📋 Documentation Files

| File | Size | Description |
|------|------|-------------|
| **README.md** | 5.6K | Main project documentation with setup and usage |
| **TESTING.md** | 6.7K | Comprehensive testing guide and troubleshooting |
| **PROJECT_SUMMARY.md** | 6.4K | Project overview, architecture, and deployment info |
| **QUICK_REFERENCE.md** | 3.1K | Quick command reference card |
| **CROSS_SESSION_ACCESS.md** | NEW | Cross-session data access documentation |
| **INDEX.md** | This file | File directory and navigation guide |

## 🔧 Application Files

| File | Size | Description |
|------|------|-------------|
| **agent.py** | 4.6K | Main AgentCore agent with S3 integration |
| **requirements.txt** | 24B | Python dependencies (bedrock-agentcore, boto3) |
| **iam-policy.json** | 405B | IAM policy for S3 access permissions |

## 🧪 Test Scripts

| File | Size | Duration | Description |
|------|------|----------|-------------|
| **test_quick.sh** | 889B | ~10s | Quick smoke test (chat, write, read) |
| **test_s3_agent.sh** | 4.7K | ~30s | Comprehensive test suite with S3 verification |
| **test_s3_operations.py** | 5.2K | ~20s | Python test with direct S3 access |
| **test_advanced.sh** | 7.0K | ~60s | Advanced real-world scenarios |
| **test_cross_session.sh** | NEW | ~45s | Cross-session data access testing |
| **demo_cross_session.sh** | NEW | ~10s | Simple cross-session demo |
| **test_local.sh** | 1.1K | ~15s | Local development testing |

## 📖 Reading Guide

### For First-Time Users
1. Start with **README.md** for setup instructions
2. Run **test_quick.sh** to validate deployment
3. Check **QUICK_REFERENCE.md** for common commands

### For Developers
1. Review **agent.py** to understand implementation
2. Read **TESTING.md** for testing strategies
3. Run **test_s3_operations.py** for integration testing

### For Operations
1. Check **PROJECT_SUMMARY.md** for deployment details
2. Use **QUICK_REFERENCE.md** for monitoring commands
3. Review **TESTING.md** troubleshooting section

## 🚀 Quick Start

```bash
# 1. Read the docs
cat README.md

# 2. Run quick test
./test_quick.sh

# 3. Try it yourself
SESSION_ID="test-$(uuidgen | tr '[:upper:]' '[:lower:]')"
agentcore invoke '{"action": "chat", "message": "Hello!"}' \
  --session-id "$SESSION_ID" --agent s3_storage_agent
```

## 📊 Project Statistics

- **Total Files**: 12
- **Documentation**: 5 files (22.2K)
- **Code**: 3 files (5.0K)
- **Tests**: 5 files (18.9K)
- **Total Size**: ~46K

## 🔗 External Resources

- [AgentCore Documentation](https://aws.github.io/bedrock-agentcore-starter-toolkit/)
- [S3 Documentation](https://docs.aws.amazon.com/s3/)
- [CloudWatch Dashboard](https://console.aws.amazon.com/cloudwatch/home?region=us-east-1#gen-ai-observability/agent-core)

## 📝 File Purposes

### Documentation
- **README.md**: Complete setup and usage guide
- **TESTING.md**: Testing procedures and troubleshooting
- **PROJECT_SUMMARY.md**: High-level overview and architecture
- **QUICK_REFERENCE.md**: Command cheat sheet
- **INDEX.md**: This navigation guide

### Application
- **agent.py**: Core agent logic with S3 operations
- **requirements.txt**: Python package dependencies
- **iam-policy.json**: AWS IAM permissions template

### Testing
- **test_quick.sh**: Fast validation (recommended first test)
- **test_s3_agent.sh**: Full feature testing
- **test_s3_operations.py**: Programmatic testing
- **test_advanced.sh**: Real-world scenario testing
- **test_local.sh**: Local development testing

## 🎯 Common Tasks

| Task | File to Use |
|------|-------------|
| Initial setup | README.md |
| Quick validation | test_quick.sh |
| Full testing | test_s3_agent.sh |
| Command reference | QUICK_REFERENCE.md |
| Troubleshooting | TESTING.md |
| Architecture info | PROJECT_SUMMARY.md |
| Code review | agent.py |
| Python integration | test_s3_operations.py |

## 📦 Deployment Artifacts

Generated during deployment (not in repo):
- `.bedrock_agentcore.yaml` - AgentCore configuration
- `.agentcore/` - Cache directory
- `__pycache__/` - Python cache

## 🔍 Search Guide

Looking for information about:
- **Setup**: README.md → Setup section
- **Testing**: TESTING.md → Test Scripts section
- **Commands**: QUICK_REFERENCE.md
- **Troubleshooting**: TESTING.md → Troubleshooting section
- **Architecture**: PROJECT_SUMMARY.md → Architecture section
- **S3 operations**: agent.py → read_from_s3/write_to_s3 functions
- **Examples**: test_advanced.sh → Scenario examples

## 📞 Support

1. Check **TESTING.md** troubleshooting section
2. Review CloudWatch logs
3. Run test scripts to validate
4. Check **QUICK_REFERENCE.md** for correct syntax

---

**Last Updated**: 2026-02-18  
**Agent Status**: ✅ Running  
**Test Status**: ✅ All Passing
