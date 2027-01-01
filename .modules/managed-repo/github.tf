data "github_user" "current" {
  username = "voqs"
}

// Repository
resource "github_repository" "repo" {
  name        = var.repo_name
  description = var.repo_description
  visibility  = var.repo_visibility
}
resource "github_repository_vulnerability_alerts" "repo_alerts" {
  repository = github_repository.repo.name
  enabled    = true
}


// Branches
resource "github_branch" "development" {
  repository    = github_repository.repo.name
  branch        = "dev"
  source_branch = "main"
  // The Initial commit creates the main branch
  depends_on = [ github_repository_file.repo_readme_file ]
}
resource "github_branch_default" "main" {
  repository = github_repository.repo.name
  branch     = "main"
  depends_on = [ github_repository_file.repo_readme_file ]
}


// Environments
resource "github_repository_environment" "production" {
  repository          = github_repository.repo.name
  environment         = "Production"
  can_admins_bypass   = false
  prevent_self_review = true
  wait_timer          = 0
  deployment_branch_policy {
    custom_branch_policies = true
    protected_branches     = false
  }
  reviewers {
    users = [
      data.github_user.current.id
    ]
  }
}


// Rules
resource "github_repository_ruleset" "main_ruleset" {
  name        = "Main-Protection"
  repository  = github_repository.repo.name
  target      = "branch"
  enforcement = "active"
  // Allow myself to bypass the branch protection rules. (Temporary until the repo is fully in code)
  bypass_actors {
    actor_id    = data.github_user.current.id
    actor_type  = "User"
    bypass_mode = "always"
  }
  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }
  rules {
    creation                = false
    deletion                = true
    non_fast_forward        = true
    required_linear_history = false
    required_signatures     = false
    update                  = false
    pull_request {
      allowed_merge_methods             = ["merge", "rebase"]
      dismiss_stale_reviews_on_push     = false
      require_code_owner_review         = true
      require_last_push_approval        = false
      required_approving_review_count   = 1
      required_review_thread_resolution = false
    }
  }
  // So the commit files are commited before the rules are enforced
  depends_on = [
    github_repository_file.repo_readme_file,
    github_repository_file.repo_gitignore_file,
    github_repository_file.code_owners
  ]
}


// Actions 
resource "github_actions_repository_permissions" "perms" {
  repository           = github_repository.repo.name
  enabled              = true
  allowed_actions      = "selected"
  sha_pinning_required = false
  allowed_actions_config {
    github_owned_allowed = true
    patterns_allowed     = [
      "actions/**",
      "hashicorp/**"
    ]
  }
}
resource "github_workflow_repository_permissions" "workflow_perms" {
  repository                       = github_repository.repo.name
  default_workflow_permissions     = "read"
  can_approve_pull_request_reviews = false
}


// Secrets
resource "github_actions_environment_secret" "terraform_backend_secret" {
  repository      = github_repository.repo.name
  environment     = github_repository_environment.production.environment
  secret_name     = "TFE_TOKEN"
  value           = var.tfe_cloud_backend_token
}


// Commit Files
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
  depends_on = [ github_repository_file.repo_readme_file ]
}
resource "github_repository_file" "code_owners" {
  repository          = github_repository.repo.name
  branch              = "main"
  file                = ".github/CODEOWNERS"
  content             = <<-EOT
    * @${var.code_owner}
  EOT
  commit_message      = "Initial commit by Terraform"
  overwrite_on_create = true
  depends_on = [ github_repository_file.repo_readme_file ]
}
