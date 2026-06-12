#!/bin/bash
# Oracle Database Setup Script for XStream CDC
# This script orchestrates the complete Oracle database setup
# Including database configuration, schema creation, and XStream setup

set -euo pipefail

echo "=========================================="
echo " Oracle XStream CDC Setup"
echo "=========================================="
echo ""

# Environment variables (passed from Terraform)
SYS_PASSWORD="${SYS_PASSWORD:?SYS_PASSWORD not set}"
GGADMIN_PASSWORD="${GGADMIN_PASSWORD:?GGADMIN_PASSWORD not set}"
ORDERMGMT_PASSWORD="${ORDERMGMT_PASSWORD:?ORDERMGMT_PASSWORD not set}"
ORACLE_SID="${ORACLE_SID:-XE}"
PDB_NAME="${PDB_NAME:-XEPDB1}"
OUTBOUND_NAME="${OUTBOUND_NAME:-XOUT}"

SCRIPT_DIR="/opt/oracle/scripts/setup"

# Function to replace placeholders in SQL files
prepare_sql() {
  local file=$1
  sed -e "s|{{SYS_PASSWORD}}|$SYS_PASSWORD|g" \
      -e "s|{{GGADMIN_PASSWORD}}|$GGADMIN_PASSWORD|g" \
      -e "s|{{ORDERMGMT_PASSWORD}}|$ORDERMGMT_PASSWORD|g" \
      -e "s|{{SID}}|$ORACLE_SID|g" \
      -e "s|{{PDB_NAME}}|$PDB_NAME|g" \
      -e "s|{{OUTBOUND_NAME}}|$OUTBOUND_NAME|g" \
      "$file"
}

# Phase 1: Database Configuration
echo "Phase 1: Configuring Oracle Database..."
echo "-----------------------------------------"
export ORACLE_SID=$ORACLE_SID
sqlplus /nolog @"$SCRIPT_DIR/01_setup_database.sql"
echo "✓ Database configured (archivelog, supplemental logging)"
echo ""

# Phase 2: Schema Setup
echo "Phase 2: Setting Up Schema..."
echo "------------------------------"
sqlplus sys/$SYS_PASSWORD@$PDB_NAME as sysdba @"$SCRIPT_DIR/02_create_user.sql"
echo "✓ ORDERMGMT user created"

sqlplus ordermgmt/$ORDERMGMT_PASSWORD@$PDB_NAME @"$SCRIPT_DIR/03_create_schema_datamodel.sql"
echo "✓ Schema tables created (13 tables)"

sqlplus ordermgmt/$ORDERMGMT_PASSWORD@$PDB_NAME @"$SCRIPT_DIR/04_load_data.sql"
echo "✓ Sample data loaded"

sqlplus ordermgmt/$ORDERMGMT_PASSWORD@$PDB_NAME @"$SCRIPT_DIR/06_data_generator.sql"
echo "✓ Data generator procedures created"
echo ""

# Phase 3: CDC Users
echo "Phase 3: Creating CDC Users..."
echo "-------------------------------"
prepare_sql "$SCRIPT_DIR/05_create_cdc_users.sql" | sqlplus sys/$SYS_PASSWORD@$ORACLE_SID as sysdba
echo "✓ C##GGADMIN created with XStream privileges"
echo "✓ C##CFLTUSER created"
echo ""

# Phase 4: Supplemental Logging
echo "Phase 4: Enabling Supplemental Logging..."
echo "------------------------------------------"
prepare_sql "$SCRIPT_DIR/06_enable_supplemental_logging.sql" | sqlplus sys/$SYS_PASSWORD@$PDB_NAME as sysdba
echo "✓ Supplemental logging enabled on all tables"
echo ""

# Phase 5: XStream Outbound Server
echo "Phase 5: Creating XStream Outbound Server..."
echo "---------------------------------------------"
prepare_sql "$SCRIPT_DIR/07_create_outbound_server.sql" | sqlplus /nolog
echo "✓ XStream outbound server created: $OUTBOUND_NAME"
echo ""

echo "=========================================="
echo " Oracle XStream CDC Setup Complete!"
echo "=========================================="
echo ""
echo "Details:"
echo "  - Database SID: $ORACLE_SID"
echo "  - PDB Name: $PDB_NAME"
echo "  - XStream Outbound: $OUTBOUND_NAME"
echo "  - Schema: ORDERMGMT (13 tables)"
echo "  - CDC User: C##GGADMIN"
echo ""
echo "Next steps:"
echo "  1. Verify XStream: SELECT * FROM dba_xstream_outbound;"
echo "  2. Check capture: SELECT * FROM dba_capture;"
echo "  3. Deploy CDC connector"
echo ""
