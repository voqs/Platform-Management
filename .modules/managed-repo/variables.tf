// Terraform Cloud
variable "tfe_organization" {
  description = "Terraform Cloud organisation"
  type = string
}

variable "tfe_cloud_backend_token" {
  description = "API key for the Terraform Cloud Backend"
  type = string
}


// GitHub
variable "repo_name" {
  type = string
  description = "Name for the GitHub repository"
}

variable "repo_description" {
  type = string
  description = "Description for the GitHub repository"
  default = ""
}

variable "repo_visibility" {
  type = string
  description = "If the repository is public/private"
  validation {
    condition     = contains(["public", "private"], var.repo_visibility)
    error_message = "Must be either public or private"
  }
}

variable "code_owner" {
  type = string
  description = "Name of the GitHub user that will own the code"
}