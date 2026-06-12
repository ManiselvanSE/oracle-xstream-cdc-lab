#!/bin/bash
# Oracle XStream CDC Lab Validation Script

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASSED=0
FAILED=0

check() {
    local name="$1"
    local command="$2"

    echo -n "Checking: $name ... "

    if eval "$command" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}"
        ((PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        ((FAILED++))
        return 1
    fi
}

echo "=========================================="
echo " Oracle XStream CDC Lab Validation"
echo "=========================================="
echo ""

# Get outputs from Terraform
echo "Retrieving lab configuration..."
ORACLE_IP=$(terraform output -raw oracle_public_ip 2>/dev/null || echo "")
CONFLUENT_ENV=$(terraform output -raw confluent_environment_id 2>/dev/null || echo "")
CONNECTOR_ID=$(terraform output -raw connector_id 2>/dev/null || echo "")

if [ -z "$ORACLE_IP" ]; then
    echo -e "${RED}ERROR: Cannot get Oracle IP from terraform outputs${NC}"
    echo "Make sure you've run 'terraform apply' first"
    exit 1
fi

echo ""
echo "1. AWS Infrastructure"
echo "---------------------"
check "Oracle EC2 instance running" \
    "aws ec2 describe-instances --filters Name=tag:Name,Values=oracle-cdc-lab-* Name=instance-state-name,Values=running --query 'Reservations[*].Instances[*].InstanceId' --output text | grep -q ."

check "Oracle reachable on port 1521" \
    "timeout 5 bash -c '</dev/tcp/$ORACLE_IP/1521' 2>/dev/null"

check "SSH access to Oracle" \
    "timeout 10 ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 ec2-user@$ORACLE_IP 'echo connected' 2>/dev/null | grep -q connected"

echo ""
echo "2. Oracle Database"
echo "------------------"
if check "Docker container running" \
    "ssh -o StrictHostKeyChecking=no ec2-user@$ORACLE_IP 'docker ps | grep oracle-cdc' 2>/dev/null"; then

    check "ORDERMGMT schema exists with 13 tables" \
        "ssh -o StrictHostKeyChecking=no ec2-user@$ORACLE_IP 'docker exec oracle-cdc bash -c \"echo \\\"SELECT COUNT(*) FROM dba_tables WHERE owner=\\\\\\\"ORDERMGMT\\\\\\\"  ;\\\" | sqlplus -s sys/\$(terraform output -raw oracle_sys_password)@XE as sysdba\"' 2>/dev/null | grep -o '[0-9]*' | grep 13"

    check "XStream outbound server (XOUT) exists" \
        "ssh -o StrictHostKeyChecking=no ec2-user@$ORACLE_IP 'docker exec oracle-cdc bash -c \"echo \\\"SELECT server_name FROM dba_xstream_outbound;\\\" | sqlplus -s sys/\$(terraform output -raw oracle_sys_password)@XE as sysdba\"' 2>/dev/null | grep -q XOUT"

    check "Sample data loaded (319 customers)" \
        "ssh -o StrictHostKeyChecking=no ec2-user@$ORACLE_IP 'docker exec oracle-cdc bash -c \"echo \\\"SELECT COUNT(*) FROM customers;\\\" | sqlplus -s ordermgmt/\$(terraform output -raw oracle_ordermgmt_password)@XEPDB1\"' 2>/dev/null | grep -o '[0-9]*' | grep 319"
fi

echo ""
echo "3. Confluent Cloud"
echo "------------------"
check "Confluent CLI available" \
    "command -v confluent"

if [ -n "$CONFLUENT_ENV" ]; then
    check "Kafka cluster accessible" \
        "confluent kafka cluster list --environment $CONFLUENT_ENV 2>/dev/null | grep -q ."

    check "Schema Registry available" \
        "terraform output -raw confluent_schema_registry_url | grep -q https"
fi

echo ""
echo "4. CDC Connector"
echo "----------------"
if [ -n "$CONNECTOR_ID" ]; then
    echo "Connector ID: $CONNECTOR_ID"
    echo "Check connector status at: https://confluent.cloud"
    echo ""
    echo "Expected topics to be created:"
    echo "  - oracle_XEPDB1.ORDERMGMT.CUSTOMERS"
    echo "  - oracle_XEPDB1.ORDERMGMT.ORDERS"
    echo "  - oracle_XEPDB1.ORDERMGMT.ORDER_ITEMS"
    echo "  - ... (13 topics total)"
fi

echo ""
echo "=========================================="
echo " Validation Summary"
echo "=========================================="
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ Lab is fully operational!${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Log into Confluent Cloud: https://confluent.cloud"
    echo "2. Navigate to your environment: $(terraform output -raw confluent_environment_id 2>/dev/null || echo '')"
    echo "3. Check connector status (should be RUNNING)"
    echo "4. Browse topics starting with 'oracle_XEPDB1.ORDERMGMT'"
    echo "5. Consume messages from any topic"
    echo ""
    echo "To test end-to-end:"
    echo "  ssh ec2-user@$ORACLE_IP"
    echo "  docker exec -it oracle-cdc bash"
    echo "  sqlplus ordermgmt/\$(cat password.txt)@XEPDB1"
    echo "  INSERT INTO customers VALUES (9999, 'Test', 'User', 'test@example.com', ...);"
    echo "  COMMIT;"
    echo ""
    echo "Then consume from Kafka to see the change!"
    exit 0
else
    echo -e "${YELLOW}Some checks failed. Review errors above.${NC}"
    echo ""
    echo "Common issues:"
    echo "  - Oracle setup takes 10-15 minutes - wait and try again"
    echo "  - SSH key not added to ssh-agent"
    echo "  - Confluent CLI not installed"
    exit 1
fi
