output "lab_summary" {
  description = "Quick reference for your Oracle CDC Lab"
  value = <<-EOT

  ========================================
  Oracle XStream CDC Lab - Ready!
  ========================================

  Oracle Database:
  ----------------
  Public IP:        ${aws_instance.oracle.public_ip}
  Connection:       ${aws_instance.oracle.public_ip}:1521/XEPDB1
  SSH:              ssh -i ~/.ssh/${var.ssh_key_name}.pem ec2-user@${aws_instance.oracle.public_ip}

  SYS Password:     ${random_password.oracle_sys.result}
  C##GGADMIN:       ${random_password.oracle_ggadmin.result}
  ORDERMGMT:        ${random_password.oracle_ordermgmt.result}

  Confluent Cloud:
  ----------------
  Environment:      ${confluent_environment.lab.display_name}
  Cluster:          ${confluent_kafka_cluster.lab.display_name}
  Bootstrap:        ${confluent_kafka_cluster.lab.bootstrap_endpoint}

  Schema Registry:  ${data.confluent_schema_registry_cluster.lab.rest_endpoint}

  CDC Connector:
  --------------
  Name:             ${confluent_connector.oracle_cdc.id}
  Status:           Check at https://confluent.cloud

  Topics:           oracle_XEPDB1.ORDERMGMT.*

  Next Steps:
  -----------
  1. Wait 10-15 minutes for Oracle setup to complete
  2. SSH to Oracle: ssh -i ~/.ssh/${var.ssh_key_name}.pem ec2-user@${aws_instance.oracle.public_ip}
  3. Check setup: docker logs oracle-cdc | tail -50
  4. Verify connector: Log into Confluent Cloud console
  5. Consume data: confluent kafka topic consume oracle_XEPDB1.ORDERMGMT.CUSTOMERS --from-beginning

  See LAB_RUNBOOK.md for detailed instructions.

  ========================================
  EOT
}

output "oracle_public_ip" {
  description = "Public IP of Oracle EC2 instance"
  value       = aws_instance.oracle.public_ip
}

output "oracle_connection_string" {
  description = "Oracle connection string"
  value       = "${aws_instance.oracle.public_ip}:1521/XEPDB1"
}

output "oracle_sys_password" {
  description = "Oracle SYS password"
  value       = random_password.oracle_sys.result
  sensitive   = true
}

output "oracle_ggadmin_password" {
  description = "Oracle C##GGADMIN password"
  value       = random_password.oracle_ggadmin.result
  sensitive   = true
}

output "oracle_ordermgmt_password" {
  description = "Oracle ORDERMGMT password"
  value       = random_password.oracle_ordermgmt.result
  sensitive   = true
}

output "confluent_environment_id" {
  description = "Confluent Cloud environment ID"
  value       = confluent_environment.lab.id
}

output "confluent_cluster_id" {
  description = "Confluent Cloud cluster ID"
  value       = confluent_kafka_cluster.lab.id
}

output "confluent_bootstrap_endpoint" {
  description = "Kafka cluster bootstrap endpoint"
  value       = confluent_kafka_cluster.lab.bootstrap_endpoint
}

output "confluent_schema_registry_url" {
  description = "Schema Registry REST endpoint"
  value       = data.confluent_schema_registry_cluster.lab.rest_endpoint
}

output "connector_id" {
  description = "CDC connector ID"
  value       = confluent_connector.oracle_cdc.id
}

output "kafka_api_key" {
  description = "Kafka API key for app manager"
  value       = confluent_api_key.app_manager_kafka.id
}

output "kafka_api_secret" {
  description = "Kafka API secret for app manager"
  value       = confluent_api_key.app_manager_kafka.secret
  sensitive   = true
}

output "schema_registry_api_key" {
  description = "Schema Registry API key"
  value       = confluent_api_key.schema_registry_key.id
}

output "schema_registry_api_secret" {
  description = "Schema Registry API secret"
  value       = confluent_api_key.schema_registry_key.secret
  sensitive   = true
}
