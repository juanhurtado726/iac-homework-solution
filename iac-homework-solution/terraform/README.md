# IaC Homework - Terraform Cloud + AWS EC2

This repository deploys a public web server in AWS using Terraform modules and Terraform Cloud/HCP Terraform.

## What it creates

- VPC
- Internet Gateway
- Public subnet
- Public route table and route table association
- Security group allowing HTTP on TCP/80
- EC2 instance with Nginx and a simple HTML page

## Dynamic/idempotent design

All resource names and tags are derived from variables. The most important variable is `stack_id`.

- To update the same deployment, keep the same Terraform Cloud workspace and same `stack_id`.
- To create another copy without overwriting the previous one, create a NEW Terraform Cloud workspace using the same repository and set a different `stack_id`.

## Required Terraform Cloud variables

Set these variables in the workspace:

| Type | Key | Example | Sensitive |
|---|---|---:|---|
| Terraform | `owner_name` | `Tu Nombre` | No |
| Terraform | `stack_id` | `student01` | No |
| Terraform | `aws_region` | `us-east-1` | No |
| Terraform | `allowed_http_cidr` | `0.0.0.0/0` | No |
| Environment | `AWS_ACCESS_KEY_ID` | AWS access key | Yes |
| Environment | `AWS_SECRET_ACCESS_KEY` | AWS secret key | Yes |

You may add optional Terraform variables such as `instance_type`, `vpc_cidr`, `public_subnet_cidr`, `allowed_ssh_cidr`, and `key_name`.

## Local validation commands

```bash
terraform init
terraform fmt -recursive
terraform validate
```

## Expected output

After apply, Terraform Cloud shows the outputs:

- `web_url`
- `public_ip`
- `instance_id`
- `vpc_id`
- `public_subnet_id`

Open `web_url` in a browser to verify the page.
