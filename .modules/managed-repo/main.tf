// Terraform Cloud
resource "tfe_workspace" "state" {
  name         = var.repo_name
  organization = var.tfe_organization
  tags = {
    Location = "GitHub"
    Repository = var.repo_name
  }
}


// GitHub
resource "github_repository" "repo" {
  name        = var.repo_name
  description = var.repo_description
  visibility  = var.repo_visibility
}

resource "github_repository_environment" "production" {
  repository  = github_repository.repo.name
  environment = "Production"
}

resource "github_actions_environment_secret" "terraform_backend_secret" {
  repository      = github_repository.repo.name
  environment     = github_repository_environment.production.environment
  secret_name     = "TFE_TOKEN"
  value           = var.tfe_cloud_backend_token
}
