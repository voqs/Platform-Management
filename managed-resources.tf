module "managed-repo" {
  source   = "./.modules/managed-repo"
  for_each = var.repo_list
  repo_name = each.value
  repo_description = "Test"
  repo_visibility = "Public"
}