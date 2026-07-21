# Terraform Web Server Project — CloudNova Ltd.

Provision an AWS EC2 development server using Terraform, built with reusable variables, a local module, and clean CLI workflow. This project was built to fulfill a practical assignment testing Terraform variables, outputs, local modules, and CLI usage.

-----

## Table of Contents

1. [Project Overview](#project-overview)
1. [Architecture & Concepts](#architecture--concepts)
1. [Project Structure](#project-structure)
1. [Prerequisites](#prerequisites)
1. [File-by-File Explanation](#file-by-file-explanation)
1. [Setup & Configuration](#setup--configuration)
1. [Terraform CLI Workflow](#terraform-cli-workflow)
1. [Outputs Explained](#outputs-explained)
1. [Tags Explained](#tags-explained)
1. [How Everything Connects](#how-everything-connects)
1. [GitHub Setup](#github-setup)
1. [Common Issues & Troubleshooting](#common-issues--troubleshooting)
1. [Cleaning Up](#cleaning-up)
1. [Deliverables Checklist](#deliverables-checklist)

-----

## Project Overview

**Scenario:** CloudNova Ltd. needs a development server on AWS. Instead of writing everything into one giant file, the infrastructure is built as **reusable Terraform modules**, so the same code can spin up future servers just by changing input values.

**What this project does:**

- Declares configurable variables (region, instance type, AMI, key pair, etc.)
- Passes those variables into a **local module** that builds one EC2 instance
- Tags the instance with `Name`, `Environment`, and `Owner`
- Outputs the instance ID, public IP, public DNS, and availability zone after deployment

**What this project is testing/demonstrating:**

- Terraform variables
- Terraform outputs
- Terraform modules (local, not from the public registry)
- Terraform CLI commands
- Clean project organization and GitHub hygiene

-----

## Architecture & Concepts

If you’re new to Terraform, here are the core ideas used throughout this project:

|Concept     |What it means here                                                                                            |
|------------|--------------------------------------------------------------------------------------------------------------|
|**Provider**|The plugin that lets Terraform talk to AWS specifically (as opposed to Azure, GCP, etc.)                      |
|**Resource**|An actual piece of infrastructure Terraform creates — here, one EC2 instance                                  |
|**Variable**|An input/parameter — a placeholder value declared once, filled in elsewhere                                   |
|**Output**  |A value Terraform prints out after building things, so you can see results without opening the AWS Console    |
|**Module**  |A self-contained, reusable folder of Terraform code — like a function you can call with different inputs      |
|**State**   |Terraform’s internal record of what it has built and its current configuration (stored in `terraform.tfstate`)|

**Why split code into a root project + a module?**
The root project (`terraform-webserver/`) contains project-specific values. The module (`modules/ec2/`) contains the generic, reusable “how to build an EC2 instance” logic. This means the actual server-building code never needs to change — only the input values do. Tomorrow, launching a second server (e.g., a staging server) means calling the same module again with different values, not rewriting logic.

-----

## Project Structure

```
terraform-webserver/
│
├── main.tf              # Calls the ec2 module with input values
├── variables.tf         # Declares root-level variables
├── outputs.tf           # Displays results after deployment
├── terraform.tfvars     # Actual values for the variables
├── provider.tf           # AWS provider + Terraform version config
├── .gitignore            # Files/folders excluded from Git
├── README.md             # This file
│
└── modules/
      └── ec2/
            ├── main.tf       # Creates the actual EC2 instance
            ├── variables.tf  # Declares the module's own inputs
            └── outputs.tf    # Exposes instance details back to root
```

-----

## Prerequisites

Before running this project, make sure you have:

- **Terraform** installed (version `>= 1.5.0`) — [Install guide](https://developer.hashicorp.com/terraform/install)
- **AWS CLI** installed and configured with valid credentials:
  
  ```bash
  aws configure
  ```
  
  This requires an AWS Access Key ID, Secret Access Key, and default region.
- An **existing EC2 key pair** in your target AWS region (create one in the AWS Console under EC2 → Key Pairs, or via CLI)
- A valid **AMI ID** for your chosen region (AMI IDs are region-specific — an AMI valid in `us-east-1` will not work in `eu-west-1`)
- An AWS account with sufficient permissions to create EC2 instances

-----

## File-by-File Explanation

### `provider.tf`

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
```

- The `terraform {}` block pins the Terraform CLI version and the AWS provider (plugin) version, so the project behaves consistently across machines.
- The `provider "aws" {}` block tells Terraform which cloud to talk to and which region to operate in — pulled from the `aws_region` variable.

### `variables.tf` (root)

Declares every configurable input the root project accepts:

|Variable       |Type  |Purpose                                |
|---------------|------|---------------------------------------|
|`aws_region`   |string|Which AWS region to deploy into        |
|`instance_name`|string|The `Name` tag for the EC2 instance    |
|`instance_type`|string|The EC2 instance size (e.g. `t2.micro`)|
|`ami_id`       |string|Which OS image (AMI) to launch         |
|`key_name`     |string|Which SSH key pair to attach           |
|`environment`  |string|Environment label (e.g. `Development`) |

None of these have hardcoded values here — they’re just declarations of *what exists* and *what type it must be*. Actual values live in `terraform.tfvars`.

### `terraform.tfvars`

```hcl
aws_region    = "us-east-1"
instance_name = "Dev-Web-Server"
instance_type = "t2.micro"
ami_id        = "ami-xxxxxxxxxxxxxxxxx"
key_name      = "your-key-pair-name"
environment   = "Development"
```

This is the only file you typically need to edit for day-to-day use. Terraform automatically loads any file named `terraform.tfvars` without needing to be told to.

**You must replace:**

- `ami_id` with a valid, current AMI ID for your chosen region
- `key_name` with the name of your actual EC2 key pair

### `main.tf` (root)

```hcl
module "ec2" {
  source = "./modules/ec2"

  ami_id        = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name
  instance_name = var.instance_name
  environment   = var.environment
}
```

This calls the local module living at `./modules/ec2` and passes each variable into it — similar to calling a function with named arguments. All actual resource-creation logic lives inside the module, not here.

### `outputs.tf` (root)

```hcl
output "instance_id" {
  value = module.ec2.instance_id
}
```

Pulls values that the module has already exposed (via the module’s own `outputs.tf`) and surfaces them at the root level, so they print to your terminal after `terraform apply` or `terraform output`.

### `modules/ec2/variables.tf`

Declares the module’s own inputs — separate from the root project’s variables. This is what makes the module portable: it doesn’t know or care who’s calling it, only that it receives these specific named inputs (`ami_id`, `instance_type`, `key_name`, `instance_name`, `environment`, and an optional `owner` with a default value of `"YourName"`).

### `modules/ec2/main.tf`

```hcl
resource "aws_instance" "web_server" {
  ami           = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name

  tags = {
    Name        = var.instance_name
    Environment = var.environment
    Owner       = var.owner
  }
}
```

This is the only file in the entire project that actually creates infrastructure. It defines one `aws_instance` resource, configures its AMI/type/key pair, and attaches tags.

### `modules/ec2/outputs.tf`

Exposes attributes of the created instance (its ID, public IP, public DNS, availability zone) so the root module can read and display them. This is a two-step relay:

```
AWS assigns real values → module output.tf exposes them → root output.tf displays them
```

### `.gitignore`

Excludes Terraform-generated files that shouldn’t be pushed to GitHub:

- `.terraform/` — downloaded provider plugins (large, regenerable via `terraform init`)
- `*.tfstate` / `*.tfstate.backup` — Terraform’s state files, which can contain sensitive resource details and cause conflicts if shared carelessly via Git

-----

## Setup & Configuration

1. **Clone or download this project** into a folder named `terraform-webserver`.
1. **Edit `terraform.tfvars`** with your actual values:
- Set `aws_region` to your preferred AWS region
- Set `ami_id` to a valid AMI for that region
- Set `key_name` to your existing EC2 key pair name
- Adjust `instance_name`, `instance_type`, and `environment` as needed
1. **Confirm AWS CLI is configured**:
   
   ```bash
   aws sts get-caller-identity
   ```
   
   This should return your AWS account details if credentials are set up correctly.

-----

## Terraform CLI Workflow

Run these commands in order from the root `terraform-webserver/` folder:

### 1. `terraform fmt`

```bash
terraform fmt
```

Automatically reformats your `.tf` files for consistent style (spacing, alignment). Doesn’t touch AWS at all.

### 2. `terraform init`

```bash
terraform init
```

Initializes the project: downloads the AWS provider plugin and sets up the `.terraform/` working directory. Run this once at the start, and again any time you add a new provider or module source.

### 3. `terraform validate`

```bash
terraform validate
```

Checks your configuration for syntax errors and internal consistency — without contacting AWS or creating anything.

### 4. `terraform plan`

```bash
terraform plan
```

Shows a preview of exactly what Terraform *would* create, change, or destroy, without actually doing it. Always review this before applying.

### 5. `terraform apply`

```bash
terraform apply
```

Executes the plan and actually creates the EC2 instance on AWS. Terraform will show the plan again and ask for confirmation (type `yes`) unless you pass `-auto-approve`.

### 6. `terraform output`

```bash
terraform output
```

Displays the output values defined in `outputs.tf` — instance ID, public IP, public DNS, and availability zone.

### 7. `terraform show`

```bash
terraform show
```

Displays a detailed, human-readable view of everything currently tracked in the state file.

### 8. `terraform state list`

```bash
terraform state list
```

Lists just the names/addresses of every resource Terraform is currently tracking (e.g. `module.ec2.aws_instance.web_server`).

### 9. `terraform destroy`

```bash
terraform destroy
```

Deletes every resource this project created. Terraform will show what it’s about to destroy and ask for confirmation.

-----

## Outputs Explained

After a successful `terraform apply`, these four values are displayed:

|Output             |Description                                                   |Where it comes from                                         |
|-------------------|--------------------------------------------------------------|------------------------------------------------------------|
|`instance_id`      |Unique AWS identifier for the EC2 instance                    |Assigned automatically by AWS on creation                   |
|`public_ip`        |Public IPv4 address of the instance                           |Assigned automatically if the instance is in a public subnet|
|`public_dns`       |Public DNS hostname of the instance                           |Auto-generated by AWS based on the public IP                |
|`availability_zone`|The specific AWS AZ (e.g. `us-east-1a`) the instance landed in|Determined by AWS during launch                             |

-----

## Tags Explained

Every EC2 instance created by this project is tagged with:

|Tag          |Example Value   |Purpose                                                                 |
|-------------|----------------|------------------------------------------------------------------------|
|`Name`       |`Dev-Web-Server`|Human-readable name shown in the AWS Console                            |
|`Environment`|`Development`   |Identifies which environment this resource belongs to (dev/staging/prod)|
|`Owner`      |`YourName`      |Identifies who is responsible for the resource                          |

Tags make it far easier to find, filter, and manage resources in AWS once you have more than one or two running.

-----

## How Everything Connects

```
terraform.tfvars
      │  (fills in actual values)
      ▼
root variables.tf
      │  (declares what values are expected)
      ▼
root main.tf  ──calls──▶  modules/ec2 (passing values in)
                              │
                              ▼
                    modules/ec2/variables.tf
                              │  (receives values)
                              ▼
                    modules/ec2/main.tf
                              │  (creates the aws_instance resource)
                              ▼
                    modules/ec2/outputs.tf
                              │  (exposes instance details)
                              ▼
root outputs.tf  ◀── (reads module outputs, displays them)
```

-----

## GitHub Setup

Create a repository named **`terraform-webserver-project`** and push this code:

```bash
git init
git add .
git commit -m "Initial commit: Terraform EC2 web server project"
git branch -M main
git remote add origin https://github.com/<your-username>/terraform-webserver-project.git
git push -u origin main
```

The included `.gitignore` ensures `.terraform/`, `terraform.tfstate`, and `terraform.tfstate.backup` are never pushed — these are either regenerable or potentially sensitive, and should not live in version control.

-----

## Common Issues & Troubleshooting

|Problem                                    |Likely Cause                                                         |Fix                                                                 |
|-------------------------------------------|---------------------------------------------------------------------|--------------------------------------------------------------------|
|`Error: No valid credential sources found` |AWS CLI not configured                                               |Run `aws configure` and re-enter your credentials                   |
|`terraform init` fails to download provider|No internet access, or a firewall/proxy blocking HashiCorp’s registry|Check your network connection and proxy settings                    |
|Changes in `.tf` files aren’t reflected    |Forgot to run `terraform plan`/`apply` after editing                 |Re-run `terraform plan` to preview, then `terraform apply`          |


-----

## Cleaning Up

To avoid ongoing AWS charges, destroy the resources once you’re done:

```bash
terraform destroy
```

Confirm with `yes` when prompted. This permanently deletes the EC2 instance created by this project.

-----

## Deliverables Checklist

- [ ] GitHub repository link (`terraform-webserver-project`)
- [ ] Screenshot of successful `terraform apply`
- [ ] Screenshot of the EC2 instance visible in the AWS Console
- [ ] Screenshot of `terraform output`
- [ ] Screenshot of `terraform destroy`
