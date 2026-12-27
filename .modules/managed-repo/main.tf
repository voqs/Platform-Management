// Terraform Cloud
resource "time_rotating" "team_token" {
  rotation_days = 30
}

resource "tfe_team_token" "example" {
  team_id     = ""
  description = ""
  expired_at  = time_rotating.team_token.rotation_rfc3339
  lifecycle {
    replace_triggered_by = [time_rotating.team_token.id]
  }
}

resource "tfe_workspace" "test" {
  name         = var.repo_name
  organization = ""
  tags = {
    environment = ""
    team_owner  = ""
  }
}


// GitHub
resource "github_repository" "repo" {
  name        = var.repo_name
  description = var.repo_description
  visibility  = var.repo_visibility
}
