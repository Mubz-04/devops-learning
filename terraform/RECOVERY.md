# Working with existing AWS resources

Terraform state maps resource addresses to real AWS objects. Cloning this repository only restores the source code. If a project already exists, avoid applying a fresh configuration against empty state.

## Find the correct environment

1. Run `bash check-aws.sh eu-west-2` in this folder. Confirm the AWS account, region, instance names, IDs, VPCs and security groups. Keep the output private.
2. Use `bash verify.sh nginx eu-west-2` or `bash verify.sh wordpress eu-west-2` to check a site without changing infrastructure.
3. Look for the original backend or a private backup of the matching state. Each project has a separate state file. Keep a backup before making changes.

## When the state is available

Reconnect the original backend or restore the verified state to the correct project folder. Avoid overwriting newer files. Then review the following commands one at a time.

```bash
terraform init
terraform workspace show
terraform state list
terraform plan -refresh-only
terraform plan
```

Review changes to the instance type, AMI, storage, security groups and user data. The current configurations replace an instance when user data changes. Back up application data before replacement.

## When the state is missing

Follow the [Terraform import guide](https://developer.hashicorp.com/terraform/cli/import/usage) for each object that the project owns. Match the resource labels and real AWS identifiers before importing. Importing an instance alone leaves the other managed resources untracked. The default VPC used by the NGINX project is shared infrastructure.

After recovery, inspect the plan for unintended replacements or duplicates. Keep state, plan files and sensitive variables in private storage outside Git.
