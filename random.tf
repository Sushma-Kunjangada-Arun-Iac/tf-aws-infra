# random.tf
resource "random_password" "db_pass" {
  length           = 16
  special          = true
  override_special = "!#$%^&*()-_=+[]{}<>?.,:;|~" # Excludes '/', '@', '"', and space
}

output "generated_db_password" {
  value     = random_password.db_pass.result
  sensitive = true
}
