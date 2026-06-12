#!/bin/bash
# Oracle CDC XStream Deployment Validation Script
# Validates complete deployment including Oracle, Confluent Cloud, and CDC connector

set -euo pipefail

ENVIRONMENT=${1:-dev}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "=========================================="
echo " Oracle CDC XStream - Deployment Validation"
echo " Environment: $ENVIRONMENT"
echo "=========================================="
echo ""

# Track results
VALIDATION_PASSED=0
VALIDATION_FAILED=0

validate() {
  local test_name=$1
  local command=$2

  echo -n "Testing: $test_name ... "

  if eval "$command" > /dev/null 2>&1; then
    echo -e "${GREEN}✓ PASS${NC}"
    ((VALIDATION_PASSED++))
    return 0
  else
    echo -e "${RED}✗ FAIL${NC}"
    ((VALIDATION_FAILED++))
    return 1
  fi
}

# Change to environment directory
cd "$PROJECT_ROOT/environments/$ENVIRONMENT"

echo "1. Terraform State Validation"
echo "------------------------------"

ORACLE_IP=$(terraform output -raw oracle_public_ip 2>/dev/null || echo "")
CONFLUENT_ENV_ID=$(terraform output -raw confluent_environment_id 2>/dev/null || echo "")
CONFLUENT_CLUSTER_ID=$(terraform output -raw confluent_cluster_id 2>/dev/null || echo "")
CONNECTOR_ID=$(terraform output -raw connector_id 2>/dev/null || echo "")

validate "Terraform state exists" \
  "terraform state list | grep -q 'module'"

validate "Oracle IP available" \
  "[ -n '$ORACLE_IP' ]"

validate "Confluent environment created" \
  "[ -n '$CONFLUENT_ENV_ID' ]"

echo ""
echo "2. AWS Resources Validation"
echo "----------------------------"

validate "Oracle EC2 instance running" \
  "aws ec2 describe-instances --filters 'Name=tag:Environment,Values=$ENVIRONMENT' 'Name=instance-state-name,Values=running' --query 'Reservations[*].Instances[*].InstanceId' --output text | grep -q ."

validate "Security groups configured" \
  "aws ec2 describe-security-groups --filters 'Name=tag:Environment,Values=$ENVIRONMENT' --query 'SecurityGroups[*].GroupId' --output text | grep -q ."

validate "Secrets Manager secrets exist" \
  "aws secretsmanager list-secrets --filters 'Key=name,Values=$ENVIRONMENT-oracle' --query 'SecretList[*].Name' --output text | grep -q ."

echo ""
echo "3. Oracle Database Validation"
echo "------------------------------"

if [ -n "$ORACLE_IP" ]; then
  validate "SSH connectivity" \
    "timeout 5 ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 ec2-user@$ORACLE_IP 'echo connected' 2>/dev/null | grep -q connected"

  validate "Oracle listening on port 1521" \
    "nc -zv -w5 $ORACLE_IP 1521 2>&1 | grep -q succeeded"

  validate "XStream outbound server exists" \
    "ssh -o StrictHostKeyChecking=no ec2-user@$ORACLE_IP 'docker exec oracle21c bash -c \"echo \\\"SELECT COUNT(*) FROM dba_xstream_outbound WHERE server_name=\\\\\\\"XOUT\\\\\\\";\\\" | sqlplus -S sys/\$(aws secretsmanager get-secret-value --secret-id $ENVIRONMENT-oracle-sys-password --query SecretString --output text | jq -r .password)@XE as sysdba\"' 2>/dev/null | grep -q '1'"
fi

echo ""
echo "4. Confluent Cloud Validation"
echo "------------------------------"

validate "Confluent CLI authenticated" \
  "confluent environment list 2>/dev/null | grep -q ."

if [ -n "$CONFLUENT_ENV_ID" ]; then
  validate "Kafka cluster accessible" \
    "confluent kafka cluster list --environment $CONFLUENT_ENV_ID | grep -q ."

  validate "Schema Registry available" \
    "confluent schema-registry cluster describe --environment $CONFLUENT_ENV_ID 2>/dev/null | grep -q 'ENDPOINT'"
fi

echo ""
echo "5. CDC Connector Validation"
echo "----------------------------"

if [ -n "$CONNECTOR_ID" ]; then
  validate "Connector exists" \
    "confluent connect cluster list --environment $CONFLUENT_ENV_ID | grep -q ."

  validate "Connector status RUNNING" \
    "confluent connect cluster describe $CONNECTOR_ID --environment $CONFLUENT_ENV_ID | grep -q 'RUNNING'"

  validate "CDC topics created" \
    "confluent kafka topic list --cluster $CONFLUENT_CLUSTER_ID --environment $CONFLUENT_ENV_ID | grep -q 'XEPDB1.ORDERMGMT'"
fi

echo ""
echo "=========================================="
echo " Validation Summary"
echo "=========================================="
echo -e "${GREEN}Passed: $VALIDATION_PASSED${NC}"
echo -e "${RED}Failed: $VALIDATION_FAILED${NC}"
echo ""

if [ $VALIDATION_FAILED -eq 0 ]; then
  echo -e "${GREEN}✓ All validations passed! Deployment is healthy.${NC}"
  exit 0
else
  echo -e "${RED}✗ Some validations failed. Check logs above.${NC}"
  exit 1
fi
