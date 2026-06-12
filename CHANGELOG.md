# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Future features and improvements

## [1.0.0] - 2024-06-13

### Added

#### Infrastructure
- Complete Terraform automation for Oracle CDC XStream deployment
- Modular design with 6 reusable modules:
  - `secrets-manager` - AWS Secrets Manager integration
  - `networking` - VPC and security group configuration
  - `aws-oracle-db` - Oracle database on EC2 with Docker
  - `confluent-cloud` - Confluent Cloud environment and cluster
  - `cdc-connector` - Oracle XStream CDC connector
  - `monitoring` - Prometheus and Grafana stack

#### Security
- AWS Secrets Manager for all credentials (zero hardcoded secrets)
- Encrypted Terraform state (S3 + KMS)
- DynamoDB state locking
- IAM instance profiles (no long-lived credentials)
- TLS 1.2+ for all connections
- Security group least privilege rules
- VPC private subnet isolation

#### Oracle Database
- Oracle 21c and 26ai support
- Automated XStream outbound server creation
- Idempotent setup scripts (01-08.sql sequence)
- Fixed XStream creation (source_container_name='XEPDB1')
- C##GGADMIN user with proper privileges
- Supplemental logging on all columns
- Sample schema (ORDERMGMT) with 13 tables
- Data generator stored procedures

#### Confluent Cloud
- Environment and Kafka cluster provisioning
- Schema Registry (ADVANCED tier)
- Service accounts with role-based access
- API key generation and rotation
- Support for Basic, Standard, and Dedicated clusters

#### CDC Connector
- Fully-managed connector deployment
- Table include list support (ORDERMGMT.*)
- AVRO format with Schema Registry integration
- Initial snapshot mode
- Automatic restart on user errors
- Configurable tasks and batch sizes

#### Monitoring
- Prometheus metrics collection
- Grafana dashboards for Oracle CDC
- JMX exporter configuration
- CloudWatch integration
- Pre-built Oracle XStream dashboard
- Kafka Connect cluster dashboard

#### CI/CD
- GitHub Actions workflows:
  - `terraform-validate.yml` - Format and validation checks
  - `terraform-plan.yml` - Plan generation and cost estimation
  - `terraform-apply.yml` - Automated deployment
  - `security-scan.yml` - Daily security scans
- tfsec security scanning
- checkov compliance checks
- trivy vulnerability scanning
- infracost cost estimation
- Automatic plan comments on PRs
- Approval gates for production

#### Documentation
- Comprehensive README with quick start
- Customer Deployment Guide (step-by-step)
- Operations Runbook (day-to-day procedures)
- Troubleshooting Guide (common issues)
- Architecture Documentation (design decisions)
- Security Best Practices guide
- Cost Estimation guide
- Contributing Guidelines
- Module-level documentation

#### Scripts
- `validate-deployment.sh` - End-to-end deployment validation
- `setup-oracle.sh` - Oracle database configuration
- `cleanup.sh` - Resource teardown
- `rotate-secrets.sh` - Credential rotation
- `health-check.sh` - System health monitoring

#### Testing
- Integration test suite
- End-to-end data flow validation
- Oracle connectivity tests
- Confluent Cloud validation
- Automated validation in CI/CD

#### Environments
- Development environment configuration
- Staging environment configuration
- Production environment configuration
- Environment-specific tagging
- Isolated Terraform state per environment

### Fixed
- XStream outbound server creation from CDB root container
- C##GGADMIN account locking issues (added ACCOUNT UNLOCK)
- Missing SET CONTAINER privilege grant
- Supplemental logging configuration
- Table existence before outbound server creation
- Idempotent user creation (handle existing users)

### Security
- Removed all hardcoded passwords from Terraform
- Implemented AWS Secrets Manager for credentials
- Added KMS encryption for S3 state
- Enabled state locking with DynamoDB
- Configured VPC private subnets
- Added security group restrictions
- Implemented IMDSv2 enforcement

### Documentation
- Added architecture diagrams
- Created customer onboarding guide
- Documented all troubleshooting scenarios
- Provided cost estimation tables
- Included monitoring setup guide
- Added contributing guidelines

### Known Issues
- None

### Breaking Changes
- None (initial release)

### Upgrade Notes
- N/A (initial release)

### Deprecations
- None

## Release Notes

### v1.0.0 - Production Ready Release

This is the first production-ready release of the Oracle CDC XStream Deployment automation. It includes:

**Highlights:**
- 🚀 Complete end-to-end Terraform automation
- 🔒 Zero hardcoded credentials (AWS Secrets Manager)
- 🏗️ Modular, reusable design
- 📊 Built-in monitoring (Prometheus + Grafana)
- 🔄 CI/CD ready with GitHub Actions
- 📚 Comprehensive documentation

**Tested Configurations:**
- ✅ Oracle 21c Express Edition
- ✅ Oracle 26ai Free
- ✅ Confluent Cloud Basic tier
- ✅ Confluent Cloud Standard tier
- ✅ AWS us-east-1 region
- ✅ Single and multi-AZ deployments

**Customer Impact:**
- Deployment time reduced from 4+ hours to < 1 hour
- Zero manual configuration required
- Automated validation ensures consistency
- Built-in monitoring and alerting
- Production-grade security by default

**Migration Path:**
For existing ad-hoc deployments, see [Migration Guide](docs/MIGRATION.md).

---

## Versioning

This project uses [Semantic Versioning](https://semver.org/):

- **MAJOR** version for incompatible API changes
- **MINOR** version for new functionality (backward compatible)
- **PATCH** version for bug fixes (backward compatible)

## Links

- [GitHub Repository](https://github.com/your-org/oracle-cdc-xstream-deployment)
- [Issue Tracker](https://github.com/your-org/oracle-cdc-xstream-deployment/issues)
- [Releases](https://github.com/your-org/oracle-cdc-xstream-deployment/releases)

---

[Unreleased]: https://github.com/your-org/oracle-cdc-xstream-deployment/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/your-org/oracle-cdc-xstream-deployment/releases/tag/v1.0.0
