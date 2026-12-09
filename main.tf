resource "oci_database_autonomous_database" "free" {
  compartment_id          = var.compartment_ocid
  db_name                 = var.db_name
  display_name            = var.display_name
  db_workload             = "OLTP"
  is_free_tier            = true
  is_dedicated            = false
  is_auto_scaling_enabled = false
  admin_password          = var.admin_password
  license_model           = "LICENSE_INCLUDED"
}
