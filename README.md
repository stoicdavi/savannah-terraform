# Terraform AWS Lab: Public Web Server on a Custom VPC

This project uses **Terraform** to provision a small, self-contained web hosting environment on **AWS**. It builds a custom VPC with a public subnet from scratch, launches an EC2 instance into it and bootstraps **Nginx** with a user-data script, so the instance serves a web page as soon as it boots.

No resources are created manually in the AWS console. Everything is defined as code, version controlled with Git and reproducible with a single `terraform apply`.

---

## Table of Contents

1. [Architecture](#architecture)
2. [Project Structure](#project-structure)
3. [Prerequisites](#prerequisites)
4. [How to Deploy](#how-to-deploy)
5. [Verifying the Deployment](#verifying-the-deployment)
6. [Development Approach: Why Incremental?](#development-approach-why-incremental)
7. [How the Project Was Built (Step by Step)](#how-the-project-was-built-step-by-step)
8. [Challenges Faced and How They Were Solved](#challenges-faced-and-how-they-were-solved)
9. [Security Considerations](#security-considerations)
10. [Cleaning Up](#cleaning-up)
11. [Possible Improvements](#possible-improvements)

---

## Architecture

```text
                         Internet
                            │
                  ┌─────────▼─────────┐
                  │  Internet Gateway │
                  └─────────┬─────────┘
┌───────────────────────────┼──────────────────────────────┐
│ VPC  10.0.0.0/16          │                              │
│                 ┌─────────▼─────────┐                    │
│                 │ Public Route Table│  0.0.0.0/0 → IGW   │
│                 └─────────┬─────────┘                    │
│  ┌────────────────────────┼───────────────────────────┐  │
│  │ Public Subnet 10.0.1.0/24 (first available AZ)     │  │
│  │                        │                           │  │
│  │   ┌────────────────────▼───────────────────────┐   │  │
│  │   │ Security Group                             │   │  │
│  │   │  in : 22/tcp  from trusted IP only (SSH)   │   │  │
│  │   │  in : 80/tcp  from anywhere      (HTTP)    │   │  │
│  │   │  out: all traffic                          │   │  │
│  │   │   ┌────────────────────────────────────┐   │   │  │
│  │   │   │ EC2 (Amazon Linux 2, t3.micro)     │   │   │  │
│  │   │   │  Nginx installed via user data     │   │   │  │
│  │   │   │  Encrypted gp3 root volume, IMDSv2 │   │   │  │
│  │   │   └────────────────────────────────────┘   │   │  │
│  │   └────────────────────────────────────────────┘   │  │
│  └────────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────────┘
```

| Resource | Purpose |
|---|---|
| `aws_vpc` | Isolated network (`10.0.0.0/16`) with DNS support and hostnames enabled |
| `aws_subnet` | Public subnet (`10.0.1.0/24`) that auto-assigns public IPs |
| `aws_internet_gateway` | Gives the VPC a path to and from the internet |
| `aws_route_table`, `aws_route`, `aws_route_table_association` | Send `0.0.0.0/0` traffic to the internet gateway, which makes the subnet *public* |
| `aws_security_group` and rule resources | Virtual firewall for the instance |
| `aws_key_pair` | Registers a local SSH public key with AWS |
| `aws_instance` | The web server |
| `data.aws_ami` | Looks up the latest Amazon Linux 2 AMI, so no AMI ID is hard-coded |
| `data.aws_availability_zones` | Picks an available AZ, so no AZ name is hard-coded |

All resources are automatically tagged with `Project`, `Environment` and `ManagedBy = Terraform` through the provider's `default_tags`.

---

## Project Structure

```text
.
├── versions.tf        # Required Terraform and AWS provider versions
├── provider.tf        # AWS provider configuration and default tags
├── variables.tf       # Input variables, with defaults and validation
├── terraform.tfvars   # Local values, such as the trusted SSH CIDR (git-ignored)
├── main.tf            # VPC, subnet, internet gateway and routing
├── security_group.tf  # Security group and its ingress and egress rules
├── key_pair.tf        # SSH key pair registration
├── ec2.tf             # AMI lookup and EC2 instance
├── user_data.sh       # Bootstrap script that installs and starts Nginx
├── outputs.tf         # Useful values printed after apply, such as the web URL
├── .terraform.lock.hcl  # Locks provider versions (should be committed)
└── .gitignore         # Excludes state, .terraform/, tfvars and other local files
```

Splitting the configuration by concern, instead of putting everything in one file, makes each piece easier to find and review.

---

## Prerequisites

- An AWS account and an IAM user with permissions for VPC and EC2
- [AWS CLI](https://docs.aws.amazon.com/cli/) configured with a `default` profile (`aws configure`)
- [Terraform](https://developer.hashicorp.com/terraform/install) **>= 1.7.0**
- An SSH key pair on your machine. You can create one with:

  ```bash
  ssh-keygen -t ed25519 -f ~/.ssh/terraform-aws-lab
  ```

---

## How to Deploy

1. **Set your trusted IP for SSH.** Find your public IP (for example with `curl ifconfig.me`) and create `terraform.tfvars`:

   ```hcl
   ssh_allowed_cidr = "<your-public-ip>/32"
   ```

   `ssh_allowed_cidr` has no default on purpose: Terraform refuses to run until you supply it, so SSH can't be opened to the whole internet by accident. A validation block also rejects values that are not valid CIDR blocks.

2. **Initialize, review and apply:**

   ```bash
   terraform init       # Download the AWS provider
   terraform fmt        # Format the code
   terraform validate   # Check syntax and references
   terraform plan       # Preview the changes
   terraform apply      # Create the infrastructure
   ```

3. **Get the URL:**

   ```bash
   terraform output web_application_url
   ```

### Main variables

| Variable | Default | Description |
|---|---|---|
| `aws_region` | `us-east-1` | Region to deploy into |
| `project_name` | `savannah` | Used in resource names and tags |
| `environment` | `dev` | Used in resource names and tags |
| `vpc_cidr` | `10.0.0.0/16` | VPC CIDR block |
| `public_subnet_cidr` | `10.0.1.0/24` | Public subnet CIDR block |
| `ssh_allowed_cidr` | *(required)* | Trusted CIDR allowed to SSH |
| `ssh_key_name` | `terraform-aws-lab-key` | Name of the AWS key pair |
| `public_key_path` | `~/.ssh/terraform-aws-lab.pub` | Local public key file |
| `instance_type` | `t3.micro` | EC2 instance size |
| `instance_name` | `savannah-instance` | EC2 `Name` tag |

---

## Verifying the Deployment

Wait 2–3 minutes after `apply` so the user-data script can finish installing Nginx. Then:

```bash
# Web page
curl "$(terraform output -raw web_application_url)"

# SSH access
ssh -i ~/.ssh/terraform-aws-lab ec2-user@"$(terraform output -raw ec2_instance_public_ip)"

# On the instance: check bootstrap logs and Nginx
sudo tail -n 50 /var/log/cloud-init-output.log
sudo systemctl status nginx --no-pager
```

The expected result is a page titled **"Welcome to My Terraform AWS Lab!"**.

---

## Development Approach: Why Incremental?

I did not write the whole configuration at once and run `apply` at the end. I built the infrastructure **one layer at a time**: add one resource, run `terraform fmt`, `validate`, `plan` and `apply`, confirm the result, and then commit to Git before moving on.

I chose this approach for these reasons:

1. **Errors are easier to isolate.** When only one resource changed, any error had to come from that change. This proved very useful: almost every problem in the [challenges section](#challenges-faced-and-how-they-were-solved) was found and fixed within minutes because the scope was small.
2. **Dependencies are built in order.** AWS networking is layered: a subnet needs a VPC, a route needs an internet gateway, and an instance needs a subnet and a security group. Building in that order meant each new resource could reference something that already existed and had been checked.
3. **Each step is verified.** After every `apply` I could check the resource in the AWS console or through outputs, which confirmed that it really worked.
4. **Git history is clean and easy to roll back.** Each commit is one small, working change, such as *"create a public subnet"* or *"attach an internet gateway"*. If something breaks, it's easy to see what changed and revert it.
5. **It's a better way to learn.** Doing one piece at a time made me understand *why* each resource is needed. For example, a subnet is only "public" once it has a route to an internet gateway.
6. **There's less risk and cost.** A small `plan` is easy to read, so destructive changes are unlikely to slip through unnoticed.

---

## How the Project Was Built (Step by Step)

The order below follows the project's Git history.

| # | Step | What was added |
|---|---|---|
| 1 | **Foundation** | `versions.tf` pins Terraform (`>= 1.7.0`) and the AWS provider (`~> 6.75`) |
| 2 | **Inputs** | `variables.tf` with descriptions, types and sensible defaults |
| 3 | **Provider** | `provider.tf` with the region and `default_tags` (`Project`, `Environment`, `ManagedBy`) |
| 4 | **VPC** | Custom VPC with DNS support and hostnames enabled |
| 5 | **Outputs** | `outputs.tf`, so resource IDs could be checked after every apply |
| 6 | **Hygiene** | Ran `terraform fmt` and added `.gitignore` to keep state files, `.terraform/` and `*.tfvars` out of Git |
| 7 | **Public subnet** | Subnet in the first available AZ with `map_public_ip_on_launch = true` |
| 8 | **Internet gateway** | Attached to the VPC |
| 9 | **Routing** | Route table, a `0.0.0.0/0 → IGW` route, and association with the subnet |
| 10 | **Security group** | Security group in the custom VPC |
| 11 | **Rules** | SSH from a trusted CIDR only (validated variable) and HTTP from anywhere |
| 12 | **Key pair** | Registered a local public key with `aws_key_pair` |
| 13 | **Egress** | Added the missing outbound rule (see [Challenge 6](#challenge-6-the-instance-could-not-download-packages-missing-egress-rule)) |
| 14 | **EC2 and user data** | Instance with an encrypted gp3 volume, IMDSv2 and an Nginx bootstrap script |
| 15 | **Fix** | `user_data_replace_on_change = true` (see [Challenge 7](#challenge-7-updated-user-data-did-not-run)) |

---

## Challenges Faced and How They Were Solved

### Challenge 1: Invalid security group rule resource types

**Error:**

```text
The provider hashicorp/aws does not support resource type "aws_security_group_ingress_rule".
```

**Cause:** I mixed up the names of the older and newer security group rule resources and made typos. I tried `aws_security_group_ingress_rule`, `aws_vpc_security_group_rule` and `aws_vpc_security_group_engress_rule`, and none of them exist.

**Fix:** I used the correct, current resource types: `aws_vpc_security_group_ingress_rule` and `aws_vpc_security_group_egress_rule`. I used them for *all* rules instead of mixing them with the legacy `aws_security_group_rule`, as AWS provider documentation recommends.

**Lesson:** Check resource names against the Terraform Registry documentation. `terraform validate` catches this kind of error before anything is deployed.

---

### Challenge 2: `cidr_blocks` is not supported

**Error:**

```text
An argument named "cidr_blocks" is not expected here.
```

**Cause:** The newer rule resources use different arguments from the legacy ones. Each rule takes **one** CIDR as a string (`cidr_ipv4`) instead of a list (`cidr_blocks`), and uses `ip_protocol` instead of `protocol`. They also have no `type` argument, because the resource type itself says whether it's ingress or egress.

**Fix:**

```hcl
ip_protocol = "tcp"
cidr_ipv4   = var.ssh_allowed_cidr
```

---

### Challenge 3: The AMI data source rejected `name`

**Error:**

```text
Can't configure a value for "name": its value will be decided automatically
based on the result of applying this configuration.
```

**Cause:** In the `aws_ami` data source, `name` is an *output* attribute, not a search argument.

**Fix:** I searched for the AMI with a `filter`, limited it to Amazon-owned images and selected the newest one:

```hcl
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}
```

I also fixed `http_endpoint = enabled` to `http_endpoint = "enabled"`, because string values must be quoted.

---

### Challenge 4: `VPCIdNotSpecified`, no default VPC

**Error:**

```text
api error VPCIdNotSpecified: No default VPC for this user.
GroupName is only supported for EC2-Classic and default VPC.
```

**Cause:** The instance had no `subnet_id`, so AWS tried to launch it into the account's **default VPC**, and this account doesn't have one.

**Fix:** I placed the instance explicitly in the custom public subnet:

```hcl
subnet_id = aws_subnet.public_subnet.id
```

**Lesson:** When you build a custom VPC, every resource has to be pointed at it explicitly.

---

### Challenge 5: The web server was unreachable (`dnf: command not found`)

**Symptom:** `terraform apply` succeeded, but browsing to the public IP failed with *connection refused*.

**Investigation:** *Connection refused* (instead of a timeout) meant traffic was reaching the instance, but nothing was listening on port 80. I connected over SSH and checked `/var/log/cloud-init-output.log`:

```text
/var/lib/cloud/instance/scripts/part-001: line 8: dnf: command not found
Failed to run module scripts-user
```

**Cause:** The user-data script used `dnf`, the package manager for Amazon Linux 2023. The AMI is **Amazon Linux 2**, which uses `yum`, and the script stopped at its first command (`set -e`), so Nginx was never installed.

**Fix:** I updated `user_data.sh` for Amazon Linux 2:

```bash
yum update -y
amazon-linux-extras install -y nginx1
```

**Lesson:** The bootstrap script has to match the operating system chosen by the AMI filter. The cloud-init log is the first place to look when user data fails.

---

### Challenge 6: The instance could not download packages (missing egress rule)

**Cause:** By default, AWS adds an "allow all outbound" rule to new security groups. **When Terraform creates a security group, it removes that default rule.** Since only ingress rules were defined, the instance could not reach the package repositories, so `yum` could not install Nginx.

**Fix:** I added an explicit outbound rule:

```hcl
resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.ssh_sg.id
  description       = "Allow all outbound IPv4 traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
```

SSH and HTTP still worked without this rule because security groups are *stateful*: replies to allowed inbound traffic are always allowed back out. Only connections *started by the instance*, such as downloading packages, were blocked.

---

### Challenge 7: Updated user data did not run

**Symptom:** After fixing the script and applying again, the site was still unreachable. The public IP had changed, but Nginx was still not installed.

**Investigation:** The instance kept the same **private** IP, so it had not been replaced. The boot log showed cloud-init finishing in about 7 seconds without running the script.

**Cause:** With the default `user_data_replace_on_change = false`, Terraform applies a user-data change **in place**: it stops the instance, updates the user data and starts it again. The restart is why the public IP changed. However, **cloud-init only runs user-data scripts on an instance's first boot**, so the new script was ignored.

**Fix:**

1. I replaced the instance once to force a fresh first boot:

   ```bash
   terraform apply -replace='aws_instance.web-server'
   ```

2. I added this to the instance so future script changes always create a new instance:

   ```hcl
   user_data_replace_on_change = true
   ```

After the replacement, the web page loaded successfully.

---

## Security Considerations

- **SSH is restricted** to one trusted CIDR (`/32`) supplied through `terraform.tfvars`. It has no default, and its format is validated.
- **IMDSv2 is enforced** (`http_tokens = "required"`), which protects instance credentials from SSRF-style attacks.
- **The root volume is encrypted**, and it is deleted when the instance is terminated.
- **Secrets and state stay out of Git:** `.gitignore` excludes `*.tfstate`, `*.tfvars`, `.terraform/` and crash logs. State files can contain sensitive data.
- **No hard-coded AMI IDs or AZ names:** data sources look them up, which keeps the configuration portable.
- **Resources are consistently tagged** through `default_tags`, which makes ownership and cost tracking easier.


