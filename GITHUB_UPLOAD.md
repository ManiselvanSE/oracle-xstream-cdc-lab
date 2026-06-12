# Upload to GitHub - Quick Guide

## Current Status

✅ All lab files created and committed locally
✅ 2 commits on branch `main`:
- Initial commit: Oracle CDC XStream Deployment v1.0.0
- Latest commit: Add Oracle XStream CDC Lab - Complete Customer Asset

## Option 1: Using GitHub CLI (Recommended)

```bash
# Install GitHub CLI if not already installed
brew install gh  # macOS
# or download from https://cli.github.com/

# Authenticate
gh auth login

# Create repository and push
cd /Users/maniselvank/Mani/OracleXstream/ad-hoc/oracle-cdc-xstream-deployment

# Create PUBLIC repository
gh repo create oracle-xstream-cdc-lab \
  --public \
  --description "Learn Oracle Change Data Capture with XStream and Confluent Cloud - Complete hands-on lab" \
  --source=. \
  --remote=origin \
  --push

# Or create PRIVATE repository
gh repo create oracle-xstream-cdc-lab \
  --private \
  --description "Learn Oracle Change Data Capture with XStream and Confluent Cloud - Complete hands-on lab" \
  --source=. \
  --remote=origin \
  --push
```

That's it! Your repository is now live at:
`https://github.com/YOUR_USERNAME/oracle-xstream-cdc-lab`

## Option 2: Manual GitHub Setup

### Step 1: Create Repository on GitHub

1. Go to https://github.com/new
2. Fill in:
   - Repository name: `oracle-xstream-cdc-lab`
   - Description: "Learn Oracle Change Data Capture with XStream and Confluent Cloud - Complete hands-on lab"
   - Public or Private: Choose based on your needs
   - **DO NOT** check "Add README" (we already have one)
   - **DO NOT** check "Add .gitignore" (we already have one)
   - **DO NOT** choose a license (we already have MIT)
3. Click "Create repository"

### Step 2: Push Local Repository

```bash
cd /Users/maniselvank/Mani/OracleXstream/ad-hoc/oracle-cdc-xstream-deployment

# Add GitHub as remote (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/oracle-xstream-cdc-lab.git

# Push main branch
git push -u origin main

# Push tags
git push origin --tags
```

## Verify Upload

```bash
# View your repository in browser
gh repo view --web

# Or manually go to:
# https://github.com/YOUR_USERNAME/oracle-xstream-cdc-lab
```

## What Customers Will See

When customers visit your repository, they'll see:

📁 **Repository Structure:**
```
oracle-xstream-cdc-lab/
├── README.md                    ← Rendered on homepage
├── LAB_RUNBOOK.md              ← Complete step-by-step guide
├── lab/                        ← Ready-to-use Terraform
│   ├── README.md               ← Lab quick start
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   ├── user-data.sh
│   └── validate-lab.sh
├── modules/                    ← Reusable modules
│   ├── secrets-manager/
│   └── aws-oracle-db/scripts/  ← Oracle SQL scripts
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
└── .gitignore
```

📖 **Customer Journey:**
1. Read README.md → understand what the lab does
2. Go to `lab/` directory
3. Follow lab/README.md → quick start
4. Read LAB_RUNBOOK.md → detailed instructions
5. Deploy: `terraform apply`
6. Practice and learn!

## Add Topics/Tags (Optional)

Make your repository discoverable:

```bash
gh repo edit --add-topic terraform
gh repo edit --add-topic oracle
gh repo edit --add-topic cdc
gh repo edit --add-topic change-data-capture
gh repo edit --add-topic xstream
gh repo edit --add-topic confluent-cloud
gh repo edit --add-topic kafka
gh repo edit --add-topic aws
gh repo edit --add-topic lab
gh repo edit --add-topic tutorial
```

Or manually:
1. Go to your repository on GitHub
2. Click ⚙️ (gear icon) next to "About"
3. Add topics: `terraform`, `oracle`, `cdc`, `confluent-cloud`, `kafka`, `xstream`, `aws`, `lab`, `tutorial`

## Create Release (Optional)

```bash
# Create v1.0.0 release
gh release create v1.0.0 \
  --title "v1.0.0 - Initial Lab Release" \
  --notes "First release of Oracle XStream CDC hands-on lab.

**Features:**
- Complete Terraform automation
- Oracle 21c with XStream configured
- Confluent Cloud integration
- Sample ORDERMGMT schema (13 tables, 319 customers)
- Automated validation and testing
- Comprehensive documentation

**Quick Start:**
\`\`\`bash
cd lab
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your credentials
terraform init
terraform apply
./validate-lab.sh
\`\`\`

**Cost:** ~\$0.30/hour (~\$7/day)

See LAB_RUNBOOK.md for complete instructions."
```

## Share With Customers

Once uploaded, share the repository URL:

```
🎓 Oracle XStream CDC Lab
📦 https://github.com/YOUR_USERNAME/oracle-xstream-cdc-lab

Learn Oracle Change Data Capture with hands-on practice!
- Deploy in 5 minutes
- Real data flowing Oracle → Kafka
- Cost: ~$0.30/hour
- Complete cleanup: terraform destroy

Documentation: See LAB_RUNBOOK.md
```

## Repository Settings (Recommended)

1. **Enable Issues** (for customer questions):
   ```bash
   gh repo edit --enable-issues
   ```

2. **Add description and URL**:
   ```bash
   gh repo edit \
     --description "Learn Oracle XStream CDC with Confluent Cloud - Hands-on Terraform lab" \
     --homepage "https://github.com/YOUR_USERNAME/oracle-xstream-cdc-lab"
   ```

3. **Enable Discussions** (optional, for community):
   ```bash
   gh repo edit --enable-discussions
   ```

---

## Next Steps After Upload

1. ✅ Test deployment yourself using the lab
2. ✅ Create a demo video (optional)
3. ✅ Share with customers
4. ✅ Monitor GitHub Issues for questions
5. ✅ Update documentation based on feedback

---

**Repository is ready to share with customers!** 🚀
