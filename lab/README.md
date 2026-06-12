# Oracle XStream CDC Lab Environment

This lab provides a complete, hands-on environment to practice Oracle Change Data Capture (CDC) using XStream and Confluent Cloud.

## What You'll Build

- **Oracle Database 21c** on AWS EC2 with XStream configured
- **Confluent Cloud** Kafka cluster with Schema Registry
- **CDC Connector** capturing changes from Oracle to Kafka topics
- **Sample Data** (ORDERMGMT schema with 13 tables, 319 customers)

## Prerequisites

1. **AWS Account** with permissions to create EC2, Security Groups
2. **Confluent Cloud Account** (free trial available at https://confluent.cloud)
3. **Terraform** >= 1.5 installed
4. **AWS CLI** configured with your credentials
5. **SSH Key Pair** in AWS (for EC2 access)

## Quick Start

```bash
# 1. Clone repository
git clone <repository-url>
cd oracle-cdc-xstream-deployment/lab

# 2. Copy and edit configuration
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# 3. Set Confluent Cloud credentials
export TF_VAR_confluent_cloud_api_key="your-key"
export TF_VAR_confluent_cloud_api_secret="your-secret"

# 4. Deploy
terraform init
terraform plan
terraform apply

# 5. Validate (after 10-15 minutes for Oracle to be ready)
./validate-lab.sh
```

## What's Included

- `main.tf` - Complete infrastructure definition
- `variables.tf` - All configurable parameters
- `outputs.tf` - Connection details and URLs
- `terraform.tfvars.example` - Configuration template
- `validate-lab.sh` - Automated validation script
- `LAB_RUNBOOK.md` - Step-by-step guide

## Cost Estimate

- **AWS** (Oracle EC2): ~$0.20/hour (t2.xlarge)
- **Confluent Cloud** (Basic cluster): ~$0.11/hour
- **Total**: ~$0.31/hour (~$7.50/day if running 24/7)

**Recommendation**: Stop EC2 instance when not in use to save costs.

## Next Steps

See **[LAB_RUNBOOK.md](LAB_RUNBOOK.md)** for detailed instructions.

## Support

- GitHub Issues: <repository-issues-url>
- Confluent Community: https://forum.confluent.io
- Oracle Community: https://community.oracle.com
