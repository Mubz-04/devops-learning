# WordPress on AWS with Terraform

## Project overview

I deployed WordPress on an Ubuntu EC2 instance in AWS London using Terraform from GitHub Codespaces. The [network configuration](vpc.tf) connects the public subnet to the internet. The [instance configuration](main.tf) attaches the security group and passes the installation instructions to cloud-init.

The public homepage showed **How this site works**, the post that WP-CLI sets up on first boot. I captured this screenshot from the EC2 deployment on 2 January 2027.

![WordPress with Terraform homepage on EC2 showing the How this site works post about Apache, PHP and MySQL](screenshots/wordpress-ec2.webp)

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

On 2 January 2027, the [WordPress instance in London](../screenshots/ec2-status-checks.png) passed all three EC2 status checks. I ran [the verification script](../verify.sh) from Codespaces against its public address. The homepage returned **HTTP 200** and the HTML referenced WordPress assets.

![Codespaces running the WordPress check in eu-west-2. The script found HTTP 200 and the expected page. The temporary IP is hidden.](screenshots/wordpress-http.png)

The script reads the instance ID from Terraform, looks up its current public IP in AWS and checks for `wp-content/` or `wp-includes/` in the response. This catches a common setup problem where Apache returns HTTP 200 while still serving its default page.

### Earlier checks

I corrected the security group's VPC reference and [validated the Terraform configuration](screenshots/terraform-validate.png). I also [tested WordPress locally](screenshots/local-preview.png) with Apache, PHP and MySQL before checking the AWS deployment.

## Run and check

Follow the [deployment guide](../README.md). A fresh plan should show nine resources to add. The [mock test](tests/lab.tftest.hcl) checks subnet placement, instance settings and the web security group without deploying anything.

The [inputs](variables.tf) control the region, instance type, optional AMI, HTTP source and optional existing Systems Manager profile. The [outputs](outputs.tf) provide the instance ID, public IP, website URL and AMI ID.

After applying, run `bash ../verify.sh` from this folder. The check expects HTTP 200 and WordPress-specific content. Open the returned URL to verify the **How this site works** post. An Apache default page means the application is still starting or setup failed.

## Operational notes

- The public homepage needs no sign-in. Use HTTPS or a secure tunnel before entering administrator credentials.
- If an authorised Systems Manager profile is attached, check `cloud-init status --long`, `/var/log/cloud-init-output.log` and `apache2ctl configtest` when troubleshooting. Keep logs and credentials private.
- WordPress stores uploads and its database on the instance. Back them up before replacing it or destroying the project.
