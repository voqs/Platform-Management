// Terraform Cloud
resource "tfe_workspace" "state" {
  name         = var.repo_name
  organization = var.tfe_organization
  tags = {
    Location = "GitHub"
    Repository = var.repo_name
  }
}

resource "tfe_team" "workspace_team" {
  organization = var.tfe_organization
  name         = "Team-${var.repo_name}"
}

resource "time_rotating" "team_token_rotation" {
  rotation_days = 30
}

resource "tfe_team_token" "team_token" {
  team_id     = tfe_team.workspace_team.id
  description = "Token for team Team-${var.repo_name} in workspace ${var.repo_name}"
  expired_at  = time_rotating.team_token_rotation.rotation_rfc3339
  lifecycle {
    replace_triggered_by = [time_rotating.team_token_rotation.id]
  }
}

resource "tfe_team_access" "team_access" {
  team_id      = tfe_team.workspace_team.id
  workspace_id = tfe_workspace.state.id
  permissions {
    runs              = "plan"
    variables         = "read"
    state_versions    = "write"
    sentinel_mocks    = "none"
    workspace_locking = false
    run_tasks         = false
    policy_overrides  = false
  }
}


// GitHub
resource "github_repository" "repo" {
  name        = var.repo_name
  description = var.repo_description
  visibility  = var.repo_visibility
  depends_on = [ tfe_team_token.team_token ]
}

resource "github_repository_environment" "production" {
  repository  = github_repository.repo.name
  environment = "Production"
}

resource "github_actions_environment_secret" "terraform_backend_secret" {
  repository      = github_repository.repo.name
  environment     = github_repository_environment.production.environment
  secret_name     = "TFE_TOKEN"
  value           = tfe_team_token.team_token.token
}
