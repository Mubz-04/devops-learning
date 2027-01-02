# AWS web infrastructure with Terraform

## Project overview

I deployed two web servers in the AWS London region with Terraform. For WordPress I built a custom VPC, two public subnets and a route to the internet. For NGINX I used an existing network. Each project has its own Terraform state.

| Project | Infrastructure | Verification |
|---|---|---|
| [WordPress on EC2](assignment-1-wordpress/README.md) | Nine resources, including a custom VPC, two public subnets and one EC2 instance | [The public homepage](assignment-1-wordpress/screenshots/wordpress-ec2.webp) showed the post created by cloud-init and [passed the HTTP check](assignment-1-wordpress/README.md#verification) |
| [NGINX with cloud-init](assignment-2-cloud-init/README.md) | An EC2 instance and an HTTP security group | [Original EC2 deployment](assignment-2-cloud-init/screenshots/nginx-ec2.png) returned HTTP 200 with the NGINX welcome page |

## AWS deployment

On 2 January 2027, both instances passed their EC2 status checks. The first row shows NGINX in `eu-west-2b`. The second shows WordPress in `eu-west-2a`. I checked each application's public page separately.

![EC2 in London showing NGINX running with two checks passed and WordPress running with three checks passed. Only the status, type and availability zone columns are shown.](screenshots/ec2-status-checks.png)

## How the builds work

Terraform reads the cloud-init YAML into EC2 user data. On first boot, Ubuntu installs the packages and starts the services. A separate HTTP check looks for content from the expected application. This caught a problem that an EC2 status check alone could not detect.

```mermaid
flowchart TD
  code["Terraform"] --> vpc["Custom VPC and internet gateway"]
  vpc --> route["Public route table"]
  route --> first["Subnet in eu-west-2a"]
  route --> second["Subnet in eu-west-2b"]
  first --> wp["One EC2 instance running Apache, PHP and MySQL"]
  code --> existing["Existing public subnet"]
  existing --> nginx["One EC2 instance running NGINX"]
```

The second WordPress subnet is available for expansion. The site has one server and keeps its data on that server. Each web security group permits inbound TCP port 80 from the configured IPv4 range.

## Run the checks

From the repository root in a Linux x86-64 GitHub Codespace, run these commands.

```bash
cd terraform
bash check.sh
export PATH="$HOME/.local/bin:$PATH"
```

The script installs missing Terraform and AWS CLI tools in your home directory, verifies the downloads, then runs formatting checks, initialisation, validation and mock provider tests. These checks require internet access for downloads and use no AWS credentials.

## Check an existing deployment

Use an authenticated shell for the correct AWS account. In AWS CloudShell, the following commands work from this folder using the AWS CLI already on the machine.

```bash
bash verify.sh nginx eu-west-2
bash verify.sh wordpress eu-west-2
```

Each command looks up the instance by its Name tag, reads the current public IPv4 address and verifies the HTTP response. It stops if the instance is missing, stopped or ambiguous. It needs no local state and makes no changes to AWS.

## Deploy a new environment

First check the account and region with `bash check-aws.sh eu-west-2`. If any matching resources already exist, follow the [state recovery guide](RECOVERY.md) before applying. A new copy of the source code has no knowledge of previous deployments.

To review the WordPress configuration, start in this folder. For NGINX, change the first command to `cd assignment-2-cloud-init`.

```bash
cd assignment-1-wordpress
terraform init -lockfile=readonly
terraform validate
terraform plan -out=tfplan
terraform show tfplan
```

Check every planned change. A fresh WordPress build adds nine resources. A fresh NGINX build adds two. EC2, storage and public IPv4 addresses can incur charges. Applying the saved plan runs immediately.

```bash
terraform apply tfplan
terraform output -raw website_url
bash ../verify.sh
```

Allow several minutes for cloud-init. Open the current URL over HTTP. Use the public homepage for demonstrations and avoid sending passwords over HTTP. To restrict access, set `http_cidr` to a trusted IPv4 range before planning.

## Cleanup

Keep each project's state private and back it up before closing a temporary workspace. For a disposable deployment, run `terraform plan -destroy` in the correct project folder. Check the resource IDs before running `terraform destroy` and reviewing its confirmation prompt. Removing the WordPress instance deletes its local database and uploads.

## Documentation

- [Terraform input variables](https://developer.hashicorp.com/terraform/language/values/variables) and [output values](https://developer.hashicorp.com/terraform/language/values/outputs)
- [Testing with mock providers](https://developer.hashicorp.com/terraform/language/tests/mocking)
- [Cloud-init modules](https://cloudinit.readthedocs.io/en/latest/reference/modules.html)
