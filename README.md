# Terraform Infrastructure Setup and Continuous Integration

This repository contains Terraform configuration files to provision and manage AWS infrastructure for the CSYE 6225 Cloud Infrastructure assignments.  
It also includes a GitHub Actions workflow that automatically validates Terraform code for formatting and syntax before merging into the `main` branch.

---

## Prerequisites

Before using this repository, ensure the following tools are installed:

| Tool                                                             | Version         | Description                                        |
| ---------------------------------------------------------------- | --------------- | -------------------------------------------------- |
| [Terraform](https://developer.hashicorp.com/terraform/downloads) | 1.13.3 or later | Infrastructure-as-Code (IaC) tool                  |
| [AWS CLI](https://aws.amazon.com/cli/)                           | Latest          | Command-line interface for AWS                     |
| [Git](https://git-scm.com/downloads)                             | Latest          | Version control system                             |
| [VS Code](https://code.visualstudio.com/) _(optional)_           | —               | Recommended IDE with HashiCorp Terraform extension |

---

## Local Setup Instructions

### 1. Clone the Repository

bash
git clone https://github.com/<your-username>/tf-aws-infra-fork.git
cd tf-aws-infra-fork

### 1. Clone the Repository

If you are using multiple AWS accounts (for example, dev and demo), configure named profiles:
aws configure --profile dev
aws configure --profile demo
Provide the following for each profile:
AWS Access Key ID
AWS Secret Access Key
Default region (for example, us-east-1)
Default output format (optional, such as json)
Verify the configuration:
aws sts get-caller-identity --profile dev

### 3. Initialize Terraform

Run the following inside your Terraform project directory:
terraform init
This command downloads the required provider plugins and initializes your working directory.

### 4. Validate Terraform Configuration

Check that your configuration is syntactically valid and internally consistent:
terraform validate

### 5. Format Terraform Files

Ensure all .tf files follow the Terraform standard style:
terraform fmt -recursive

### 6. Generate an Execution Plan

Preview what Terraform will create or change before applying:
terraform plan -out=tfplan

### 7. Apply the Plan to AWS

Deploy your infrastructure:
terraform apply tfplan
Important: This command creates resources in AWS. Verify the correct profile and region before running it.

### 8. Destroy the Infrastructure

When you no longer need the resources, destroy them to avoid unnecessary costs:
terraform destroy
GitHub Actions: Terraform Continuous Integration
The repository includes a GitHub Actions workflow to automatically validate Terraform code on pull requests.
Workflow File
.github/workflows/terraform-ci.yml
Purpose
This workflow ensures that Terraform code is properly formatted and syntactically correct before merging into the main branch.
Trigger
The workflow runs automatically on every pull request targeting the main branch:
on:
pull_request:
branches: ["main"]
