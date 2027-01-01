// Free tier only allows one team to exist (and that's named 'owners')
data "tfe_team" "owners" {
  name         = "owners"
  organization = "Voqs"
}

// Rotate the token monthly for security
resource "time_rotating" "team_token_rotation" {
  rotation_days = 30
}

resource "tfe_team_token" "team_token" {
  team_id     = data.tfe_team.owners.id
  description = "Token for team 'owners'"
  expired_at  = time_rotating.team_token_rotation.rotation_rfc3339
  lifecycle {
    replace_triggered_by = [time_rotating.team_token_rotation.id]
  }
}


module "managed-repo" {
  source   = "./.modules/managed-repo"
  for_each = local.repo_list
  tfe_organization = "Voqs"
  code_owner = "voqs"
  repo_name = each.value
  repo_description = "[Managed By Terraform](https://github.com/voqs/Platform-Management)"
  repo_visibility = "public"
  tfe_cloud_backend_token = tfe_team_token.team_token.token
}