terraform {
  required_version = "1.17.3"
  backend "remote" {
    hostname     = "app.terraform.io"
    organization = "Voqs"
    workspaces {
      name = "Platform-Management"
    }
  }
  required_providers {
    tfe = {
      version = "~> 0.84.0"
    }
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }
}

provider "tfe" {
  organization = "Voqs"
  token = var.tfe_token
}

provider "github" {
  #owner = "integrations"
  token = var.repo_token
}
