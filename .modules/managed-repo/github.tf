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

resource "github_branch" "development" {
  repository    = github_repository.repo.name
  branch        = "dev"
  source_branch = "main"
}

resource "github_branch_default" "default_main" {
  repository = github_repository.repo.name
  branch     = "main"
}

resource "github_repository_vulnerability_alerts" "repo_alerts" {
  repository = github_repository.repo.name
  enabled    = true
}

resource "github_repository_file" "repo_readme_file" {
  repository          = github_repository.repo.name
  branch              = "main"
  file                = "README"
  content             = <<-EOT
      # ${var.repo_name}

      This repository is managed by [Platform-Management](https://github.com/voqs/Platform-Management).
    EOT
  commit_message      = "Initial commit by Terraform"
  overwrite_on_create = true
  # need this to run before the rules are created
}
resource "github_repository_file" "repo_gitignore_file" {
  repository          = github_repository.repo.name
  branch              = "main"
  file                = ".gitignore"
  content             = <<-EOT
      **/*.tfstate
      **/*.tfstate.*
      .terraform/
      *.tfvars
      *.tfvars.json
    EOT
  commit_message      = "Initial commit by Terraform"
  overwrite_on_create = true
  # need this to run before the rules are created
}
