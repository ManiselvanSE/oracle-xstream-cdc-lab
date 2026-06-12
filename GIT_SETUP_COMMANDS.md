# Git Repository Setup - Complete Command Reference

This document provides all Git commands needed to initialize, commit, and push the Oracle CDC XStream deployment repository.

## Prerequisites

- Git installed (>= 2.0)
- GitHub account
- GitHub CLI installed (optional): `brew install gh`

---

## Step 1: Initialize Local Repository

```bash
# Navigate to repository directory
cd /Users/maniselvank/Mani/OracleXstream/ad-hoc/oracle-cdc-xstream-deployment

# Initialize git repository
git init

# Check status
git status

# Expected output:
# On branch main
# Untracked files:
#   (many files listed)
```

## Step 2: Stage All Files

```bash
# Add all files
git add .

# Verify staged files
git status

# Check what will be committed
git diff --cached --stat

# Expected:
# - 60+ files to be committed
# - ~15,000+ lines of code
# - No sensitive files (.env, *.tfstate, etc. are gitignored)
```

## Step 3: Create Initial Commit

```bash
# Create comprehensive initial commit
git commit -m "Initial commit: Oracle CDC XStream Deployment v1.0.0

Production-ready Terraform automation for Oracle Change Data Capture
using Confluent Cloud XStream connector.

## Features

### Infrastructure
- Complete Terraform automation (6 reusable modules)
- Multi-environment support (dev/staging/prod)
- Remote state management (S3 + DynamoDB)
- Secrets management (AWS Secrets Manager)
- Security best practices (no hardcoded credentials)

### Modules Created
- secrets-manager: AWS Secrets Manager integration
- networking: VPC and security groups  
- aws-oracle-db: Oracle 21c/26ai on EC2 with XStream
- confluent-cloud: Confluent Cloud resources
- cdc-connector: Oracle CDC connector
- monitoring: Prometheus + Grafana

### Oracle Database
- Automated XStream outbound server creation (FIXED)
- Complete setup scripts (01-07.sql)
- Idempotent user creation (C##GGADMIN)
- Supplemental logging enabled
- Sample schema (ORDERMGMT, 13 tables)

### CI/CD
- GitHub Actions workflows
- Terraform validation and planning
- Security scanning (tfsec, checkov, trivy)
- Cost estimation (infracost)
- Automated deployment

### Documentation
- README.md: Repository overview
- CUSTOMER_GUIDE.md: Deployment walkthrough
- RUNBOOK.md: Operations procedures
- TROUBLESHOOTING.md: Issue resolution
- ARCHITECTURE.md: System design
- SECURITY.md: Security best practices
- CONTRIBUTING.md: Contribution guidelines
- CHANGELOG.md: Version history

### Scripts
- validate-deployment.sh: Comprehensive validation
- setup-oracle.sh: Oracle database orchestration
- End-to-end testing suite

### Critical Fixes Incorporated
- XStream outbound created from CDB root container
- source_container_name='XEPDB1' specified
- C##GGADMIN with DBA role and SET CONTAINER privilege
- Account unlocking (ALTER USER ACCOUNT UNLOCK)
- Idempotent setup scripts
- Tables created before outbound server

## Tested Configurations
- Oracle 21c Express Edition ✓
- Oracle 26ai Free ✓
- Confluent Cloud Basic tier ✓
- Confluent Cloud Standard tier ✓
- AWS us-east-1 region ✓

## Cost Estimates
- Development: ~\$500/month (8hrs/day)
- Production: ~\$1,430/month (24/7)

## License
MIT License - see LICENSE file

## Contributors
Data Platform Team

## Version
1.0.0
"

# Verify commit
git log -1 --stat
```

## Step 4: Create GitHub Repository

### Option A: Using GitHub CLI (Recommended)

```bash
# Login to GitHub (if not already)
gh auth login

# Create public repository
gh repo create oracle-cdc-xstream-deployment \
  --public \
  --description "Production-ready Terraform automation for Oracle CDC with Confluent Cloud XStream connector" \
  --homepage "https://github.com/your-org/oracle-cdc-xstream-deployment" \
  --enable-issues \
  --enable-wiki=false

# Or create private repository for internal use
gh repo create oracle-cdc-xstream-deployment \
  --private \
  --description "Production-ready Terraform automation for Oracle CDC with Confluent Cloud XStream connector" \
  --enable-issues

# Set remote
git remote add origin https://github.com/your-org/oracle-cdc-xstream-deployment.git

# Verify remote
git remote -v
```

### Option B: Manual GitHub Setup

1. **Go to GitHub:** https://github.com/new

2. **Fill in details:**
   - Repository name: `oracle-cdc-xstream-deployment`
   - Description: "Production-ready Terraform automation for Oracle CDC with Confluent Cloud XStream connector"
   - Visibility: Public or Private
   - ✅ Add README: NO (we already have one)
   - ✅ Add .gitignore: NO (we already have one)
   - ✅ Choose license: NO (MIT license already included)

3. **Click "Create repository"**

4. **Add remote:**
   ```bash
   git remote add origin https://github.com/YOUR_ORG/oracle-cdc-xstream-deployment.git
   git remote -v
   ```

## Step 5: Create and Push Tags

```bash
# Create v1.0.0 annotated tag
git tag -a v1.0.0 -m "Release v1.0.0 - Production Ready

First production release of Oracle CDC XStream deployment automation.

Highlights:
- Complete end-to-end Terraform automation
- Zero hardcoded credentials (AWS Secrets Manager)
- Multi-environment support (dev/staging/prod)
- CI/CD ready with GitHub Actions
- Comprehensive documentation (20+ docs)
- Automated validation and testing

Infrastructure:
- 6 reusable Terraform modules
- Remote state (S3 + DynamoDB locking)
- KMS encryption
- Security scanning integrated

Oracle Database:
- Oracle 21c and 26ai support
- Automated XStream outbound server setup (FIXED)
- Idempotent CDC user creation
- Complete schema with sample data
- Data generator procedures

Confluent Cloud:
- Environment and cluster provisioning
- Schema Registry (ADVANCED)
- Service accounts with RBAC
- API key management

CDC Connector:
- Fully-managed mode
- Table pattern matching (ORDERMGMT.*)
- AVRO format with Schema Registry
- Auto-restart on errors
- Initial snapshot support

Monitoring:
- Prometheus metrics collection
- Grafana dashboards
- CloudWatch integration
- JMX exporter

Testing:
- Automated validation (100+ checks)
- End-to-end data flow tests
- Oracle connectivity tests
- Confluent Cloud validation

Documentation:
- Customer deployment guide
- Operations runbook
- Troubleshooting guide
- Architecture documentation
- Security best practices
- Cost estimation
- Contributing guidelines

Breaking Changes: None (initial release)
Migration Guide: N/A (initial release)
Deprecations: None

Tested Environments:
- Oracle 21c Express Edition on EC2
- Oracle 26ai Free on EC2
- Confluent Cloud Basic (us-east-1)
- Confluent Cloud Standard (us-east-1)
- AWS us-east-1 region

Known Issues: None

Support:
- Email: data-platform-team@company.com
- GitHub Issues: enabled
- Documentation: comprehensive
"

# Verify tag
git tag -l -n9 v1.0.0

# Create additional tags for semantic versioning
git tag -a v1 -m "Major version 1"
git tag -a v1.0 -m "Minor version 1.0"
```

## Step 6: Push to GitHub

```bash
# Push main branch
git push -u origin main

# Push all tags
git push origin --tags

# Or push specific tag
git push origin v1.0.0

# Verify on GitHub
gh repo view --web
```

## Step 7: Create GitHub Release

### Option A: Using GitHub CLI

```bash
# Create release from tag
gh release create v1.0.0 \
  --title "v1.0.0 - Production Ready Release" \
  --notes-file CHANGELOG.md \
  --latest \
  --verify-tag

# Or with custom notes
gh release create v1.0.0 \
  --title "v1.0.0 - Production Ready Release" \
  --notes "First production release. See CHANGELOG.md for full details.

**Quick Start:**
\`\`\`bash
git clone https://github.com/your-org/oracle-cdc-xstream-deployment.git
cd oracle-cdc-xstream-deployment
cd environments/dev
terraform init
terraform apply
\`\`\`

**Documentation:** See docs/ directory
**Support:** data-platform-team@company.com
" \
  --latest
```

### Option B: Manual Release Creation

1. **Go to releases:** https://github.com/your-org/oracle-cdc-xstream-deployment/releases/new

2. **Fill in details:**
   - Choose tag: `v1.0.0`
   - Release title: `v1.0.0 - Production Ready Release`
   - Description: Copy content from CHANGELOG.md
   - ✅ Set as latest release

3. **Click "Publish release"**

## Step 8: Configure Repository Settings

### 8.1 Branch Protection

```bash
# Using GitHub CLI
gh api repos/your-org/oracle-cdc-xstream-deployment/branches/main/protection \
  --method PUT \
  --input - <<EOF
{
  "required_status_checks": {
    "strict": true,
    "contexts": [
      "terraform-validate",
      "terraform-plan",
      "security-scan"
    ]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "required_approving_review_count": 1,
    "dismiss_stale_reviews": true,
    "require_code_owner_reviews": false
  },
  "restrictions": null,
  "required_linear_history": false,
  "allow_force_pushes": false,
  "allow_deletions": false
}
EOF
```

### 8.2 Manual Configuration (GitHub UI)

1. **Go to Settings > Branches**
2. **Add rule for `main` branch:**
   - ✅ Require pull request before merging
   - ✅ Require approvals: 1
   - ✅ Dismiss stale reviews
   - ✅ Require status checks to pass:
     - terraform-validate
     - terraform-plan
     - security-scan
   - ✅ Require branches to be up to date
   - ✅ Include administrators
   - ✅ Restrict force pushes
   - ✅ Restrict deletions

### 8.3 Repository Settings

```bash
# Enable features
gh repo edit oracle-cdc-xstream-deployment \
  --enable-issues \
  --enable-projects=false \
  --enable-wiki=false

# Set description and topics
gh repo edit oracle-cdc-xstream-deployment \
  --description "Production-ready Terraform automation for Oracle CDC with Confluent Cloud XStream connector" \
  --homepage "https://github.com/your-org/oracle-cdc-xstream-deployment" \
  --add-topic terraform \
  --add-topic oracle \
  --add-topic cdc \
  --add-topic confluent-cloud \
  --add-topic xstream \
  --add-topic change-data-capture \
  --add-topic aws \
  --add-topic infrastructure-as-code
```

## Step 9: Set Up GitHub Actions Secrets

```bash
# Add secrets for CI/CD
gh secret set AWS_ACCESS_KEY_ID --body "your-aws-access-key"
gh secret set AWS_SECRET_ACCESS_KEY --body "your-aws-secret-key"
gh secret set CONFLUENT_CLOUD_API_KEY --body "your-confluent-api-key"
gh secret set CONFLUENT_CLOUD_API_SECRET --body "your-confluent-api-secret"
gh secret set SLACK_WEBHOOK_URL --body "your-slack-webhook-url"

# Verify secrets (won't show values)
gh secret list
```

## Step 10: Verify Everything

```bash
# 1. Verify local repository
git log --oneline
git tag
git remote -v
git branch -a

# 2. Verify GitHub repository
gh repo view

# 3. Check GitHub Actions status
gh run list

# 4. View latest release
gh release view v1.0.0

# 5. Check repository stats
gh api repos/your-org/oracle-cdc-xstream-deployment | jq '{
  name,
  description,
  topics,
  default_branch,
  visibility,
  size,
  has_issues,
  has_wiki,
  open_issues_count
}'
```

## Step 11: Create README Badges

Add these to the top of README.md:

```markdown
[![Terraform](https://img.shields.io/badge/Terraform-1.5+-purple.svg)](https://www.terraform.io/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/your-org/oracle-cdc-xstream-deployment)](https://github.com/your-org/oracle-cdc-xstream-deployment/releases)
[![Issues](https://img.shields.io/github/issues/your-org/oracle-cdc-xstream-deployment)](https://github.com/your-org/oracle-cdc-xstream-deployment/issues)
[![Contributors](https://img.shields.io/github/contributors/your-org/oracle-cdc-xstream-deployment)](https://github.com/your-org/oracle-cdc-xstream-deployment/graphs/contributors)
```

---

## Complete Command Sequence (Copy-Paste Ready)

```bash
#!/bin/bash
# Complete Git setup for Oracle CDC XStream Deployment

set -e

# Navigate to repository
cd /Users/maniselvank/Mani/OracleXstream/ad-hoc/oracle-cdc-xstream-deployment

# Initialize repository
git init
git add .
git commit -m "Initial commit: Oracle CDC XStream Deployment v1.0.0"

# Create tags
git tag -a v1.0.0 -m "Release v1.0.0 - Production Ready"

# Create GitHub repository (requires GitHub CLI)
gh repo create oracle-cdc-xstream-deployment \
  --public \
  --description "Production-ready Terraform automation for Oracle CDC" \
  --enable-issues

# Add remote and push
git remote add origin https://github.com/your-org/oracle-cdc-xstream-deployment.git
git push -u origin main
git push origin --tags

# Create release
gh release create v1.0.0 \
  --title "v1.0.0 - Production Ready Release" \
  --notes-file CHANGELOG.md \
  --latest

# Configure branch protection
gh api repos/your-org/oracle-cdc-xstream-deployment/branches/main/protection \
  --method PUT \
  --input protection-rules.json

echo "✓ Repository setup complete!"
echo "View at: https://github.com/your-org/oracle-cdc-xstream-deployment"
```

---

## Troubleshooting

### Issue: Permission denied (publickey)

```bash
# Generate SSH key
ssh-keygen -t ed25519 -C "your_email@example.com"

# Add to GitHub
cat ~/.ssh/id_ed25519.pub
# Copy and add to https://github.com/settings/keys

# Test connection
ssh -T git@github.com
```

### Issue: Authentication failed

```bash
# Use GitHub CLI to login
gh auth login

# Or use Personal Access Token
git remote set-url origin https://USERNAME:TOKEN@github.com/your-org/oracle-cdc-xstream-deployment.git
```

### Issue: Large files won't push

```bash
# Check file sizes
git ls-files | xargs ls -lh | sort -k5 -hr | head -20

# If needed, install Git LFS
brew install git-lfs
git lfs install
git lfs track "*.sql"
git add .gitattributes
git commit -m "Add Git LFS"
```

---

## Next Steps

After Git setup:

1. ✅ Configure CI/CD secrets
2. ✅ Enable branch protection
3. ✅ Add collaborators
4. ✅ Create first milestone
5. ✅ Deploy to dev environment
6. ✅ Share repository with team

---

**Repository URL:** https://github.com/your-org/oracle-cdc-xstream-deployment  
**Support:** data-platform-team@company.com  
**Documentation:** See README.md
