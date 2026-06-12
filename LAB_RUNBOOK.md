# Oracle XStream CDC Lab - Complete Runbook

This runbook provides step-by-step instructions to deploy, test, and tear down your Oracle XStream CDC learning lab.

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [Initial Setup](#2-initial-setup)
3. [Deploy the Lab](#3-deploy-the-lab)
4. [Validate Deployment](#4-validate-deployment)
5. [Explore Oracle Database](#5-explore-oracle-database)
6. [Test CDC Connector](#6-test-cdc-connector)
7. [Consume Data from Kafka](#7-consume-data-from-kafka)
8. [Troubleshooting](#8-troubleshooting)
9. [Clean Up](#9-clean-up)
10. [Cost Management](#10-cost-management)

---

## 1. Prerequisites

### 1.1 Required Accounts

- **AWS Account** with administrator access
- **Confluent Cloud Account** ([Sign up free](https://confluent.cloud))
- **Credit card** for AWS (charges apply) and Confluent Cloud

### 1.2 Required Tools

Install these tools on your local machine:

```bash
# Terraform (>= 1.5)
brew install terraform  # macOS
# or download from https://www.terraform.io/downloads

# AWS CLI
brew install awscli  # macOS
# or download from https://aws.amazon.com/cli/

# Confluent CLI (optional but recommended)
brew install confluentinc/tap/cli  # macOS
# or download from https://docs.confluent.io/confluent-cli/current/install.html

# jq (for JSON processing)
brew install jq  # macOS
```

### 1.3 AWS Setup

```bash
# Configure AWS credentials
aws configure
# Enter your:
#   AWS Access Key ID
#   AWS Secret Access Key
#   Default region: us-east-1
#   Default output format: json

# Create SSH key pair in AWS (if you don't have one)
aws ec2 create-key-pair \
  --key-name oracle-cdc-lab \
  --query 'KeyMaterial' \
  --output text > ~/.ssh/oracle-cdc-lab.pem

chmod 400 ~/.ssh/oracle-cdc-lab.pem
```

### 1.4 Confluent Cloud Setup

```bash
# Get Confluent Cloud API credentials:
# 1. Log in to https://confluent.cloud
# 2. Go to Settings > API Keys
# 3. Click "+ Add key"
# 4. Select "Cloud resource management"
# 5. Save the Key and Secret (you won't see them again!)
```

---

## 2. Initial Setup

### 2.1 Get Your Public IP

```bash
# Find your public IP (needed for SSH access)
curl ifconfig.me
# Example output: 203.0.113.42

# Add /32 to make it a CIDR block
# Example: 203.0.113.42/32
```

### 2.2 Clone Repository

```bash
git clone https://github.com/your-org/oracle-cdc-xstream-deployment.git
cd oracle-cdc-xstream-deployment/lab
```

### 2.3 Configure Your Lab

```bash
# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
nano terraform.tfvars
```

**terraform.tfvars** example:

```hcl
ssh_key_name = "oracle-cdc-lab"       # Your AWS key pair name
my_ip        = "203.0.113.42/32"      # Your public IP from step 2.1
owner_email  = "you@example.com"

# Set via environment variables (more secure) or uncomment below:
# confluent_cloud_api_key    = "ABCD1234EFGH5678"
# confluent_cloud_api_secret = "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
```

### 2.4 Set Confluent Cloud Credentials (Recommended)

```bash
# Export as environment variables (more secure than storing in terraform.tfvars)
export TF_VAR_confluent_cloud_api_key="YOUR_CONFLUENT_API_KEY"
export TF_VAR_confluent_cloud_api_secret="YOUR_CONFLUENT_API_SECRET"
```

---

## 3. Deploy the Lab

### 3.1 Initialize Terraform

```bash
cd lab
terraform init
```

**Expected output:**
```
Initializing the backend...
Initializing provider plugins...
- Finding latest version of hashicorp/aws...
- Finding latest version of confluentinc/confluent...
...
Terraform has been successfully initialized!
```

### 3.2 Review Deployment Plan

```bash
terraform plan
```

This shows you what will be created:
- 1 AWS EC2 instance (Oracle database)
- 1 AWS Security Group
- 1 Confluent Cloud Environment
- 1 Kafka Cluster (BASIC tier)
- 1 Schema Registry
- 4 Service Accounts
- Multiple API keys
- 1 Oracle CDC Connector

**Estimated cost**: ~$0.31/hour (~$7.50/day if left running)

### 3.3 Deploy

```bash
terraform apply
```

Type `yes` when prompted.

**Deployment time**: 3-5 minutes for Terraform, then 10-15 minutes for Oracle setup to complete in the background.

### 3.4 Save Important Outputs

```bash
# View all connection details
terraform output lab_summary

# Save passwords securely
terraform output -raw oracle_sys_password > ~/.oracle-sys-password.txt
terraform output -raw oracle_ggadmin_password > ~/.oracle-ggadmin-password.txt
terraform output -raw oracle_ordermgmt_password > ~/.oracle-ordermgmt-password.txt

chmod 600 ~/.oracle-*-password.txt
```

---

## 4. Validate Deployment

### 4.1 Wait for Oracle Setup

Oracle setup runs in the background via EC2 user data. Wait 10-15 minutes.

```bash
# Get Oracle EC2 public IP
ORACLE_IP=$(terraform output -raw oracle_public_ip)

# SSH to Oracle instance
ssh -i ~/.ssh/oracle-cdc-lab.pem ec2-user@$ORACLE_IP

# Watch setup progress
tail -f /var/log/oracle-cdc-setup.log

# Or check Docker logs
docker logs oracle-cdc --tail 100 -f
```

**Look for this message:**
```
===== Oracle CDC Lab Setup COMPLETED SUCCESSFULLY =====
```

### 4.2 Run Validation Script

```bash
# Exit from Oracle SSH session (Ctrl+D)

# Run automated validation
./validate-lab.sh
```

**Expected output:**
```
==========================================
 Oracle XStream CDC Lab Validation
==========================================

1. AWS Infrastructure
---------------------
Checking: Oracle EC2 instance running ... ✓ PASS
Checking: Oracle reachable on port 1521 ... ✓ PASS
Checking: SSH access to Oracle ... ✓ PASS

2. Oracle Database
------------------
Checking: Docker container running ... ✓ PASS
Checking: ORDERMGMT schema exists with 13 tables ... ✓ PASS
Checking: XStream outbound server (XOUT) exists ... ✓ PASS
Checking: Sample data loaded (319 customers) ... ✓ PASS

3. Confluent Cloud
------------------
Checking: Confluent CLI available ... ✓ PASS
Checking: Kafka cluster accessible ... ✓ PASS
Checking: Schema Registry available ... ✓ PASS

4. CDC Connector
----------------
Connector ID: lcc-xxxxx
Check connector status at: https://confluent.cloud

==========================================
 Validation Summary
==========================================
Passed: 10
Failed: 0

✓ Lab is fully operational!
```

### 4.3 Check Confluent Cloud Console

1. Go to https://confluent.cloud
2. Navigate to your environment (shown in terraform output)
3. Click on your Kafka cluster
4. Go to **Connectors**
5. Find "oracle-xstream-cdc-lab"
6. Status should be **RUNNING**

---

## 5. Explore Oracle Database

### 5.1 Connect to Oracle

```bash
# SSH to Oracle EC2
ORACLE_IP=$(terraform output -raw oracle_public_ip)
ssh -i ~/.ssh/oracle-cdc-lab.pem ec2-user@$ORACLE_IP

# Enter Oracle container
docker exec -it oracle-cdc bash

# Connect as ORDERMGMT user
sqlplus ordermgmt/$(cat ~/.oracle-ordermgmt-password.txt)@XEPDB1
```

### 5.2 Explore Sample Schema

```sql
-- List all tables (should be 13)
SELECT table_name FROM user_tables ORDER BY table_name;

-- Expected tables:
-- CUSTOMERS, ORDERS, ORDER_ITEMS, PRODUCTS, PRODUCT_CATEGORIES,
-- WAREHOUSES, LOCATIONS, EMPLOYEES, DEPARTMENTS, INVENTORIES,
-- SHIPMENTS, REGIONS, COUNTRIES

-- View customer data (319 rows)
SELECT COUNT(*) FROM customers;
SELECT * FROM customers WHERE ROWNUM <= 5;

-- View orders
SELECT COUNT(*) FROM orders;
SELECT * FROM orders WHERE ROWNUM <= 5;

-- Check supplemental logging (required for CDC)
SELECT table_name, log_group_type 
FROM user_log_groups 
WHERE table_name = 'CUSTOMERS';
```

### 5.3 Verify XStream Configuration

```sql
-- Connect as SYS to check XStream
CONNECT sys/$(cat ~/.oracle-sys-password.txt)@XE AS SYSDBA

-- Check XStream outbound server
SELECT server_name, capture_name, source_database, status
FROM dba_xstream_outbound;

-- Should show:
-- SERVER_NAME  CAPTURE_NAME     SOURCE_DATABASE  STATUS
-- XOUT         CONFLUENT_XOUT   XE               ENABLED

-- Check capture process
SELECT capture_name, status, purpose
FROM dba_capture;

-- Verify PDB configuration
SELECT name, open_mode FROM v$pdbs;
```

---

## 6. Test CDC Connector

### 6.1 Insert Test Data

```sql
-- Connect as ORDERMGMT
CONNECT ordermgmt/$(cat ~/.oracle-ordermgmt-password.txt)@XEPDB1

-- Insert a new customer
INSERT INTO customers (
    customer_id, first_name, last_name, email, 
    phone_number, address, city, state, 
    zip_code, country, registration_date
) VALUES (
    99999, 'Test', 'User', 'test@example.com',
    '555-0100', '123 Test St', 'TestCity', 'TS',
    '12345', 'TestLand', SYSDATE
);

COMMIT;

-- Insert an order
INSERT INTO orders (
    order_id, customer_id, order_date, status, total_amount
) VALUES (
    99999, 99999, SYSDATE, 'PENDING', 100.00
);

COMMIT;

-- Verify insert
SELECT * FROM customers WHERE customer_id = 99999;
SELECT * FROM orders WHERE order_id = 99999;
```

### 6.2 Check CDC Latency

```sql
-- Check how quickly CDC is capturing changes
SELECT server_name, capture_name, 
       TO_CHAR(capture_message_create_time, 'YYYY-MM-DD HH24:MI:SS') AS last_capture
FROM gv$xstream_outbound_server;
```

---

## 7. Consume Data from Kafka

### 7.1 Using Confluent Cloud Console

1. Go to https://confluent.cloud
2. Navigate to your cluster
3. Click **Topics** in left menu
4. Find topic: `oracle_XEPDB1.ORDERMGMT.CUSTOMERS`
5. Click **Messages** tab
6. Set offset to **Beginning**
7. Look for your test record (customer_id = 99999)

### 7.2 Using Confluent CLI

```bash
# Set up Confluent CLI
export CONFLUENT_API_KEY=$(terraform output -raw kafka_api_key)
export CONFLUENT_API_SECRET=$(terraform output -raw kafka_api_secret)
export CONFLUENT_ENVIRONMENT_ID=$(terraform output -raw confluent_environment_id)
export CONFLUENT_CLUSTER_ID=$(terraform output -raw confluent_cluster_id)

# List topics
confluent kafka topic list \
  --environment $CONFLUENT_ENVIRONMENT_ID \
  --cluster $CONFLUENT_CLUSTER_ID

# Consume from CUSTOMERS topic
confluent kafka topic consume oracle_XEPDB1.ORDERMGMT.CUSTOMERS \
  --from-beginning \
  --environment $CONFLUENT_ENVIRONMENT_ID \
  --cluster $CONFLUENT_CLUSTER_ID \
  --api-key $CONFLUENT_API_KEY \
  --api-secret $CONFLUENT_API_SECRET
```

### 7.3 Using kafkacat (kcat)

```bash
# Install kafkacat
brew install kcat  # macOS

# Get connection details
BOOTSTRAP=$(terraform output -raw confluent_bootstrap_endpoint)
API_KEY=$(terraform output -raw kafka_api_key)
API_SECRET=$(terraform output -raw kafka_api_secret)

# Consume messages
kcat -b $BOOTSTRAP \
  -X security.protocol=SASL_SSL \
  -X sasl.mechanisms=PLAIN \
  -X sasl.username="$API_KEY" \
  -X sasl.password="$API_SECRET" \
  -C -t oracle_XEPDB1.ORDERMGMT.CUSTOMERS \
  -o beginning
```

### 7.4 Verify All 13 Tables

```bash
# List all CDC topics created
confluent kafka topic list \
  --environment $CONFLUENT_ENVIRONMENT_ID \
  --cluster $CONFLUENT_CLUSTER_ID \
  | grep "oracle_XEPDB1.ORDERMGMT"

# Expected topics (13 total):
# oracle_XEPDB1.ORDERMGMT.CUSTOMERS
# oracle_XEPDB1.ORDERMGMT.ORDERS
# oracle_XEPDB1.ORDERMGMT.ORDER_ITEMS
# oracle_XEPDB1.ORDERMGMT.PRODUCTS
# oracle_XEPDB1.ORDERMGMT.PRODUCT_CATEGORIES
# oracle_XEPDB1.ORDERMGMT.WAREHOUSES
# oracle_XEPDB1.ORDERMGMT.LOCATIONS
# oracle_XEPDB1.ORDERMGMT.EMPLOYEES
# oracle_XEPDB1.ORDERMGMT.DEPARTMENTS
# oracle_XEPDB1.ORDERMGMT.INVENTORIES
# oracle_XEPDB1.ORDERMGMT.SHIPMENTS
# oracle_XEPDB1.ORDERMGMT.REGIONS
# oracle_XEPDB1.ORDERMGMT.COUNTRIES
```

---

## 8. Troubleshooting

### 8.1 Connector Status: FAILED

**Check connector logs in Confluent Cloud:**
1. Go to your connector in Confluent Cloud console
2. Click **Settings** → **View logs**
3. Look for error messages

**Common issues:**

**ORA-28000: Account is locked**
```bash
# SSH to Oracle
ssh -i ~/.ssh/oracle-cdc-lab.pem ec2-user@$ORACLE_IP

# Unlock C##GGADMIN
docker exec oracle-cdc bash -c "
echo \"ALTER USER c##ggadmin ACCOUNT UNLOCK CONTAINER=ALL;\" | \
sqlplus -s sys/$(terraform output -raw oracle_sys_password)@XE as sysdba
"
```

**ORA-26666: Cannot create XStream outbound server**
```bash
# Drop and recreate XStream server
docker exec oracle-cdc bash -c "
echo \"
BEGIN
   DBMS_XSTREAM_ADM.DROP_OUTBOUND('XOUT');
END;
/
\" | sqlplus -s c##ggadmin/$(terraform output -raw oracle_ggadmin_password)@XE
"

# Then restart connector in Confluent Cloud console
```

**Connection timeout**
- Check Oracle security group allows inbound on port 1521
- Verify Oracle EC2 instance is running
- Check Docker container is running: `docker ps`

### 8.2 No Data Flowing

**Check Oracle is capturing changes:**
```sql
CONNECT sys/$(cat ~/.oracle-sys-password.txt)@XE AS SYSDBA

-- Check capture lag
SELECT capture_name, state, total_messages_captured
FROM v$xstream_capture;

-- Should show CAPTURING state with increasing message count
```

**Check supplemental logging:**
```sql
-- Verify database-level
SELECT supplemental_log_data_min, supplemental_log_data_all
FROM v$database;

-- Should be: YES, YES

-- Verify table-level
SELECT table_name FROM user_log_groups 
WHERE owner = 'ORDERMGMT' AND log_group_type = 'ALL COLUMN LOGGING';

-- Should list all 13 tables
```

### 8.3 SSH Connection Issues

```bash
# Verify key permissions
chmod 400 ~/.ssh/oracle-cdc-lab.pem

# Test connection
ssh -v -i ~/.ssh/oracle-cdc-lab.pem ec2-user@$ORACLE_IP

# If "Permission denied (publickey)":
# - Verify key name in terraform.tfvars matches AWS key pair
# - Check key file path is correct
```

### 8.4 Oracle Container Not Running

```bash
# SSH to EC2
ssh -i ~/.ssh/oracle-cdc-lab.pem ec2-user@$ORACLE_IP

# Check Docker status
sudo systemctl status docker

# Check containers
docker ps -a

# Restart Oracle container if stopped
docker start oracle-cdc

# Check logs
docker logs oracle-cdc --tail 100
```

---

## 9. Clean Up

### 9.1 Destroy Lab Infrastructure

```bash
# From lab directory
cd lab

# Destroy all resources
terraform destroy
```

Type `yes` when prompted.

**This will delete:**
- Oracle EC2 instance
- Confluent Cloud environment (including cluster, topics, connectors)
- All API keys
- All data

**Time**: 3-5 minutes

### 9.2 Verify Clean Up

```bash
# Check AWS
aws ec2 describe-instances \
  --filters "Name=tag:Project,Values=Oracle-CDC-XStream-Lab" \
  --query 'Reservations[*].Instances[*].[InstanceId,State.Name]' \
  --output table

# Should show empty or "terminated"

# Check Confluent Cloud
confluent environment list
# Your lab environment should be gone
```

### 9.3 Clean Up Local Files

```bash
# Remove passwords
rm ~/.oracle-*-password.txt

# Remove Terraform state (optional - only if you're done completely)
cd lab
rm -rf .terraform terraform.tfstate*
```

---

## 10. Cost Management

### 10.1 Hourly Costs

| Component | Type | Hourly Cost |
|-----------|------|-------------|
| Oracle EC2 | t2.xlarge | ~$0.19 |
| Confluent Kafka | BASIC | ~$0.11 |
| Schema Registry | ADVANCED | Included |
| **Total** | | **~$0.30/hour** |

**Daily**: ~$7.20 (24 hours)  
**Weekly**: ~$50.40 (7 days)  
**Monthly**: ~$216 (30 days)

### 10.2 Cost Optimization Tips

**For Learning/Testing:**

1. **Stop EC2 when not in use**
   ```bash
   INSTANCE_ID=$(terraform output -raw oracle_public_ip | xargs -I {} \
     aws ec2 describe-instances \
     --filters "Name=ip-address,Values={}" \
     --query 'Reservations[*].Instances[*].InstanceId' \
     --output text)
   
   # Stop instance
   aws ec2 stop-instances --instance-ids $INSTANCE_ID
   
   # Start later
   aws ec2 start-instances --instance-ids $INSTANCE_ID
   ```

2. **Use smaller instance type** (edit terraform.tfvars):
   ```hcl
   instance_type = "t2.large"  # 2 vCPU, 8GB - ~$0.10/hr
   ```

3. **Delete when done**: Always run `terraform destroy` after practice

**For Production:**
- Use `cluster_type = "STANDARD"` for better performance
- Use larger EC2 instances (m6i.xlarge or larger)
- Enable automated backups
- Set up monitoring and alerts

---

## Additional Resources

- **Confluent Documentation**: https://docs.confluent.io/cloud/current/connectors/cc-oracle-cdc-source/cc-oracle-cdc-source.html
- **Oracle XStream Guide**: https://docs.oracle.com/en/database/oracle/oracle-database/21/xstrm/
- **Terraform AWS Provider**: https://registry.terraform.io/providers/hashicorp/aws/latest/docs
- **Terraform Confluent Provider**: https://registry.terraform.io/providers/confluentinc/confluent/latest/docs

## Support

- **GitHub Issues**: [Report issues](https://github.com/your-org/oracle-cdc-xstream-deployment/issues)
- **Confluent Community**: https://forum.confluent.io
- **Oracle Community**: https://community.oracle.com

---

**Happy Learning!** 🎓
