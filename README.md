# Project-203: Dockerized Bookstore API on AWS EC2 with Terraform

## What This Solution Does

This project deploys a Python Flask Bookstore API and a MySQL database with Docker Compose on a single Amazon Linux 2 EC2 instance.

## Goal (Explained Simply)

Imagine you have a small app that stores books. You want anyone on the internet to use it, but you do not want to install everything by hand on a server every time.

The goal of this module is to do that setup for you automatically:

- Create one cloud computer (EC2)
- Open web access on port 80
- Install Docker tools on that server
- Pull your project from GitHub
- Start the app and database with Docker Compose
- Give you a public URL to test the API

If you follow this guide in order, you can go from zero to a running API with only Terraform commands.

## Beginner Implementation Guide (Step by Step)

Follow these exact steps in order.

### Step 1: Open the project folder

Run:

```bash
cd /Users/fle/Documents/ondia-aws-devops-azure-14/DevOps/projects/203-dockerization-bookstore-api-on-python-flask-mysql
```

### Step 2: Configure AWS access

Make sure your AWS credentials are already configured on your machine.

Quick check:

```bash
aws sts get-caller-identity
```

If this command returns your account info, you are ready.

### Step 3: Create your variable file

Run:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Now open `terraform.tfvars` and review these values first:

- `aws_region`
- `instance_type`
- `enable_ssh`
- `allowed_ssh_cidrs`
- `repo_url`
- `repo_branch`
- `app_rel_path`

Beginner-safe defaults:

- Keep `enable_ssh = false`
- Keep HTTP open only if this is a training/demo environment

### Step 4: Check formatting and initialize Terraform

Run:

```bash
terraform fmt -recursive
terraform init
```

Expected result: Terraform initialization completes successfully.

### Step 5: Validate configuration

Run:

```bash
terraform validate
```

Expected result: message saying configuration is valid.

### Step 6: Create and review plan (no deployment yet)

Run:

```bash
terraform plan -var-file=terraform.tfvars
```

Expected result: a plan showing resources to be created.

If you are only testing, stop here.

### Step 7: Deploy only when ready

Run:

```bash
terraform apply -var-file=terraform.tfvars
```

Type `yes` only after reading the plan summary.

### Step 8: Test the deployed API

Get the output URL:

```bash
terraform output bookstore_api_url
```

Test it:

```bash
curl "$(terraform output -raw bookstore_api_url)"
curl "$(terraform output -raw bookstore_api_url | sed 's|/books$||')/books"
```

### Step 9: Clean up to avoid costs

When finished, destroy resources:

```bash
terraform destroy -var-file=terraform.tfvars
```

## What This Module Handles For You Automatically

- Finds a suitable Amazon Linux 2 AMI
- Creates security group rules from your variable settings
- Creates the EC2 instance with encrypted root disk
- Runs bootstrap script from `modules/bookstore_ec2/user_data.sh.tftpl`
- Installs Docker and Docker Compose on EC2
- Clones your repository and checks out your branch
- Runs `docker compose up -d --build` in your app path

Infrastructure is managed with Terraform:

- Security Group (HTTP 80, optional SSH 22)
- EC2 instance
- User data bootstrap that installs Docker + Docker Compose, clones repo, and starts services

Application is managed with Docker:

- `bookstore-api.py` Flask API service
- MySQL service
- Docker network and persistent volume from `docker-compose.yml`

## Architecture (Simple View)

![Bookstore API Architecture](203-bookstore-api.png)

### Diagram Walkthrough

- Your local machine is used to develop and test the Flask app with Docker Compose.
- Source code is stored in GitHub and pulled by EC2 during bootstrap.
- Terraform provisions AWS infrastructure (security group + EC2) from your local environment.
- EC2 user data installs Docker, installs Docker Compose, clones the repository, and starts the stack.
- Inside EC2, Docker Compose runs two services: Flask API and MySQL.
- Users access the Flask API through HTTP on port 80 via the EC2 public endpoint.

1. Terraform provisions EC2 and security group.
2. EC2 user data installs Docker and Docker Compose.
3. User data clones this repository and checks out the configured branch.
4. User data runs `docker compose up -d --build` in this project folder.
5. API is available on port 80.

## Repository Layout

```text
203-dockerization-bookstore-api-on-python-flask-mysql/
|- bookstore-api.py
|- Dockerfile
|- docker-compose.yml
|- requirements.txt
|- main.tf
|- variables.tf
|- providers.tf
|- outputs.tf
|- versions.tf
|- terraform.tfvars.example
`- modules/bookstore_ec2/
   |- main.tf
   |- variables.tf
   |- outputs.tf
   `- user_data.sh.tftpl
```

## Prerequisites

- AWS account and valid AWS credentials configured locally
- Terraform >= 1.5
- Docker and Docker Compose (for local testing)
- Git

Optional for SSH access to EC2:

- Existing EC2 key pair in target region

## Quick Start (Local API Test)

From this project directory:

First create a local environment file from the example:

```bash
cp .env.example .env
```

Then edit `.env` if you want different database credentials.

```bash
docker compose up -d --build
```

Check API:

```bash
curl http://localhost/
curl http://localhost/books
```

Stop:

```bash
docker compose down
```

Stop and remove volumes:

```bash
docker compose down -v
```

## REST API Examples

```bash
# Create
curl -X POST http://localhost/books \
  -H "Content-Type: application/json" \
  -d '{"title":"Clean Code", "author":"Robert C. Martin"}'

# Read one
curl http://localhost/books/1

# Update
curl -X PUT http://localhost/books/1 \
  -H "Content-Type: application/json" \
  -d '{"title":"Clean Code", "author":"Robert Martin", "is_sold":1}'

# Delete
curl -X DELETE http://localhost/books/1
```

## Terraform Configuration

Start with example variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Most important values to review in `terraform.tfvars`:

- `aws_region`
- `instance_type`
- `enable_ssh`
- `allowed_ssh_cidrs` (set your public IP/32 if SSH enabled)
- `repo_url`
- `repo_branch`
- `app_rel_path`

Default behavior is safe for demo:

- HTTP open to `0.0.0.0/0`
- SSH disabled
- Uses default VPC/subnet if not explicitly set

## Terraform Workflow (Plan First)

Run from this project directory:

```bash
terraform init
terraform validate
terraform plan -var-file=terraform.tfvars
```

If you only want to test and not deploy, stop here.

## Optional Deployment Commands

Apply (only when ready):

```bash
terraform apply -var-file=terraform.tfvars
```

Destroy:

```bash
terraform destroy -var-file=terraform.tfvars
```

## Expected Outputs

After apply, Terraform outputs:

- `bookstore_api_url`
- `bookstore_instance_public_ip`
- `bookstore_instance_id`

## Developer To-Do Checklist

1. Verify local Docker run works (`docker compose up -d --build`).
2. Copy `terraform.tfvars.example` to `terraform.tfvars`.
3. Set branch/repo/path values to the source you want EC2 to deploy.
4. Decide network mode: default VPC/subnet or explicit `vpc_id` and `subnet_id`.
5. Keep SSH disabled unless needed; if enabled, restrict `allowed_ssh_cidrs`.
6. Run `terraform init`.
7. Run `terraform validate`.
8. Run `terraform plan -var-file=terraform.tfvars` and review carefully.
9. Apply only after plan is approved.
10. Verify API endpoint and test CRUD operations.
11. Destroy infrastructure when finished.

## Troubleshooting

- `Could not resolve vpc_id/subnet_id`:
  - Set `vpc_id` and `subnet_id` explicitly in `terraform.tfvars`.
- API not reachable:
  - Check EC2 security group inbound rule on port 80.
  - Check user data logs on EC2: `/var/log/cloud-init-output.log`.
  - Check containers: `docker ps` and `docker compose logs`.
- Git clone fails in user data:
  - Verify `repo_url`, `repo_branch`, and repository visibility/access.

## Notes

- This project uses Amazon Linux 2 AMI via SSM parameter.
- EC2 root volume is encrypted and configurable (`root_volume_size`).
- Docker Compose plugin version is configurable (`compose_version`).
