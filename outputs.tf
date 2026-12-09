output "autonomous_database_id" {
  description = "OCID of the Autonomous Database."
  value       = oci_database_autonomous_database.free.id
}

output "autonomous_database_name" {
  description = "Name of the Autonomous Database."
  value       = oci_database_autonomous_database.free.db_name
}

output "autonomous_database_state" {
  description = "Lifecycle state of the Autonomous Database."
  value       = oci_database_autonomous_database.free.state
}
