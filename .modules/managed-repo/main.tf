// Terraform Cloud
resource "tfe_workspace" "test" {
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


// GitHub
resource "github_repository" "repo" {
  name        = var.repo_name
  description = var.repo_description
  visibility  = var.repo_visibility
}
