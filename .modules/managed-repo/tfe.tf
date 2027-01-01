resource "tfe_workspace" "state" {
  name         = var.repo_name
  organization = var.tfe_organization
}

resource "tfe_workspace_settings" "state-settings" {
  workspace_id   = tfe_workspace.state.id
  description    = "Terraform backend for GitHub repo ${ var.repo_name }"
  execution_mode = "local"
  tags = {
    Location = "GitHub"
    Repository = var.repo_name
    Terraform_Managed = "True"
  }
}