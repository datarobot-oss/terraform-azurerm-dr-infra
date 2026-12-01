variable "name" {
  description = "Name to use as a prefix for created resources"
  type        = string
}

variable "domain_name" {
  description = "Name of the domain to use for the DataRobot application. If create_dns_zones is true then zones will be created for this domain. It is also used by the cert-manager helm chart for DNS validation and as a domain filter by the external-dns helm chart."
  type        = string
  default     = null
}

variable "location" {
  description = "Azure location to create resources in"
  type        = string
}

variable "tags" {
  description = "A map of tags to add to all created resources"
  type        = map(string)
  default = {
    managed-by = "terraform"
  }
}


################################################################################
# Resource Group
################################################################################

variable "create_resource_group" {
  description = "Create a new Azure resource group. Ignored if existing existing_resource_group_name is specified."
  type        = bool
  default     = true
}

variable "existing_resource_group_name" {
  description = "Name of existing resource group to use"
  type        = string
  default     = null
}


################################################################################
# Network
################################################################################

variable "existing_vnet_name" {
  description = "Name of an existing VNet to use. When specified, other network variables are ignored."
  type        = string
  default     = null
}

variable "create_network" {
  description = "Create a new Azure Virtual Network. Ignored if an existing existing_vnet_name is specified."
  type        = bool
  default     = true
}

variable "network_address_space" {
  description = "CIDR block to be used for the new VNet. By default, AKS uses 10.0.0.0/16 for services and 10.244.0.0/16 for pods. This should not overlap with the kubernetes_service_cidr or kubernetes_pod_cidr variables."
  type        = string
  default     = "10.1.0.0/16"
}


################################################################################
# DNS
################################################################################

variable "existing_public_dns_zone_id" {
  description = "ID of existing public hosted zone to use for public DNS records created by external-dns and public LetsEncrypt certificate validation by cert-manager. This is required when create_dns_zones is false and ingress_nginx and internet_facing_ingress_lb are true or when cert_manager and cert_manager_letsencrypt_clusterissuers are true."
  type        = string
  default     = null
}

variable "existing_private_dns_zone_id" {
  description = "ID of existing private hosted zone to use for private DNS records created by external-dns. This is required when create_dns_zones is false and ingress_nginx is true with internet_facing_ingress_lb false."
  type        = string
  default     = null
}

variable "create_dns_zones" {
  description = "Create DNS zones for domain_name. Ignored if existing_public_dns_zone_id and existing_private_dns_zone_id are specified."
  type        = bool
  default     = true
}

variable "private_dns_zone_vnet_link_name" {
  description = "Name of the virtual network link between the private DNS zone and the VNet. Defaults to <name>-private-dns. Set it to the existing link name when migrating to avoid recreating the link."
  type        = string
  default     = null
}


################################################################################
# Storage
################################################################################

variable "existing_storage_account_id" {
  description = "ID of existing Azure Storage Account to use for DataRobot file storage. When specified, all other storage variables will be ignored."
  type        = string
  default     = null
}

variable "create_storage" {
  description = "Create a new Azure Storage account and container. Ignored if an existing_storage_account_id is specified."
  type        = bool
  default     = true
}

variable "storage_account_replication_type" {
  description = "Storage account data replication type as described in https://learn.microsoft.com/en-us/azure/storage/common/storage-redundancy"
  type        = string
  default     = "ZRS"
}

variable "storage_public_network_access_enabled" {
  description = "Whether the public network access to the storage account is enabled"
  type        = bool
  default     = true
}

variable "storage_network_rules_default_action" {
  description = "Specifies the default action of the storage firewall to allow or deny when no other rules match"
  type        = string
  default     = "Allow"

  validation {
    condition     = contains(["Deny", "Allow"], var.storage_network_rules_default_action)
    error_message = "Valid options are Deny or Allow"
  }
}

variable "storage_public_ip_allow_list" {
  description = "List of public IP or IP ranges in CIDR Format which are allowed to access the storage account. Only IPv4 addresses are allowed. /31 CIDRs, /32 CIDRs, and Private IP address ranges (as defined in RFC 1918), are not allowed. Ignored if storage_public_network_access_enabled is false."
  type        = list(string)
  default     = []
}

variable "storage_virtual_network_subnet_ids" {
  description = "List of resource IDs for subnets which are allowed to access the storage account"
  type        = list(string)
  default     = null
}


################################################################################
# Container Registry
################################################################################

variable "existing_container_registry_id" {
  description = "ID of existing container registry to use"
  type        = string
  default     = null
}


variable "create_container_registry" {
  description = "Create a new Azure Container Registry. Ignored if an existing existing_container_registry_id is specified."
  type        = bool
  default     = true
}

variable "container_registry_name" {
  description = "Name of the container registry. If not specified, a unique name is generated from the `name` variable."
  type        = string
  default     = null
}

variable "container_registry_zone_redundancy_enabled" {
  description = "Whether zone redundancy is enabled for the container registry"
  type        = bool
  default     = true
}

variable "container_registry_identity_type" {
  description = "Type of managed identity to assign to the container registry. Set to 'SystemAssigned' when a credential set is attached."
  type        = string
  default     = null
}

variable "container_registry_public_network_access_enabled" {
  description = "Whether the public network access to the container registry is enabled"
  type        = bool
  default     = true
}

variable "container_registry_network_rules_default_action" {
  description = "Specifies the default action of allow or deny when no other rules match"
  type        = string
  default     = "Allow"

  validation {
    condition     = contains(["Deny", "Allow"], var.container_registry_network_rules_default_action)
    error_message = "Valid options are Deny or Allow"
  }
}

variable "container_registry_ip_allow_list" {
  description = "List of CIDR blocks to allow access to the container registry. Only IPv4 addresses are allowed"
  type        = list(string)
  default     = []
}


################################################################################
# Pull-Through Cache
################################################################################

variable "create_pull_through_cache" {
  description = "Create an Azure Container Registry cache rule that caches Docker Hub images. Requires a container registry, plus either pull_through_cache_dockerhub_username and pull_through_cache_dockerhub_access_token or existing Key Vault secret IDs."
  type        = bool
  default     = false
}

variable "pull_through_cache_dockerhub_username" {
  description = "Docker Hub username the cache rule uses to authenticate to Docker Hub. Stored in a Key Vault created by this module."
  type        = string
  default     = null
}

variable "pull_through_cache_dockerhub_access_token" {
  description = "Docker Hub personal access token the cache rule uses to authenticate to Docker Hub. Stored in a Key Vault created by this module and in Terraform state."
  type        = string
  default     = null
  sensitive   = true
}

variable "pull_through_cache_rule_name" {
  description = "Name of the cache rule. Cached images are pulled as <login_server>/<rule_name>/<namespace>/<image>:<tag>."
  type        = string
  default     = "datarobot-remote"
}

variable "pull_through_cache_credential_set_name" {
  description = "Name of the container registry credential set holding the Docker Hub credentials"
  type        = string
  default     = "dockerhub-remote-credential-set"
}

variable "pull_through_cache_key_vault_name" {
  description = "Name of the Key Vault created to store the Docker Hub credentials. If not specified, a unique name is generated from the `name` variable. Ignored if existing secret IDs are specified."
  type        = string
  default     = null
}

variable "existing_pull_through_cache_username_secret_id" {
  description = "Versionless ID of an existing Key Vault secret holding the Docker Hub username. When specified with existing_pull_through_cache_password_secret_id, no Key Vault is created and the credential set identity must be granted read access to the secrets."
  type        = string
  default     = null
}

variable "existing_pull_through_cache_password_secret_id" {
  description = "Versionless ID of an existing Key Vault secret holding the Docker Hub access token"
  type        = string
  default     = null
}


################################################################################
# Kubernetes
################################################################################

variable "existing_aks_cluster_name" {
  description = "Name of existing AKS cluster to use. When specified, all other kubernetes variables will be ignored."
  type        = string
  default     = null
}

variable "create_kubernetes_cluster" {
  description = "Create a new Azure Kubernetes Service cluster. All kubernetes and helm chart variables are ignored if this variable is false."
  type        = bool
  default     = true
}

variable "kubernetes_cluster_version" {
  description = "AKS cluster version"
  type        = string
  default     = null
}

variable "kubernetes_cluster_endpoint_public_access" {
  description = "Whether or not the Kubernetes API endpoint should be exposed to the public internet. When false, the cluster endpoint is only available internally to the virtual network."
  type        = bool
  default     = true
}

variable "kubernetes_cluster_endpoint_public_access_cidrs" {
  description = "List of CIDR blocks which can access the Kubernetes API server endpoint"
  type        = list(string)
  default     = []
}

variable "existing_kubernetes_node_subnet" {
  description = "ID of an existing subnet to use for the AKS node pools. Required when an existing_network_id is specified. Ignored if create_network is true and no existing_network_id is specified."
  type        = string
  default     = null
}

variable "kubernetes_pod_cidr" {
  description = "The CIDR to use for Kubernetes pod IP addresses"
  type        = string
  default     = null
}

variable "kubernetes_service_cidr" {
  description = "The CIDR to use for Kubernetes service IP addresses"
  type        = string
  default     = null
}

variable "kubernetes_dns_service_ip" {
  description = "IP address within the Kubernetes service address range that will be used by cluster service discovery (kube-dns)"
  type        = string
  default     = null
}

variable "kubernetes_default_node_pool" {
  description = "Specifies configuration for System mode node pool"
  type        = any
  default = {
    name                        = "system"
    temporary_name_for_rotation = "systemtemp"
    zones                       = ["1", "2"]
    vm_size                     = "Standard_DS4_v2"
    host_encryption_enabled     = false
    fips_enabled                = false
    auto_scaling_enabled        = true
    node_count                  = 2
    min_count                   = 2
    max_count                   = 4
  }
}

variable "kubernetes_node_pools" {
  description = "Map of AKS node pools"
  type        = any
  default = {
    drcpu = {
      zones      = ["1", "2"]
      vm_size    = "Standard_D32s_v4"
      node_count = 2
      min_count  = 2
      max_count  = 10
      node_labels = {
        "datarobot.com/node-capability" = "cpu"
      }
      node_taints = []
    }
    drgpu = {
      vm_size    = "Standard_NC4as_T4_v3"
      node_count = 0
      min_count  = 0
      max_count  = 10
      node_labels = {
        "datarobot.com/node-capability" = "gpu"
      }
      node_taints = ["nvidia.com/gpu=true:NoSchedule"]
    }
  }
}


################################################################################
# App Identity
################################################################################

variable "create_app_identity" {
  description = "Create a new identity for the DataRobot application"
  type        = bool
  default     = true
}

variable "app_identity_type" {
  description = "Type of identity to create for the DataRobot application. Use azuread_application when the application needs access to resources in another Azure tenant, such as a customer-managed storage account. Creating an AzureAD application requires Microsoft Graph permissions (e.g. Application.ReadWrite.OwnedBy)."
  type        = string
  default     = "user_assigned_identity"

  validation {
    condition     = contains(["user_assigned_identity", "azuread_application"], var.app_identity_type)
    error_message = "app_identity_type must be one of: user_assigned_identity, azuread_application."
  }
}

variable "app_identity_azuread_application_owners" {
  description = "Additional object IDs to set as owners of the AzureAD application and service principal when app_identity_type is azuread_application. The identity running Terraform is always an owner."
  type        = list(string)
  default     = []
}

variable "app_identity_azuread_application_display_name" {
  description = "Display name of the AzureAD application when app_identity_type is azuread_application. Defaults to the generated identity name."
  type        = string
  default     = null
}

variable "app_identity_create_client_secret" {
  description = "Create a client secret for the AzureAD application when app_identity_type is azuread_application"
  type        = bool
  default     = false
}

variable "datarobot_namespace" {
  description = "Kubernetes namespace in which the DataRobot application will be installed"
  type        = string
  default     = "dr-app"
}

variable "datarobot_service_accounts" {
  description = "Kubernetes service accounts in the datarobot_namespace to provide with Storage Blob Data Contributor and AcrPush access"
  type        = set(string)
  default = [
    "datarobot-storage-sa",
    "dynamic-worker",
    "kubeworker-sa",
    "prediction-server-sa",
    "internal-api-sa",
    "build-service",
    "tileservergl-sa",
    "nbx-notebook-revisions-account",
    "buzok-account",
    "exec-manager-qw",
    "exec-manager-wrangling",
    "lrs-job-manager",
    "blob-view-service",
    "spark-compute-services-sa",
    "secret-mgmt-service-account",
  ]
}


################################################################################
# PostgreSQL
################################################################################

variable "create_postgres" {
  description = "Whether to create a Azure PostgreSQL Flexible Server"
  type        = bool
  default     = false
}

variable "existing_postgres_subnet" {
  description = "ID of existing virtual network subnet to create the PostgreSQL Flexible Server. The provided subnet should not have any other resource deployed in it and this subnet will be delegated to the PostgreSQL Flexible Server, if not already delegated. Required when an existing_network_id is specified. Ignored if create_network is true and no existing_network_id is specified."
  type        = string
  default     = null
}

variable "postgres_multi_az" {
  description = "Create Postgres PostgreSQL Flexible Server in ZoneRedundant high availability mode"
  type        = bool
  default     = false
}

variable "postgres_version" {
  description = "The version of PostgreSQL Flexible Server to use"
  type        = string
  default     = "17"
}

variable "postgres_sku_name" {
  description = "The SKU Name for the PostgreSQL Flexible Server"
  type        = string
  default     = "GP_Standard_D2ds_v4"
}

variable "postgres_storage_mb" {
  description = "The max storage allowed for the PostgreSQL Flexible Server in MB. Default is 32768."
  type        = number
  default     = null
}

variable "postgres_backup_retention_days" {
  description = "The backup retention days for the PostgreSQL Flexible Server. Possible values are between 7 and 35 days."
  type        = number
  default     = 7
}

variable "postgres_server_configurations" {
  description = "A map of PostgreSQL Flexible Server configuration name/value pairs"
  type        = map(string)
  default = {
    "azure.extensions"                    = "UUID-OSSP,PLPGSQL,PG_STAT_STATEMENTS,VECTOR,PG_TRGM,PGCRYPTO"
    "password_encryption"                 = "SCRAM-SHA-256"
    "azure.accepted_password_auth_method" = "MD5,SCRAM-SHA-256"
  }
}

variable "password_constraints" {
  description = "Constraints to put on any generated passwords"
  type = object({
    length           = number
    min_lower        = optional(number)
    min_numeric      = optional(number)
    min_upper        = optional(number)
    min_special      = optional(number, 0)
    special          = optional(bool)
    override_special = optional(string)
  })
  default = {
    length           = 32
    min_lower        = 1
    min_numeric      = 1
    min_upper        = 1
    override_special = "-"
  }
}

variable "postgres_name" {
  description = "Name of the PostgreSQL Flexible Server. If not specified, the `name` variable will be used."
  type        = string
  default     = null
}

variable "postgres_private_dns_zone_name" {
  description = "Override the private DNS zone name for PostgreSQL. Set to the existing zone name when migrating to avoid recreating the server."
  type        = string
  default     = "privatelink.postgres.database.azure.com"
}

################################################################################
# Redis
################################################################################

variable "create_redis" {
  description = "Whether to create an Azure Cache for Redis instance"
  type        = bool
  default     = false
}

variable "existing_redis_subnet" {
  description = "ID of existing virtual network subnet to create the Azure Cache for Redis private endpoint in. Required when an existing_network_id is specified. Ignored if create_network is true and no existing_network_id is specified."
  type        = string
  default     = null
}

variable "redis_capacity" {
  description = "The size of the Redis cache to deploy. Valid values for a SKU family of C (Basic/Standard) are 0, 1, 2, 3, 4, 5, 6, and for P (Premium) family are 1, 2, 3, 4, 5."
  type        = number
  default     = 4
}

variable "redis_version" {
  description = "Redis version. Only major version needed. Possible values are 4 and 6. Defaults to 6."
  type        = number
  default     = null
}

variable "redis_name" {
  description = "Name of the Azure Cache for Redis instance. If not specified, the `name` variable will be used."
  type        = string
  default     = null
}

variable "redis_private_endpoint_name" {
  description = "Name of the Redis private endpoint. If not specified, defaults to `<redis_name>-redis`."
  type        = string
  default     = null
}

variable "redis_private_service_connection_name" {
  description = "Name of the Redis private service connection. If not specified, defaults to the private endpoint name."
  type        = string
  default     = null
}


################################################################################
# MongoDB
################################################################################

variable "create_mongodb" {
  description = "Whether to create a MongoDB Atlas instance"
  type        = bool
  default     = false
}

variable "existing_mongodb_subnet" {
  description = "Existing subnet IDs to be used for the MongoDB Atlas instance. Required when an existing_network_id is specified."
  type        = string
  default     = null
}

variable "mongodb_name" {
  description = "Name of the MongoDB Atlas instance. If not specified, the `name` variable will be used."
  type        = string
  default     = null
}

variable "mongodb_private_endpoint_name" {
  description = "Name of the MongoDB Atlas private endpoint. If not specified, defaults to `<mongodb_name>-mongodb`."
  type        = string
  default     = null
}

variable "mongodb_version" {
  description = "MongoDB version"
  type        = string
  default     = "7.0"
}

variable "mongodb_atlas_org_id" {
  description = "Atlas organization ID"
  type        = string
  default     = null
}

variable "mongodb_atlas_public_key" {
  description = "Public API key for Mongo Atlas"
  type        = string
  default     = ""
}

variable "mongodb_atlas_private_key" {
  description = "Private API key for Mongo Atlas"
  type        = string
  default     = ""
}

variable "mongodb_termination_protection_enabled" {
  description = "Enable protection to avoid accidental production cluster termination"
  type        = bool
  default     = false
}

variable "mongodb_audit_enable" {
  type        = bool
  description = "Enable database auditing for production instances only(cost incurred 10%)"
  default     = false
}

variable "mongodb_atlas_auto_scaling_disk_gb_enabled" {
  description = "Enable Atlas disk size autoscaling"
  type        = bool
  default     = true
}

variable "mongodb_atlas_disk_size" {
  description = "Starting atlas disk size"
  type        = string
  default     = "20"
}

variable "mongodb_atlas_instance_type" {
  description = "atlas instance type"
  type        = string
  default     = "M30"
}

variable "mongodb_admin_username" {
  description = "MongoDB admin username"
  type        = string
  default     = "pcs-mongodb"
}

variable "mongodb_enable_slack_alerts" {
  description = "Enable alert notifications to a Slack channel. When `true`, `slack_api_token` and `slack_notification_channel` must be set."
  type        = string
  default     = false
}

variable "mongodb_slack_api_token" {
  description = "Slack API token to use for alert notifications. Required when `enable_slack_alerts` is `true`."
  type        = string
  default     = null
}

variable "mongodb_slack_notification_channel" {
  description = "Slack channel to send alert notifications to. Required when `enable_slack_alerts` is `true`."
  type        = string
  default     = null
}

variable "mongodb_atlas_compute_auto_scaling_enabled" {
  description = "Enable Atlas compute autoscaling"
  type        = bool
  default     = false
}

variable "mongodb_atlas_compute_auto_scaling_min_instance_size" {
  description = "Minimum instance size for Atlas compute autoscaling. Required when mongodb_atlas_compute_auto_scaling_enabled is true."
  type        = string
  default     = null
}

variable "mongodb_atlas_compute_auto_scaling_max_instance_size" {
  description = "Maximum instance size for Atlas compute autoscaling"
  type        = string
  default     = "M80"
}

variable "mongodb_backup_schedule" {
  description = "Configuration for the MongoDB Atlas cloud backup schedule policy items and cross-region copy settings"
  type = object({
    policy_item_hourly = optional(object({
      frequency_interval = optional(number, 6)
      retention_unit     = optional(string, "days")
      retention_value    = optional(number, 7)
    }), {})
    policy_item_daily = optional(object({
      frequency_interval = optional(number, 1)
      retention_unit     = optional(string, "days")
      retention_value    = optional(number, 30)
    }), {})
    policy_item_weekly = optional(object({
      frequency_interval = optional(number, 6)
      retention_unit     = optional(string, "days")
      retention_value    = optional(number, 30)
    }), {})
    policy_item_monthly = optional(object({
      frequency_interval = optional(number, 1)
      retention_unit     = optional(string, "months")
      retention_value    = optional(number, 1)
    }), {})
    copy_settings = optional(object({
      enabled            = optional(bool, true)
      cloud_provider     = optional(string, "AZURE")
      frequencies        = optional(list(string), ["DAILY"])
      should_copy_oplogs = optional(bool, false)
    }), {})
  })
  default = {}
}


################################################################################
# Helm Charts
################################################################################

variable "install_helm_charts" {
  description = "Whether to install helm charts into the target EKS cluster. All other helm chart variables are ignored if this is `false`."
  type        = bool
  default     = true
}

variable "ingress_nginx" {
  description = "Install the ingress-nginx helm chart to use as the ingress controller for the AKS cluster. All other ingress_nginx variables are ignored if this variable is false."
  type        = bool
  default     = true
}

variable "internet_facing_ingress_lb" {
  description = "Determines the type of Standard Load Balancer created for AKS ingress. If true, a public Standard Load Balancer will be created. If false, an internal Standard Load Balancer will be created."
  type        = bool
  default     = true
}

variable "ingress_nginx_chart_version" {
  description = "Version of the ingress-nginx helm chart to install."
  type        = string
  default     = "4.15.1"
}

variable "ingress_nginx_values_overrides" {
  description = "Values in raw yaml format to pass to helm."
  type        = string
  default     = null
}

variable "cert_manager" {
  description = "Install the cert-manager helm chart. All other cert_manager variables are ignored if this variable is false."
  type        = bool
  default     = true
}

variable "cert_manager_letsencrypt_clusterissuers" {
  description = "Whether to create letsencrypt-prod and letsencrypt-staging ClusterIssuers"
  type        = bool
  default     = true
}

variable "cert_manager_letsencrypt_email_address" {
  description = "Email address for the certificate owner. Let's Encrypt will use this to contact you about expiring certificates, and issues related to your account. Only required if cert_manager_letsencrypt_clusterissuers is true."
  type        = string
  default     = "user@example.com"
}

variable "cert_manager_chart_version" {
  description = "Version of the cert-manager helm chart to install."
  type        = string
  default     = "v1.21.2"
}

variable "cert_manager_values_overrides" {
  description = "Values in raw yaml format to pass to helm."
  type        = string
  default     = null
}

variable "external_dns" {
  description = "Install the external_dns helm chart to create DNS records for ingress resources matching the domain_name variable. All other external_dns variables are ignored if this variable is false."
  type        = bool
  default     = true
}

variable "external_dns_chart_version" {
  description = "Version of the external-dns helm chart to install."
  type        = string
  default     = "1.23.0"
}

variable "external_dns_values_overrides" {
  description = "Values in raw yaml format to pass to helm."
  type        = string
  default     = null
}

variable "nvidia_device_plugin" {
  description = "Install the nvidia-device-plugin helm chart to expose node GPU resources to the AKS cluster. All other nvidia_device_plugin variables are ignored if this variable is false."
  type        = bool
  default     = true
}

variable "nvidia_device_plugin_chart_version" {
  description = "Version of the nvidia-device-plugin helm chart to install."
  type        = string
  default     = "0.20.1"
}

variable "nvidia_device_plugin_values_overrides" {
  description = "Values in raw yaml format to pass to helm."
  type        = string
  default     = null
}

variable "descheduler" {
  description = "Install the descheduler helm chart to enable rescheduling of pods. All other descheduler variables are ignored if this variable is false"
  type        = bool
  default     = true
}

variable "descheduler_chart_version" {
  description = "Version of the descheduler helm chart to install."
  type        = string
  default     = "0.37.0"
}

variable "descheduler_values_overrides" {
  description = "Values in raw yaml format to pass to helm."
  type        = string
  default     = null
}

################################################################################
# Privaete Link Service
################################################################################
variable "create_ingress_pl_service" {
  description = "Expose the internal LB created by the ingress-nginx controller as an Azure Private Link Service. Only applies if internet_facing_ingress_lb is false."
  type        = bool
  default     = false
}

variable "existing_load_balancer_name" {
  description = "Name of an existing Azure Load Balancer to expose via the Private Link Service."
  type        = string
  default     = null
}

variable "ingress_pl_visibility_subscription_ids" {
  description = "A list of Subscription UUID/GUID's that will be able to see the ingress Private Link Service. Only applies if internet_facing_ingress_lb is false."
  type        = list(string)
  default     = null
}

variable "ingress_pl_auto_approval_subscription_ids" {
  description = "A list of Subscription UUID/GUID's that will be automatically be able to use this Private Link Service. Only applies if internet_facing_ingress_lb is false."
  type        = list(string)
  default     = null
}

variable "ingress_pl_service_name" {
  description = "Name of the Azure Private Link Service. If not specified, defaults to `<name>-ingress-pl-service`."
  type        = string
  default     = null
}

################################################################################
# Observability
################################################################################

variable "create_observability" {
  description = "Whether to create the observability components."
  type        = bool
  default     = false
}

variable "observability_grafana_admin_principal_ids" {
  description = "The principal ID for Grafana admin access in the observability module."
  type        = list(string)
  default     = []
}

variable "observability_grafana_editor_principal_ids" {
  description = "The principal IDs for Grafana editor access in the observability module."
  type        = list(string)
  default     = []
}

variable "observability_grafana_viewer_principal_ids" {
  description = "The principal IDs for Grafana viewer access in the observability module."
  type        = list(string)
  default     = []
}

variable "observability_grafana_major_version" {
  description = "The major version of Grafana to deploy in the observability module."
  type        = number
  default     = 12
}

# Custom Private Endpoints
################################################################################
variable "custom_private_endpoints" {
  description = "A list of custom private endpoints"
  type = list(object({
    resource_id       = string
    subresource_names = list(string)
    private_dns_zone  = string
    private_dns_name  = string
    create_dns_zone   = optional(bool, true)
    request_message   = optional(string, "Private endpoint request for DataRobot")
    name_override     = optional(string, null)

    dns_zone_link_name              = optional(string, null)
    private_service_connection_name = optional(string, null)
  }))
  default = []
}

variable "private_storage_endpoints" {
  description = "A list of private storage endpoints"
  type = list(object({
    type          = string
    name_override = optional(string, null)

    request_message                 = optional(string, "Private endpoint request for DataRobot")
    dns_zone_link_name              = optional(string, null)
    private_service_connection_name = optional(string, null)
  }))
  default = [
    { type = "blob" },
    { type = "dfs" },
  ]
}

variable "private_endpoints_subnet_id" {
  description = "ID of the subnet for the custom and storage private endpoints. Defaults to the Kubernetes nodes subnet. Changing it replaces the endpoints."
  type        = string
  default     = null
}
