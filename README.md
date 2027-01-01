![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)


# Platform Automation
GitHub repositories built and managed via Terraform


```mermaid
flowchart LR
    A[Platform-Management] -->|Manages its own<br/>rules, environments,<br/>permissions, etc.| A
    A -->|Manages its own backend| B[Terraform Cloud<br/>own workspace]
    A -->|Creates workspace + token<br/>for the managed repo| C[Terraform Cloud<br/>managed workspace]
    A -->|Creates repo + injects secret<br/>+ applies settings| D[Managed Repo]
    D -->|Uses the workspace<br/>created for it| C
    D -->|Ready-to-use backend<br/>No extra config needed| E[Used as Terraform<br/>or anything else]
```


## Resources under managment
- Terraform Cloud workspace creation
- Terraform Cloud rulesets
- Workspace authentication
- Initial repo creation
- PR rulesets
- Secrets
- Code owners
- Runners
- Branch protections
- Environments


## Maintainers
[@voqs](https://github.com/voqs)
