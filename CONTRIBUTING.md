# Contributing to Oracle CDC XStream Deployment

Thank you for your interest in contributing! This document provides guidelines for contributing to this project.

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Workflow](#development-workflow)
- [Pull Request Process](#pull-request-process)
- [Coding Standards](#coding-standards)
- [Testing Requirements](#testing-requirements)
- [Documentation Standards](#documentation-standards)

## 🤝 Code of Conduct

- Be respectful and inclusive
- Provide constructive feedback
- Focus on the issue, not the person
- Accept and provide gracious feedback

## 🚀 Getting Started

### Prerequisites

- Terraform >= 1.5.0
- AWS CLI configured
- Confluent CLI installed
- Git

### Fork and Clone

```bash
# Fork the repository on GitHub
# Clone your fork
git clone https://github.com/YOUR_USERNAME/oracle-cdc-xstream-deployment.git
cd oracle-cdc-xstream-deployment

# Add upstream remote
git remote add upstream https://github.com/your-org/oracle-cdc-xstream-deployment.git
```

### Set Up Development Environment

```bash
# Install pre-commit hooks
pip install pre-commit
pre-commit install

# Install Terraform docs generator
brew install terraform-docs  # macOS
# or
go install github.com/terraform-docs/terraform-docs@latest

# Install linters
brew install tflint
brew install tfsec
```

## 💻 Development Workflow

### 1. Create Feature Branch

```bash
# Sync with upstream
git checkout main
git fetch upstream
git merge upstream/main

# Create feature branch
git checkout -b feature/your-feature-name
# or
git checkout -b fix/your-bug-fix
```

### 2. Make Changes

- Follow [Terraform best practices](https://www.terraform.io/docs/language/style.html)
- Update documentation as needed
- Add tests for new features
- Ensure backward compatibility

### 3. Test Locally

```bash
# Format code
terraform fmt -recursive

# Validate syntax
cd modules/your-module
terraform init
terraform validate

# Run security scan
tfsec .
checkov -d .

# Test in dev environment
cd ../../environments/dev
terraform plan -var-file="terraform.tfvars"

# Run validation
cd ../../scripts
./validate-deployment.sh dev
```

### 4. Commit Changes

```bash
# Stage changes
git add .

# Commit with descriptive message
git commit -m "feat: add XYZ feature

- Detailed description of changes
- Reference issue #123
"
```

#### Commit Message Format

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting)
- `refactor`: Code refactoring
- `test`: Adding/updating tests
- `chore`: Maintenance tasks
- `ci`: CI/CD changes

**Examples:**
```
feat(connector): add support for custom table filters

fix(oracle): correct XStream outbound server creation

docs: update deployment guide with new prerequisites

chore(deps): upgrade Terraform to 1.6.0
```

### 5. Push and Create PR

```bash
# Push to your fork
git push origin feature/your-feature-name

# Create Pull Request on GitHub
```

## 🔄 Pull Request Process

### PR Checklist

Before submitting, ensure:

- [ ] Code is properly formatted (`terraform fmt`)
- [ ] All tests pass
- [ ] Documentation is updated
- [ ] Security scan passes (tfsec, checkov)
- [ ] CHANGELOG.md is updated
- [ ] PR description is clear and complete
- [ ] Related issues are linked

### PR Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Refactoring
- [ ] CI/CD change

## Related Issues
Fixes #123

## Testing
- Tested in dev environment
- All validation scripts pass
- Security scan clean

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] No hardcoded secrets
- [ ] Backward compatible
```

### Review Process

1. **Automated Checks** - CI/CD runs automatically
2. **Code Review** - At least 1 approval required
3. **Testing** - Deploy to dev environment
4. **Approval** - Maintainer approval for merge

### Merge Requirements

- ✅ All CI checks pass
- ✅ At least 1 approval from maintainer
- ✅ Conflicts resolved
- ✅ Security scan clean
- ✅ Documentation updated

## 📝 Coding Standards

### Terraform Standards

#### File Naming

```
main.tf           # Main resources
variables.tf      # Input variables
outputs.tf        # Output values
versions.tf       # Provider versions
locals.tf         # Local values
data.tf           # Data sources
```

#### Variable Naming

```hcl
# Good
variable "environment" {}
variable "oracle_instance_type" {}
variable "enable_monitoring" {}

# Bad
variable "env" {}  # Too abbreviated
variable "OracleInstanceType" {}  # Wrong case
variable "monitoring_enabled_flag" {}  # Redundant
```

#### Resource Naming

```hcl
# Good
resource "aws_instance" "oracle_db" {}
resource "aws_security_group" "oracle_db" {}

# Bad
resource "aws_instance" "instance1" {}  # Not descriptive
resource "aws_security_group" "sg" {}  # Too abbreviated
```

#### Documentation

```hcl
# Good
variable "oracle_instance_type" {
  description = "EC2 instance type for Oracle database server"
  type        = string
  default     = "m6i.xlarge"
  
  validation {
    condition     = can(regex("^(m6i|m5|r6i|r5)\\.", var.oracle_instance_type))
    error_message = "Instance type must be memory-optimized (m6i, m5, r6i, r5)."
  }
}

# Bad
variable "instance_type" {
  default = "m6i.xlarge"
}
```

### Security Standards

#### No Hardcoded Secrets

```hcl
# Good
data "aws_secretsmanager_secret_version" "db_password" {
  secret_id = var.db_password_secret_arn
}

# Bad
variable "database_password" {
  default = "MyPassword123!"  # NEVER DO THIS
}
```

#### Sensitive Outputs

```hcl
# Good
output "db_password_arn" {
  description = "ARN of the database password secret"
  value       = aws_secretsmanager_secret.db_password.arn
  sensitive   = true
}

# Bad
output "db_password" {
  value = random_password.db.result  # Exposes in state
}
```

### Module Standards

Every module MUST have:

1. **README.md** with:
   - Description
   - Usage example
   - Requirements
   - Inputs table
   - Outputs table

2. **variables.tf** with:
   - Description for each variable
   - Type definitions
   - Validation rules
   - Sensible defaults

3. **outputs.tf** with:
   - Description for each output
   - Sensitive flag where needed

4. **versions.tf** with:
   - Terraform version constraint
   - Provider version constraints

#### Module README Template

```markdown
# Module Name

Brief description

## Usage

\`\`\`hcl
module "example" {
  source = "../../modules/example"
  
  environment = "dev"
  ...
}
\`\`\`

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| aws | ~> 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| environment | Environment name | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| id | Resource ID |
```

## 🧪 Testing Requirements

### Unit Tests

```bash
# Validate Terraform syntax
terraform validate

# Check formatting
terraform fmt -check -recursive

# Security scan
tfsec .
checkov -d .
```

### Integration Tests

```bash
# Deploy to dev
cd environments/dev
terraform apply -auto-approve

# Run validation
cd ../../scripts
./validate-deployment.sh dev

# Run end-to-end test
cd ../tests/integration
./test_end_to_end.sh dev
```

### Test Checklist

- [ ] Terraform validate passes
- [ ] Terraform fmt check passes
- [ ] tfsec scan passes (no HIGH/CRITICAL)
- [ ] checkov scan passes
- [ ] Integration tests pass
- [ ] Validation scripts pass

## 📚 Documentation Standards

### Code Documentation

```hcl
# Good - Self-documenting with clear comments for non-obvious parts
resource "aws_security_group" "oracle_db" {
  name        = "${var.environment}-oracle-db-sg"
  description = "Security group for Oracle database server"
  vpc_id      = var.vpc_id

  # Allow Oracle listener from Confluent Cloud IP ranges
  ingress {
    description = "Oracle listener from Confluent Cloud"
    from_port   = 1521
    to_port     = 1521
    protocol    = "tcp"
    cidr_blocks = var.confluent_cloud_ip_ranges
  }
}
```

### Documentation Updates

When making changes, update:

1. **Module README** - If module changes
2. **Main README** - If architecture/features change
3. **CHANGELOG.md** - All changes
4. **Relevant guides** - CUSTOMER_GUIDE, RUNBOOK, etc.

### Documentation Quality

- Use clear, concise language
- Include code examples
- Add diagrams where helpful
- Test all commands/examples
- Keep README files up-to-date

## 🎯 Best Practices

### General

- Keep changes focused and atomic
- Write descriptive commit messages
- Update tests with code changes
- Document breaking changes
- Maintain backward compatibility

### Terraform-Specific

- Use data sources over hardcoded values
- Leverage locals for computed values
- Tag all resources consistently
- Use `terraform fmt` before committing
- Validate with `terraform validate`
- Run security scans

### Security

- Never commit secrets
- Use AWS Secrets Manager
- Encrypt everything (state, storage, transit)
- Follow principle of least privilege
- Scan with tfsec and checkov

## 🐛 Reporting Bugs

### Bug Report Template

```markdown
**Environment**
- OS: [e.g., macOS 13.0]
- Terraform version: [e.g., 1.5.7]
- Module version: [e.g., v1.2.0]

**Describe the Bug**
Clear description of the issue

**To Reproduce**
Steps to reproduce:
1. Run command '...'
2. See error

**Expected Behavior**
What should happen

**Actual Behavior**
What actually happens

**Logs/Screenshots**
```terraform
# Paste relevant logs
```

**Additional Context**
Any other relevant information
```

## ❓ Questions

- Check [Documentation](docs/)
- Search [Issues](https://github.com/your-org/oracle-cdc-xstream-deployment/issues)
- Ask in [Discussions](https://github.com/your-org/oracle-cdc-xstream-deployment/discussions)

## 📧 Contact

For questions or help:
- Email: data-platform-team@company.com
- Slack: #oracle-cdc-support

---

Thank you for contributing! 🎉
