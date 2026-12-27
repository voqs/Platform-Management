variable "repo_name" {
  description = "Name for the GitHub repository"
}

variable "repo_description" {
  description = "Description for the GitHub repository"
  default = "[Managed By Terraform](https://github.com/voqs/Platform-Management)"
}

variable "repo_visibility" {
  description = "If the repository is public/private"
  default = "Public"
}