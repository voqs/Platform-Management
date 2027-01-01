// Terraform Cloud
data "tfe_workspace" "platform-management" {
  name         = "Platform-Management"
  organization = "Voqs"
}

resource "tfe_workspace_settings" "platform-management-settings" {
  workspace_id   = data.tfe_workspace.platform-management.id
  description    = "Terraform backend for GitHub repo Platform-Management"
  execution_mode = "local"
  tags = {
    Location = "GitHub"
    Repository = "Platform-Management"
    Terraform_Managed = "False"
  }
}


// GitHub
data "github_user" "current" {
  username = "voqs"
}

data "github_repository" "platform_management" {
  name = "Platform-Management"
}

resource "github_branch_default" "main" {
  repository = data.github_repository.platform_management.name
  branch     = "main"
}

resource "github_repository_ruleset" "main_ruleset" {
  name        = "Main-Protection"
  repository  = data.github_repository.platform_management.name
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
}

resource "github_repository_environment" "production" {
  repository          = data.github_repository.platform_management.name
  environment         = "Production"
  can_admins_bypass   = false
  prevent_self_review = false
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

resource "github_actions_repository_permissions" "perms" {
  repository           = data.github_repository.platform_management.name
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
  repository                       = data.github_repository.platform_management.name
  default_workflow_permissions     = "read"
  can_approve_pull_request_reviews = false
}

resource "github_repository_vulnerability_alerts" "repo_alerts" {
  repository = data.github_repository.platform_management.name
  enabled    = true
}