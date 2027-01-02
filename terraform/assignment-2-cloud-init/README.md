# NGINX on AWS EC2 with Terraform and cloud-init

## Project overview

I deployed an Ubuntu EC2 instance and an HTTP security group in London. I passed [cloud-init.yaml](cloud-init.yaml) to EC2 through the `user_data` argument in [main.tf](main.tf), so the server installed NGINX on first boot.

## What I built

| Component | Details |
|---|---|
| Network | Existing public subnet in the default VPC or a subnet selected with `subnet_id` |
| Inbound access | TCP port 80 from `http_cidr` |
| Boot process | Install NGINX, validate its configuration, start the service and check the local homepage |
| [Inputs](variables.tf) | Region, instance type, image ID, HTTP source and optional subnet ID |
| [Outputs](outputs.tf) | Instance ID, public IPv4 address, website URL and selected AMI ID |

The original deployment used a `t2.micro`. The current configuration defaults to a `t3.micro` and selects an Ubuntu 24.04 image from Canonical. Set `image_id` to pin an AMI.

## Troubleshooting the first deployment

The EC2 status checks passed, but the browser refused the HTTP connection. The security group already allowed TCP port 80. I found a spelling error in the cloud-init package list, corrected it to `nginx` and confirmed the welcome page in my browser.

I then added an output for the public IP. Reviewing the plan showed an unexpected user data change. After checking the YAML against the earlier version, I confirmed the remaining plan only added the output.

## Result

On 2 January 2027, the [NGINX instance in London](../screenshots/ec2-status-checks.png) passed both EC2 status checks. Its public page returned **HTTP 200** and displayed the NGINX welcome message. The screenshot below shows the original browser check with the address and unrelated tabs removed.

![NGINX welcome page served from the original EC2 instance](screenshots/nginx-ec2.png)

## Repeat the checks

Follow the [setup guide](../README.md) first. From this folder, `terraform test` runs the [mock plan](tests/lab.tftest.hcl). It checks the instance inputs, public IP setting and HTTP rule.

To check the running site without a local state file, use `bash ../verify.sh nginx eu-west-2` in an authenticated shell. The script reads the current address from AWS before making the HTTP request.
