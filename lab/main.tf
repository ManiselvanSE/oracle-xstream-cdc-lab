terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    confluent = {
      source  = "confluentinc/confluent"
      version = "~> 2.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "confluent" {
  cloud_api_key    = var.confluent_cloud_api_key
  cloud_api_secret = var.confluent_cloud_api_secret
}

# ===================================================================
# AWS INFRASTRUCTURE - Oracle Database
# ===================================================================

# Security Group for Oracle
resource "aws_security_group" "oracle" {
  name        = "oracle-cdc-lab-sg-${local.resource_suffix}"
  description = "Security group for Oracle CDC Lab"

  # SSH from your IP
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  # Oracle listener
  ingress {
    description = "Oracle database"
    from_port   = 1521
    to_port     = 1521
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Open for Confluent Cloud connector
  }

  # Outbound internet
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "oracle-cdc-lab-sg-${local.resource_suffix}"
  })
}

# Get latest Amazon Linux 2023 AMI
data "aws_ssm_parameter" "amazon_linux_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Oracle EC2 Instance
resource "aws_instance" "oracle" {
  ami                    = data.aws_ssm_parameter.amazon_linux_ami.value
  instance_type          = var.instance_type
  key_name               = var.ssh_key_name
  vpc_security_group_ids = [aws_security_group.oracle.id]

  root_block_device {
    volume_type = "gp3"
    volume_size = 100
  }

  user_data = base64encode(templatefile("${path.module}/user-data.sh", {
    oracle_image    = local.oracle_image
    sys_password    = random_password.oracle_sys.result
    ggadmin_password = random_password.oracle_ggadmin.result
    ordermgmt_password = random_password.oracle_ordermgmt.result
  }))

  tags = merge(local.common_tags, {
    Name = "oracle-cdc-lab-${local.resource_suffix}"
  })
}

# Random passwords for Oracle
resource "random_password" "oracle_sys" {
  length  = 16
  special = true
}

resource "random_password" "oracle_ggadmin" {
  length  = 16
  special = true
}

resource "random_password" "oracle_ordermgmt" {
  length  = 16
  special = true
}

# ===================================================================
# CONFLUENT CLOUD - Kafka Cluster
# ===================================================================

# Confluent Cloud Environment
resource "confluent_environment" "lab" {
  display_name = "${var.environment_name}-${local.resource_suffix}"

  stream_governance {
    package = "ADVANCED"
  }
}

# Kafka Cluster
resource "confluent_kafka_cluster" "lab" {
  display_name = "cdc-lab-cluster-${local.resource_suffix}"
  availability = "SINGLE_ZONE"
  cloud        = "AWS"
  region       = var.aws_region

  basic {}

  environment {
    id = confluent_environment.lab.id
  }
}

# Schema Registry
data "confluent_schema_registry_cluster" "lab" {
  environment {
    id = confluent_environment.lab.id
  }

  depends_on = [confluent_kafka_cluster.lab]
}

# Service Accounts
resource "confluent_service_account" "app_manager" {
  display_name = "lab-app-manager-${local.resource_suffix}"
  description  = "Service account for lab environment management"
}

resource "confluent_service_account" "schema_registry" {
  display_name = "lab-sr-${local.resource_suffix}"
  description  = "Service account for Schema Registry"
}

resource "confluent_service_account" "connector" {
  display_name = "lab-connector-${local.resource_suffix}"
  description  = "Service account for CDC connector"
}

# Role Bindings
resource "confluent_role_binding" "app_manager_env_admin" {
  principal   = "User:${confluent_service_account.app_manager.id}"
  role_name   = "EnvironmentAdmin"
  crn_pattern = confluent_environment.lab.resource_name
}

resource "confluent_role_binding" "sr_admin" {
  principal   = "User:${confluent_service_account.schema_registry.id}"
  role_name   = "ResourceOwner"
  crn_pattern = format("%s/%s", confluent_environment.lab.resource_name, "schema-registry=*")
}

resource "confluent_role_binding" "connector_cluster_admin" {
  principal   = "User:${confluent_service_account.connector.id}"
  role_name   = "CloudClusterAdmin"
  crn_pattern = confluent_kafka_cluster.lab.rbac_crn
}

# API Keys
resource "confluent_api_key" "app_manager_kafka" {
  display_name = "lab-app-manager-kafka-key-${local.resource_suffix}"
  description  = "Kafka API Key for app manager"

  owner {
    id          = confluent_service_account.app_manager.id
    api_version = confluent_service_account.app_manager.api_version
    kind        = confluent_service_account.app_manager.kind
  }

  managed_resource {
    id          = confluent_kafka_cluster.lab.id
    api_version = confluent_kafka_cluster.lab.api_version
    kind        = confluent_kafka_cluster.lab.kind

    environment {
      id = confluent_environment.lab.id
    }
  }
}

resource "confluent_api_key" "schema_registry_key" {
  display_name = "lab-sr-key-${local.resource_suffix}"
  description  = "Schema Registry API Key"

  owner {
    id          = confluent_service_account.schema_registry.id
    api_version = confluent_service_account.schema_registry.api_version
    kind        = confluent_service_account.schema_registry.kind
  }

  managed_resource {
    id          = data.confluent_schema_registry_cluster.lab.id
    api_version = data.confluent_schema_registry_cluster.lab.api_version
    kind        = data.confluent_schema_registry_cluster.lab.kind

    environment {
      id = confluent_environment.lab.id
    }
  }
}

resource "confluent_api_key" "connector_kafka" {
  display_name = "lab-connector-kafka-key-${local.resource_suffix}"
  description  = "Kafka API Key for connector"

  owner {
    id          = confluent_service_account.connector.id
    api_version = confluent_service_account.connector.api_version
    kind        = confluent_service_account.connector.kind
  }

  managed_resource {
    id          = confluent_kafka_cluster.lab.id
    api_version = confluent_kafka_cluster.lab.api_version
    kind        = confluent_kafka_cluster.lab.kind

    environment {
      id = confluent_environment.lab.id
    }
  }
}

# ===================================================================
# CDC CONNECTOR
# ===================================================================

resource "confluent_connector" "oracle_cdc" {
  environment {
    id = confluent_environment.lab.id
  }

  kafka_cluster {
    id = confluent_kafka_cluster.lab.id
  }

  config_sensitive = {
    "database.password" = random_password.oracle_ggadmin.result
  }

  config_nonsensitive = {
    "connector.class"          = "OracleXStreamSource"
    "name"                     = "oracle-xstream-cdc-lab"
    "kafka.auth.mode"          = "SERVICE_ACCOUNT"
    "kafka.service.account.id" = confluent_service_account.connector.id

    "database.hostname"        = aws_instance.oracle.public_ip
    "database.port"            = "1521"
    "database.user"            = "C##GGADMIN"
    "database.dbname"          = "XE"
    "database.service.name"    = "XEPDB1"
    "database.pdb.name"        = "XEPDB1"
    "database.out.server.name" = "XOUT"

    "table.include.list"       = "ORDERMGMT.*"
    "topic.prefix"             = "oracle_"
    "snapshot.mode"            = "initial"

    "output.data.format"       = "AVRO"
    "output.key.format"        = "AVRO"

    "tasks.max"                = "1"
  }

  depends_on = [
    confluent_api_key.connector_kafka,
    confluent_role_binding.connector_cluster_admin,
    aws_instance.oracle
  ]
}
