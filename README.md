# Oracle XStream CDC Lab

Hands-on lab environment for learning Oracle Change Data Capture with XStream and Confluent Cloud.

## 🚀 Quick Start

Deploy a complete Oracle CDC environment in 5 minutes:

```bash
# Clone repository
git clone https://github.com/ManiselvanSE/oracle-xstream-cdc-lab.git
cd oracle-xstream-cdc-lab/lab

# Configure your credentials
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your AWS and Confluent Cloud credentials

# Deploy
terraform init
terraform apply

# Validate (wait 10-15 minutes for Oracle setup)
./validate-lab.sh
```

**Cost**: ~$0.30/hour (~$7/day if running 24/7)

## 📋 What You'll Get

This lab automatically deploys:

- ✅ **Oracle 21c Express Edition** on AWS EC2 with Docker
- ✅ **XStream Outbound Server** (XOUT) properly configured
- ✅ **Sample ORDERMGMT Schema** - 13 tables with 319 customer records
- ✅ **Confluent Cloud** Kafka cluster (Basic tier)
- ✅ **Schema Registry** (ADVANCED package)
- ✅ **CDC Connector** capturing changes from Oracle to Kafka
- ✅ **13 Kafka Topics** (oracle_XEPDB1.ORDERMGMT.*)

## 🎓 What You'll Learn

- How Oracle XStream CDC works
- How to configure XStream outbound servers
- Oracle CDB vs PDB architecture
- Confluent Cloud Kafka and Schema Registry
- CDC connector configuration and troubleshooting
- How changes flow from Oracle to Kafka in real-time
- Infrastructure as Code with Terraform

## 📚 Complete Documentation

**[→ See LAB_RUNBOOK.md for complete step-by-step instructions](LAB_RUNBOOK.md)**

The runbook includes:
- Prerequisites and setup
- Deployment instructions
- Validation procedures
- Testing CDC end-to-end
- Consuming data from Kafka
- Troubleshooting common issues
- Cost management tips
- Clean up instructions

## 🏗️ Architecture

```
┌────────────────────────────────────────────────┐
│           AWS (EC2 Instance)                   │
│  ┌──────────────────────────────────────────┐ │
│  │  Docker Container                        │ │
│  │  - Oracle 21c Express Edition            │ │
│  │  - XStream Outbound Server (XOUT)        │ │
│  │  - ORDERMGMT Schema (13 tables)          │ │
│  │  - 319 Customer Records                  │ │
│  └──────────────────────────────────────────┘ │
└────────────────┬───────────────────────────────┘
                 │ Port 1521 (HTTPS/TLS)
                 ▼
┌────────────────────────────────────────────────┐
│         Confluent Cloud                        │
│  - Kafka Cluster (Basic)                      │
│  - Schema Registry (ADVANCED)                 │
│  - CDC Connector (Fully Managed)              │
│  - Topics: oracle_XEPDB1.ORDERMGMT.*          │
└────────────────────────────────────────────────┘
```

## ⚙️ Prerequisites

**Required Accounts:**
- AWS Account with EC2 permissions
- Confluent Cloud Account ([free trial available](https://confluent.cloud))

**Required Tools:**
- Terraform >= 1.5
- AWS CLI configured
- SSH key pair in AWS

## 🧪 Testing Your Deployment

After deployment completes:

```bash
# 1. SSH to Oracle instance
ssh -i ~/.ssh/your-key.pem ec2-user@<ORACLE_IP>

# 2. Insert test data
docker exec -it oracle-cdc bash
sqlplus ordermgmt/<password>@XEPDB1

INSERT INTO customers VALUES (99999, 'Test', 'User', 'test@example.com', ...);
COMMIT;

# 3. Verify data flows to Kafka
# Log into Confluent Cloud console
# Navigate to Topics → oracle_XEPDB1.ORDERMGMT.CUSTOMERS
# See your test record appear!
```

## 🧹 Clean Up

Remove all resources when you're done:

```bash
terraform destroy
```

This removes:
- Oracle EC2 instance
- Confluent Cloud environment and cluster
- All Kafka topics and data
- CDC connector

**Time**: ~3 minutes  
**Cost**: $0 after cleanup

## 📊 Lab Statistics

| Metric | Value |
|--------|-------|
| Setup Time | < 5 minutes |
| Automated Deployment | 15-20 minutes |
| Hourly Cost | ~$0.30 |
| Daily Cost (24/7) | ~$7.20 |
| Oracle Tables | 13 |
| Sample Records | 319 |
| Kafka Topics Created | 13 |
| Terraform Files | 8 |
| Lines of Code | 1,000+ |

## 🔍 Repository Contents

```
oracle-xstream-cdc-lab/
├── lab/                          # Main lab environment
│   ├── main.tf                   # Complete infrastructure
│   ├── variables.tf              # Configuration options
│   ├── outputs.tf                # Connection details
│   ├── user-data.sh              # Oracle setup automation
│   ├── validate-lab.sh           # Validation script
│   └── terraform.tfvars.example  # Configuration template
├── LAB_RUNBOOK.md               # Complete instructions (30+ pages)
└── modules/
    ├── secrets-manager/          # AWS Secrets Manager integration
    └── aws-oracle-db/scripts/    # Oracle SQL setup scripts
```

## 🎯 Next Steps

1. Read **[LAB_RUNBOOK.md](LAB_RUNBOOK.md)** for detailed instructions
2. Deploy the lab environment
3. Practice inserting/updating/deleting data
4. Watch changes flow to Kafka in real-time
5. Explore Confluent Cloud features
6. Learn CDC concepts hands-on

## ❓ Troubleshooting

See **Section 8: Troubleshooting** in [LAB_RUNBOOK.md](LAB_RUNBOOK.md) for common issues and solutions.

Quick checks:
- Wait 10-15 minutes for Oracle setup to complete
- Run `./validate-lab.sh` to verify deployment
- Check Oracle setup: `ssh ec2-user@<IP> "docker logs oracle-cdc"`
- Verify connector status in Confluent Cloud console

---

**Ready to get started?** → [LAB_RUNBOOK.md](LAB_RUNBOOK.md)
