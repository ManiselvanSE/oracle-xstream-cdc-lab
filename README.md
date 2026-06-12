# Oracle CDC XStream Deployment

[![Terraform](https://img.shields.io/badge/Terraform-1.5+-purple.svg)](https://www.terraform.io/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Maintained](https://img.shields.io/badge/Maintained-Yes-green.svg)](https://github.com/your-org/oracle-cdc-xstream-deployment)

Production-ready Terraform infrastructure for deploying Oracle Change Data Capture (CDC) with Confluent Cloud XStream connector.

## 🚀 Quick Start

```bash
# Clone repository
git clone https://github.com/your-org/oracle-cdc-xstream-deployment.git
cd oracle-cdc-xstream-deployment

# Configure AWS credentials
aws configure

# Deploy to development environment
cd environments/dev
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"

# Validate deployment
cd ../../scripts
./validate-deployment.sh dev
```

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Documentation](#documentation)
- [Modules](#modules)
- [Environments](#environments)
- [CI/CD](#cicd)
- [Security](#security)
- [Cost Estimation](#cost-estimation)
- [Support](#support)
- [Contributing](#contributing)
- [License](#license)

## 🎯 Overview

This repository provides enterprise-grade Terraform automation for deploying Oracle CDC using Confluent Cloud's XStream connector. It includes:

- **Fully Automated Deployment** - Complete infrastructure provisioning end-to-end
- **Multi-Environment Support** - Dev, Staging, and Production configurations
- **Security Best Practices** - AWS Secrets Manager, encrypted state, no hardcoded credentials
- **Comprehensive Monitoring** - Prometheus, Grafana, CloudWatch integration
- **Production Ready** - Tested, validated, and customer-proven

### Key Features

✅ **Zero Hardcoded Credentials** - All secrets in AWS Secrets Manager  
✅ **Modular Design** - Reusable Terraform modules  
✅ **Remote State** - S3 backend with DynamoDB locking  
✅ **CI/CD Ready** - GitHub Actions workflows included  
✅ **Auto-Recovery** - Health checks and auto-restart  
✅ **Comprehensive Docs** - Runbooks, guides, and troubleshooting  

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         AWS Cloud (us-east-1)                    │
│                                                                   │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                     VPC (10.0.0.0/16)                     │  │
│  │                                                            │  │
│  │  ┌─────────────────┐        ┌──────────────────────┐    │  │
│  │  │ Oracle EC2      │        │ Secrets Manager       │    │  │
│  │  │ - Oracle 21c/   │◄───────┤ - DB Passwords        │    │  │
│  │  │   26ai          │        │ - API Keys            │    │  │
│  │  │ - XStream       │        │ - Credentials         │    │  │
│  │  │   Outbound      │        └──────────────────────┘    │  │
│  │  └────────┬────────┘                                     │  │
│  │           │ Port 1521                                     │  │
│  └───────────┼───────────────────────────────────────────────┘  │
└──────────────┼───────────────────────────────────────────────────┘
               │ HTTPS/TLS
               ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Confluent Cloud                             │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Environment: demo-xstream-cdc                            │  │
│  │  ├─ Kafka Cluster (Basic/Standard/Dedicated)             │  │
│  │  ├─ Schema Registry (ADVANCED)                           │  │
│  │  ├─ CDC Connector (Fully Managed)                        │  │
│  │  └─ Topics: XEPDB1.ORDERMGMT.*                          │  │
│  └──────────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────────────┘
```

[See detailed architecture →](docs/ARCHITECTURE.md)

## 📦 Prerequisites

### Required Tools

| Tool | Minimum Version | Purpose |
|------|----------------|---------|
| [Terraform](https://www.terraform.io/downloads) | 1.5.0+ | Infrastructure provisioning |
| [AWS CLI](https://aws.amazon.com/cli/) | 2.0+ | AWS access |
| [Confluent CLI](https://docs.confluent.io/confluent-cli/current/install.html) | 3.0+ | Confluent Cloud management |
| [Docker](https://www.docker.com/) | 20.0+ | Local testing (optional) |
| [jq](https://stedolan.github.io/jq/) | 1.6+ | JSON processing |

### Required Accounts & Credentials

- **AWS Account** with admin permissions
- **Confluent Cloud Account** ([Sign up](https://www.confluent.io/confluent-cloud/))
- **SSH Key Pair** for EC2 access
- **GitHub Account** (for CI/CD)

### Network Requirements

- Outbound HTTPS (443) to Confluent Cloud
- Inbound SSH (22) from your IP
- Inbound Oracle (1521) from Confluent Cloud IPs

## 🚀 Getting Started

### 1. Initial Setup

```bash
# Clone repository
git clone https://github.com/your-org/oracle-cdc-xstream-deployment.git
cd oracle-cdc-xstream-deployment

# Copy example configuration
cp terraform.tfvars.example environments/dev/terraform.tfvars

# Edit configuration with your values
vi environments/dev/terraform.tfvars
```

### 2. Configure Secrets

```bash
# Set up AWS credentials
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="us-east-1"

# Set Confluent Cloud credentials
export TF_VAR_confluent_cloud_api_key="your-api-key"
export TF_VAR_confluent_cloud_api_secret="your-api-secret"

# Run secret initialization
./scripts/setup-secrets.sh dev
```

### 3. Deploy Infrastructure

```bash
# Navigate to environment
cd environments/dev

# Initialize Terraform
terraform init

# Review plan
terraform plan -var-file="terraform.tfvars"

# Apply (takes ~15-20 minutes)
terraform apply -var-file="terraform.tfvars"
```

### 4. Validate Deployment

```bash
# Run validation script
cd ../../scripts
./validate-deployment.sh dev

# Expected output:
# ✓ All validations passed! Deployment is healthy.
```

**Detailed walkthrough →** [Customer Deployment Guide](docs/CUSTOMER_GUIDE.md)

## 📚 Documentation

### For Customers
- **[Customer Deployment Guide](docs/CUSTOMER_GUIDE.md)** - Complete deployment walkthrough
- **[Cost Estimation](docs/COST_ESTIMATION.md)** - Infrastructure costs breakdown
- **[FAQ](docs/FAQ.md)** - Frequently asked questions

### For Operations
- **[Operations Runbook](docs/RUNBOOK.md)** - Day-to-day operations procedures
- **[Troubleshooting Guide](docs/TROUBLESHOOTING.md)** - Common issues and solutions
- **[Monitoring Guide](docs/MONITORING.md)** - Dashboard and alerting setup

### For Developers
- **[Architecture Documentation](docs/ARCHITECTURE.md)** - System design and components
- **[Security Guide](docs/SECURITY.md)** - Security best practices
- **[Contributing Guide](CONTRIBUTING.md)** - How to contribute
- **[Module Documentation](modules/)** - Individual module details

## 🧩 Modules

This repository includes reusable Terraform modules:

| Module | Description | Documentation |
|--------|-------------|---------------|
| [secrets-manager](modules/secrets-manager/) | AWS Secrets Manager for credentials | [README](modules/secrets-manager/README.md) |
| [networking](modules/networking/) | VPC, subnets, security groups | [README](modules/networking/README.md) |
| [aws-oracle-db](modules/aws-oracle-db/) | Oracle database on EC2 | [README](modules/aws-oracle-db/README.md) |
| [confluent-cloud](modules/confluent-cloud/) | Confluent Cloud environment | [README](modules/confluent-cloud/README.md) |
| [cdc-connector](modules/cdc-connector/) | Oracle CDC connector | [README](modules/cdc-connector/README.md) |
| [monitoring](modules/monitoring/) | Prometheus + Grafana | [README](modules/monitoring/README.md) |

## 🌍 Environments

Three environments are pre-configured:

| Environment | Purpose | Auto-Deploy | Approval Required |
|-------------|---------|-------------|-------------------|
| **Dev** | Development and testing | ✅ Yes | ❌ No |
| **Staging** | Pre-production validation | ✅ Yes | ✅ Yes |
| **Production** | Live customer workloads | ⚠️ Manual | ✅ Yes |

Each environment has:
- Isolated Terraform state (S3 + DynamoDB)
- Separate AWS Secrets Manager secrets
- Independent Confluent Cloud resources
- Environment-specific tagging

## 🔄 CI/CD

Automated workflows using GitHub Actions:

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| [Terraform Validate](.github/workflows/terraform-validate.yml) | Pull Request | Format, validate, security scan |
| [Terraform Plan](.github/workflows/terraform-plan.yml) | Pull Request | Generate plan, cost estimate |
| [Terraform Apply](.github/workflows/terraform-apply.yml) | Merge to main | Deploy to dev/staging/prod |
| [Security Scan](.github/workflows/security-scan.yml) | Daily | CVE detection, compliance |

### Pipeline Features
- ✅ Automatic plan on PR
- ✅ Security scanning (tfsec, checkov, trivy)
- ✅ Cost estimation (infracost)
- ✅ Approval gates for production
- ✅ Automated validation post-deploy
- ✅ Slack notifications

## 🔒 Security

Security features included:

- **No Hardcoded Credentials** - All secrets in AWS Secrets Manager
- **Encrypted State** - S3 encryption with KMS
- **State Locking** - DynamoDB prevents concurrent modifications
- **Network Isolation** - Private subnets, security groups
- **TLS Everywhere** - All connections encrypted
- **IAM Roles** - No long-lived credentials on EC2
- **Auto-Rotation** - Secrets rotated on schedule
- **Audit Logging** - CloudTrail enabled

[Security best practices →](docs/SECURITY.md)

## 💰 Cost Estimation

### Development Environment (8hrs/day, 20 days/month)

| Component | Monthly Cost |
|-----------|-------------|
| Oracle EC2 (m6i.xlarge) | ~$120 |
| EBS Storage (500GB) | ~$50 |
| Confluent Cloud (Basic) | ~$100 |
| CDC Connector (Managed) | ~$200 |
| Monitoring | ~$30 |
| **Total** | **~$500/month** |

### Production Environment (24/7)

| Component | Monthly Cost |
|-----------|-------------|
| Oracle EC2 (m6i.2xlarge) | ~$280 |
| EBS Storage (1TB) | ~$100 |
| Confluent Cloud (Standard) | ~$500 |
| CDC Connector (Managed) | ~$400 |
| Monitoring | ~$50 |
| Data Transfer | ~$100 |
| **Total** | **~$1,430/month** |

[Detailed cost analysis →](docs/COST_ESTIMATION.md)

## 📊 Monitoring

Built-in monitoring stack:

- **Prometheus** - Metrics collection from Oracle, Kafka, Connector
- **Grafana** - Pre-built dashboards for CDC monitoring
- **CloudWatch** - AWS resource monitoring
- **Confluent Cloud Metrics** - Native connector metrics

**Dashboard Screenshots:**

![Oracle CDC Dashboard](docs/diagrams/grafana-dashboard.png)

[Monitoring setup guide →](docs/MONITORING.md)

## 🆘 Support

### Getting Help

1. **Check Documentation** - [Troubleshooting Guide](docs/TROUBLESHOOTING.md)
2. **Search Issues** - [GitHub Issues](https://github.com/your-org/oracle-cdc-xstream-deployment/issues)
3. **Ask Community** - [Discussions](https://github.com/your-org/oracle-cdc-xstream-deployment/discussions)
4. **Contact Team** - data-platform-team@company.com

### Reporting Issues

Please include:
- Environment (dev/staging/prod)
- Terraform version
- Error messages and logs
- Steps to reproduce

[Issue template →](.github/ISSUE_TEMPLATE.md)

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

### Quick Start for Contributors

```bash
# Fork and clone
git clone https://github.com/your-username/oracle-cdc-xstream-deployment.git

# Create feature branch
git checkout -b feature/your-feature

# Make changes and test
terraform fmt -recursive
terraform validate
./scripts/validate-deployment.sh dev

# Submit pull request
```

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🎯 Roadmap

- [x] Basic CDC deployment automation
- [x] Multi-environment support
- [x] CI/CD pipelines
- [x] Comprehensive documentation
- [ ] Multi-region support
- [ ] Advanced monitoring and alerting
- [ ] Disaster recovery automation
- [ ] Performance optimization toolkit
- [ ] Kafka Connect self-managed option
- [ ] Additional sink connectors

## 📞 Contact

- **Email**: data-platform-team@company.com
- **Slack**: #oracle-cdc-support
- **GitHub**: [@your-org](https://github.com/your-org)

## ⭐ Show Your Support

If this project helped you, please give it a ⭐ star!

---

**Built with ❤️ by the Data Platform Team**

[View Changelog](CHANGELOG.md) | [View Releases](https://github.com/your-org/oracle-cdc-xstream-deployment/releases)
