terraform {
  required_version = "1.17.3"
  required_providers {
    tfe = {
      version = "~> 0.84.0"
    }
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }
  cloud {
    organization = "Voqs"
    workspaces {
      name = "Platform-Management"
    }
  }
}

provider "tfe" {
  organization = "Voqs"
  token    = var.tfe_token
}

provider "github" {
  owner = var.owner
}
