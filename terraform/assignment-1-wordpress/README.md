# WordPress on AWS with Terraform

## Project overview

I defined a custom network and one Ubuntu EC2 instance for WordPress. The [network configuration](vpc.tf) controls how requests reach the server. The [instance configuration](main.tf) supplies the security group and first-boot instructions.

## Network design

| Resource | Configuration |
|---|---|
| VPC | `10.0.0.0/16` in London |
| First public subnet | `10.0.1.0/24` in `eu-west-2a`, hosting the EC2 instance |
| Second public subnet | `10.0.2.0/24` in `eu-west-2b` |
| Internet gateway and route table | Default IPv4 route through the gateway, with one association per subnet |
| Web security group | Inbound TCP port 80. MySQL stays local to the instance |
| EC2 | Ubuntu 24.04, `t3.micro` by default, 12 GiB encrypted root volume |

The instance depends on the first subnet's route table association. That gives cloud-init a route to the internet when it downloads packages.

## How the application starts

1. [Cloud-init](cloud-init.yaml) installs Apache, PHP, MySQL and the required PHP extensions.
2. A setup script reads the public IP using IMDSv2, downloads WordPress and verifies the WP-CLI download.
3. The script generates credentials on the instance, creates a dedicated MySQL database and user, and writes the WordPress configuration.
4. WP-CLI completes installation before Apache enables the WordPress site. The script checks the Apache configuration and requests the homepage.
5. After a stop and start, a boot script updates the WordPress URLs if the public IP changes.

## Verification

I corrected the Terraform reference connecting the security group to the VPC and validated the original configuration.

![Original Terraform validation result](screenshots/terraform-validate.png)

The screenshot below shows the WordPress homepage from a local integration test with Apache, PHP and MySQL.

![Local WordPress test showing the How this site works post](screenshots/local-preview.png)

## Run and check

Follow the [deployment guide](../README.md). A fresh plan should show nine resources to add. The [mock test](tests/lab.tftest.hcl) checks subnet placement, instance settings and the web security group without deploying anything.

The [inputs](variables.tf) control the region, instance type, optional AMI, HTTP source and optional existing Systems Manager profile. The [outputs](outputs.tf) provide the instance ID, public IP, website URL and AMI ID.

After applying, run `bash ../verify.sh` from this folder. The check expects HTTP 200 and WordPress-specific content. Open the returned URL to verify the **How this site works** post. An Apache default page means the application is still starting or setup failed.

## Operational notes

- The public homepage needs no sign-in. Use HTTPS or a secure tunnel before entering administrator credentials.
- If an authorised Systems Manager profile is attached, check `cloud-init status --long`, `/var/log/cloud-init-output.log` and `apache2ctl configtest` when troubleshooting. Keep logs and credentials private.
- WordPress stores uploads and its database on the instance. Back them up before replacing it or destroying the project.
