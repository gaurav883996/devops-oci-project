variable "tenancy_ocid" {
  description = "OCID of your OCI tenancy."
  type        = string
  sensitive   = true
}

variable "user_ocid" {
  description = "OCID of the OCI user whose API key is configured."
  type        = string
  sensitive   = true
}

variable "fingerprint" {
  description = "Fingerprint of the OCI API signing key."
  type        = string
  sensitive   = true
}

variable "private_key" {
  description = "PEM-encoded OCI API signing private key."
  type        = string
  sensitive   = true
}

variable "private_key_password" {
  description = "Passphrase for the OCI API signing key, if it is encrypted."
  type        = string
  sensitive   = true
  default     = ""
}

variable "region" {
  description = "OCI region identifier, for example us-ashburn-1."
  type        = string
}

variable "compartment_ocid" {
  description = "OCID of the compartment where the database will be created."
  type        = string
}

variable "db_name" {
  description = "Database name (1-14 alphanumeric characters, beginning with a letter)."
  type        = string
  default     = "FREEADB01"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9]{0,13}$", var.db_name))
    error_message = "db_name must start with a letter and contain only 1-14 alphanumeric characters."
  }
}

variable "display_name" {
  description = "Display name for the Autonomous Database."
  type        = string
  default     = "free-autonomous-ai-database"
}

variable "admin_password" {
  description = "Administrator password (12-30 characters; include uppercase, lowercase, and a digit)."
  type        = string
  sensitive   = true

  validation {
    condition = (
      length(var.admin_password) >= 12 &&
      length(var.admin_password) <= 30 &&
      can(regex("[A-Z]", var.admin_password)) &&
      can(regex("[a-z]", var.admin_password)) &&
      can(regex("[0-9]", var.admin_password)) &&
      !strcontains(var.admin_password, "\"") &&
      !can(regex("(?i)admin", var.admin_password))
    )
    error_message = "admin_password must be 12-30 characters, include uppercase, lowercase, and numeric characters, and not contain a double quote or the word admin."
  }
}
