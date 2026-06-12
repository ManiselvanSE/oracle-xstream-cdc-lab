#!/bin/bash
# Oracle XStream CDC Lab Setup
# Automatically configures Oracle 21c with XStream for CDC

set -euo pipefail

ORACLE_IMAGE="${oracle_image}"
SYS_PASSWORD="${sys_password}"
GGADMIN_PASSWORD="${ggadmin_password}"
ORDERMGMT_PASSWORD="${ordermgmt_password}"

LOG_FILE="/var/log/oracle-cdc-setup.log"

log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $*" | tee -a $LOG_FILE
}

log "===== Starting Oracle CDC Lab Setup ====="

# Update system
log "Updating system packages..."
dnf update -y

# Install Docker
log "Installing Docker..."
dnf install -y docker git

log "Starting Docker service..."
systemctl start docker
systemctl enable docker

# Pull and start Oracle container
log "Pulling Oracle container image: $ORACLE_IMAGE"
docker pull $ORACLE_IMAGE

log "Starting Oracle database container..."
docker run -d \
  --name oracle-cdc \
  -p 1521:1521 \
  -e ORACLE_PASSWORD="$SYS_PASSWORD" \
  --restart unless-stopped \
  $ORACLE_IMAGE

# Wait for Oracle to be ready
log "Waiting for Oracle database to start..."
MAX_WAIT=300
ELAPSED=0

while [ $ELAPSED -lt $MAX_WAIT ]; do
    if docker exec oracle-cdc bash -c "echo 'SELECT 1 FROM DUAL;' | sqlplus -s sys/$SYS_PASSWORD@XE as sysdba" 2>/dev/null | grep -q "1"; then
        log "Oracle database is ready!"
        break
    fi
    sleep 10
    ELAPSED=$((ELAPSED + 10))
    log "Waiting... ($ELAPSED/$MAX_WAIT seconds)"
done

if [ $ELAPSED -ge $MAX_WAIT ]; then
    log "ERROR: Oracle failed to start within timeout"
    exit 1
fi

# Download setup scripts
log "Downloading Oracle CDC setup scripts..."
cd /tmp
git clone https://github.com/ora0600/confluent-new-cdc-connector.git
cd confluent-new-cdc-connector/oraclexe21c/docker/scripts

# Execute setup scripts
log "Executing Oracle setup scripts..."

# 01 - Setup database
log "Step 1/8: Setting up database (archivelog, supplemental logging)..."
docker exec oracle-cdc bash -c "cat > /tmp/01.sql << 'EOF'
ALTER SYSTEM SET db_recovery_file_dest_size = 10G SCOPE=BOTH;
ALTER SYSTEM SET db_recovery_file_dest = '/opt/oracle/oradata/recovery' SCOPE=BOTH;
SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ALTER DATABASE ADD SUPPLEMENTAL LOG DATA;
ALTER DATABASE ADD SUPPLEMENTAL LOG DATA (ALL) COLUMNS;
ALTER SYSTEM SET enable_goldengate_replication=TRUE SCOPE=BOTH;
EOF
echo 'exit' | sqlplus -s sys/$SYS_PASSWORD@XE as sysdba @/tmp/01.sql"

# 02 - Create ORDERMGMT user
log "Step 2/8: Creating ORDERMGMT schema owner..."
docker exec oracle-cdc bash -c "cat > /tmp/02.sql << 'EOF'
ALTER SESSION SET CONTAINER=XEPDB1;
CREATE USER ordermgmt IDENTIFIED BY \"$ORDERMGMT_PASSWORD\" DEFAULT TABLESPACE users TEMPORARY TABLESPACE temp QUOTA UNLIMITED ON users;
GRANT CONNECT, RESOURCE, CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE VIEW TO ordermgmt;
ALTER USER ordermgmt ACCOUNT UNLOCK;
EOF
echo 'exit' | sqlplus -s sys/$SYS_PASSWORD@XE as sysdba @/tmp/02.sql"

# 03 - Create schema
log "Step 3/8: Creating ORDERMGMT schema (13 tables)..."
docker cp 03_21c_create_schema_datamodel.sql oracle-cdc:/tmp/
docker exec oracle-cdc bash -c "echo 'exit' | sqlplus ordermgmt/$ORDERMGMT_PASSWORD@XEPDB1 @/tmp/03_21c_create_schema_datamodel.sql"

# 04 - Load data
log "Step 4/8: Loading sample data (319 customers)..."
docker cp 04_21c_load_data.sql oracle-cdc:/tmp/
docker exec oracle-cdc bash -c "echo 'exit' | sqlplus ordermgmt/$ORDERMGMT_PASSWORD@XEPDB1 @/tmp/04_21c_load_data.sql"

# 05 - Create CDC users (C##GGADMIN)
log "Step 5/8: Creating CDC users (C##GGADMIN, C##CFLTUSER)..."
docker exec oracle-cdc bash -c "cat > /tmp/05.sql << 'EOF'
BEGIN
   EXECUTE IMMEDIATE 'CREATE USER c##ggadmin IDENTIFIED BY \"$GGADMIN_PASSWORD\" DEFAULT TABLESPACE users TEMPORARY TABLESPACE temp CONTAINER=ALL';
   EXECUTE IMMEDIATE 'GRANT CONNECT, RESOURCE TO c##ggadmin CONTAINER=ALL';
   EXECUTE IMMEDIATE 'GRANT CREATE SESSION TO c##ggadmin CONTAINER=ALL';
   EXECUTE IMMEDIATE 'ALTER USER c##ggadmin QUOTA UNLIMITED ON users CONTAINER=ALL';
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE = -1920 THEN
         EXECUTE IMMEDIATE 'ALTER USER c##ggadmin IDENTIFIED BY \"$GGADMIN_PASSWORD\" ACCOUNT UNLOCK CONTAINER=ALL';
      ELSE RAISE;
      END IF;
END;
/
EOF
echo 'exit' | sqlplus -s sys/$SYS_PASSWORD@XE as sysdba @/tmp/05.sql"

# 06 - Grant privileges
log "Step 6/8: Granting privileges to C##GGADMIN..."
docker exec oracle-cdc bash -c "cat > /tmp/06.sql << 'EOF'
GRANT DBA TO c##ggadmin CONTAINER=ALL;
GRANT SET CONTAINER TO c##ggadmin CONTAINER=ALL;
GRANT SELECT ANY DICTIONARY TO c##ggadmin CONTAINER=ALL;
GRANT CREATE ANY TABLE TO c##ggadmin CONTAINER=ALL;
GRANT LOCK ANY TABLE TO c##ggadmin CONTAINER=ALL;
GRANT SELECT ANY TABLE TO c##ggadmin CONTAINER=ALL;
ALTER USER c##ggadmin ACCOUNT UNLOCK CONTAINER=ALL;

BEGIN
   DBMS_XSTREAM_AUTH.GRANT_ADMIN_PRIVILEGE(
      grantee => 'c##ggadmin',
      privilege_type => 'CAPTURE',
      grant_select_privileges => TRUE,
      container => 'ALL'
   );
END;
/
EOF
echo 'exit' | sqlplus -s sys/$SYS_PASSWORD@XE as sysdba @/tmp/06.sql"

# 07 - Enable supplemental logging per table
log "Step 7/8: Enabling supplemental logging on all tables..."
docker exec oracle-cdc bash -c "cat > /tmp/07.sql << 'EOF'
ALTER SESSION SET CONTAINER=XEPDB1;

BEGIN
   FOR rec IN (SELECT table_name FROM dba_tables WHERE owner = 'ORDERMGMT') LOOP
      EXECUTE IMMEDIATE 'ALTER TABLE ordermgmt.' || rec.table_name || ' ADD SUPPLEMENTAL LOG DATA (ALL) COLUMNS';
   END LOOP;
END;
/
EOF
echo 'exit' | sqlplus -s sys/$SYS_PASSWORD@XE as sysdba @/tmp/07.sql"

# 08 - Create XStream outbound server
log "Step 8/8: Creating XStream outbound server (XOUT)..."
docker exec oracle-cdc bash -c "cat > /tmp/08.sql << 'EOF'
-- CRITICAL: Must connect to CDB root, not PDB
-- Grant DBA from SYSDBA first
GRANT DBA TO c##ggadmin CONTAINER=ALL;

-- Connect as c##ggadmin to create outbound
CONNECT c##ggadmin/\"$GGADMIN_PASSWORD\"@XE

-- Drop existing outbound if present
BEGIN
   DBMS_XSTREAM_ADM.DROP_OUTBOUND('XOUT');
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE != -26666 THEN RAISE; END IF;
END;
/

-- Create XStream outbound server
DECLARE
   tables  DBMS_UTILITY.UNCL_ARRAY;
   schemas DBMS_UTILITY.UNCL_ARRAY;
BEGIN
   -- Specify schema
   schemas(1) := 'ordermgmt';

   -- CRITICAL: source_container_name must be specified
   DBMS_XSTREAM_ADM.CREATE_OUTBOUND(
      server_name           => 'XOUT',
      table_names           => tables,
      schema_names          => schemas,
      source_container_name => 'XEPDB1'  -- REQUIRED for PDB
   );

   -- Start the outbound server
   DBMS_XSTREAM_ADM.START_OUTBOUND('XOUT');
END;
/
EOF
echo 'exit' | sqlplus -s sys/$SYS_PASSWORD@XE as sysdba @/tmp/08.sql"

# Verify setup
log "Verifying Oracle CDC setup..."
TABLES=$(docker exec oracle-cdc bash -c "echo 'SELECT COUNT(*) FROM dba_tables WHERE owner='\''ORDERMGMT'\'';' | sqlplus -s ordermgmt/$ORDERMGMT_PASSWORD@XEPDB1 | grep -o '[0-9]*' | head -1")
XSTREAM=$(docker exec oracle-cdc bash -c "echo 'SELECT server_name FROM dba_xstream_outbound;' | sqlplus -s sys/$SYS_PASSWORD@XE as sysdba | grep XOUT" || echo "")

log "Tables created: $TABLES"
log "XStream outbound: $XSTREAM"

if [ "$TABLES" -eq "13" ] && [ -n "$XSTREAM" ]; then
    log "===== Oracle CDC Lab Setup COMPLETED SUCCESSFULLY ====="
    log "Oracle Database: localhost:1521/XEPDB1"
    log "SYS password: (stored in terraform state)"
    log "C##GGADMIN password: (stored in terraform state)"
    log "ORDERMGMT password: (stored in terraform state)"
else
    log "WARNING: Setup may be incomplete. Tables=$TABLES, XStream=$XSTREAM"
fi

log "Setup logs available at: $LOG_FILE"
