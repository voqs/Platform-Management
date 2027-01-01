// Manage the Platform-Management TFE workspace and GitHub repo itself also to ensure uniformity
data "tfe_workspace" "platform-management" {
  name         = "voqs/Platform-Management"
  organization = "Voqs"
}

resource "tfe_workspace_settings" "platform-management-settings" {
  workspace_id   = data.tfe_workspace.platform-management.id
  description    = "Terraform backend for GitHub repo Platform-Management"
  execution_mode = "local"
  tags = {
    Location = "GitHub"
    Repository = Platform-Management
    Terraform_Managed = "False"
  }
}


data "github_repository" "Platform_Management" {
  full_name = "voqs/Platform-Management"
}
