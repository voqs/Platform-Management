module "managed-repo" {
  source   = "./.modules/managed-repo"
  for_each = local.repo_list
  tfe_organization = "Voqs"
  repo_name = each.value
  repo_description = "[Managed By Terraform](https://github.com/voqs/Platform-Management)"
  repo_visibility = "public"
}