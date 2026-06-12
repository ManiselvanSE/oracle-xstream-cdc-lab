-- Create XStream Outbound Server (FIXED VERSION)
-- CRITICAL: Must be created from CDB root container with source_container_name

-- Connect as SYSDBA to grant DBA role
connect sys/{{SYS_PASSWORD}}@{{SID}} as sysdba

-- Ensure DBA role is granted
GRANT DBA TO c##ggadmin CONTAINER=ALL;

-- Connect as CDC admin from root container
connect c##ggadmin/{{GGADMIN_PASSWORD}}@{{SID}}

-- Drop existing outbound if exists (idempotency)
BEGIN
  DBMS_XSTREAM_ADM.DROP_OUTBOUND('{{OUTBOUND_NAME}}');
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -26666 THEN
      RAISE;
    END IF;
END;
/

-- Create outbound server with table and schema lists
DECLARE
  tables  DBMS_UTILITY.UNCL_ARRAY;
  schemas DBMS_UTILITY.UNCL_ARRAY;
BEGIN
    -- Define all tables to capture
    tables(1)   := 'ORDERMGMT.ORDERS';
    tables(2)   := 'ORDERMGMT.ORDER_ITEMS';
    tables(3)   := 'ORDERMGMT.EMPLOYEES';
    tables(4)   := 'ORDERMGMT.PRODUCTS';
    tables(5)   := 'ORDERMGMT.CUSTOMERS';
    tables(6)   := 'ORDERMGMT.INVENTORIES';
    tables(7)   := 'ORDERMGMT.PRODUCT_CATEGORIES';
    tables(8)   := 'ORDERMGMT.CONTACTS';
    tables(9)   := 'ORDERMGMT.NOTES';
    tables(10)  := 'ORDERMGMT.WAREHOUSES';
    tables(11)  := 'ORDERMGMT.LOCATIONS';
    tables(12)  := 'ORDERMGMT.COUNTRIES';
    tables(13)  := 'ORDERMGMT.REGIONS';
    tables(14)  := NULL;

    schemas(1)  := 'ORDERMGMT';

  -- Create outbound server (CRITICAL: source_container_name must be specified)
  DBMS_XSTREAM_ADM.CREATE_OUTBOUND(
    capture_name          => 'confluent_xout',
    server_name           => '{{OUTBOUND_NAME}}',
    source_container_name => '{{PDB_NAME}}',  -- CRITICAL PARAMETER
    table_names           => tables,
    schema_names          => schemas,
    comment               => 'Confluent XStream CDC Connector'
  );

  -- Set checkpoint retention
  DBMS_CAPTURE_ADM.ALTER_CAPTURE(
    capture_name => 'confluent_xout',
    checkpoint_retention_time => 1
  );

  -- Set memory for XE (256MB, production would be 1024MB)
  DBMS_XSTREAM_ADM.SET_PARAMETER(
    streams_type => 'capture',
    streams_name => 'confluent_xout',
    parameter    => 'max_sga_size',
    value        => '256'
  );

  DBMS_XSTREAM_ADM.SET_PARAMETER(
    streams_type => 'apply',
    streams_name => '{{OUTBOUND_NAME}}',
    parameter    => 'max_sga_size',
    value        => '256'
  );
END;
/

-- Start the outbound server
exec DBMS_XSTREAM_ADM.START_OUTBOUND('{{OUTBOUND_NAME}}');

-- Verify outbound server status
PROMPT ==== XStream Outbound Server Created ====
SELECT server_name, capture_name, connect_user, source_database
FROM dba_xstream_outbound
WHERE server_name = '{{OUTBOUND_NAME}}';

EXIT;
