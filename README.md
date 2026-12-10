# EC2-Terraform-Test (Ephemeral AWS Infrastructure with Terraform & GitHub Actions)

A small Infrastructure-as-Code (IaC) project that spins up a temporary AWS EC2 instance (t4g.micro) in eu-north-1 (Stockholm), runs a test step, and automatically tears everything down afterward.

## Purpose

I built this to practice provisioning and destroying cloud test environments automatically via CI/CD—keeping cloud costs near zero and avoiding hardcoded AWS credentials in a public repository.

## Key Technical Choices

• Keyless AWS Authentication (OIDC): GitHub Actions authenticates to AWS STS using short-lived OIDC tokens scoped to this specific repository, so no static AWS access keys are stored.

• Cost Control: Uses a Graviton2 (t4g.micro) instance in Standard credit mode (to avoid CPU burst surcharges) and runs terraform destroy inside an if: always() step so resources are deleted even if a test fails.

• Region: Deployed in eu-north-1 (Stockholm).

## Repository Files

• main.tf — Terraform configuration that dynamically queries the latest canonical Ubuntu 24.04 Arm64 AMI and provisions a tagged t4g.micro instance in eu-north-1.

• .github/workflows/ephemeral-ec2.yml — Main CI/CD workflow that spins up the EC2 environment, runs validation, and tears it down automatically.

• .github/workflows/Test-connection.yml — Diagnostic workflow used to inspect OIDC JWT claims (iss, aud, sub) and verify keyless AWS STS authentication.

## Security & AWS Setup Implemented

To keep this repository safe to host publicly while connecting to a live AWS account, the following security controls were configured:
1. AWS IAM OIDC Identity Provider:
	• Provider URL: https://token.actions.githubusercontent.com
	• Audience: sts.amazonaws.com
2. Scoped IAM Trust Policy: Restricted sts:AssumeRoleWithWebIdentity to this repository's immutable GitHub subject claim (repo:<owner>@<owner_id>/<repo>@<repo_id>:*) so forks or renamed repositories cannot assume the role. 
3. Encrypted Repository Secrets:
	• Stored the target IAM Role ARN in GitHub Actions Secrets (AWS_ROLE_ARN) so account identifiers remain masked in public workflow logs.

## How to Run

1. Fork or clone this repository and configure an AWS IAM OIDC provider + role trusting your repository's immutable subject claim.
2. Add your IAM Role ARN as a repository secret named AWS_ROLE_ARN under Settings → Secrets and variables → Actions.
3. Navigate to the Actions tab, select Ephemeral EC2 Spin-Up & Teardown, and click Run workflow.
