#!/usr/bin/env bash
# Read-only inventory, scoped to one region. Never applies or imports anything.
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"
export AWS_PAGER=""
region="${1:-eu-west-2}"
if ! command -v aws >/dev/null; then
  echo "Install AWS CLI v2 or run bash check.sh in the terraform directory." >&2
  exit 1
fi

echo "Confirm this is your intended AWS identity. Keep this output private."
aws sts get-caller-identity --region "$region" --output table
echo "Active and stopped instances in $region"
aws ec2 describe-instances --region "$region" \
  --filters 'Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down' \
  --query "Reservations[].Instances[].{Name:Tags[?Key=='Name']|[0].Value,State:State.Name,ID:InstanceId,Type:InstanceType,VPC:VpcId,Image:ImageId}" --output table
echo 'VPCs. NGINX needs a default VPC unless you set subnet_id.'
aws ec2 describe-vpcs --region "$region" \
  --query "Vpcs[].{Name:Tags[?Key=='Name']|[0].Value,ID:VpcId,Default:IsDefault,CIDR:CidrBlock}" --output table
echo 'Security groups, including untagged groups'
aws ec2 describe-security-groups --region "$region" \
  --query 'SecurityGroups[].{Name:GroupName,ID:GroupId,VPC:VpcId}' --output table
echo 'Available and in-use EBS volumes'
aws ec2 describe-volumes --region "$region" --filters 'Name=status,Values=available,in-use' \
  --query 'Volumes[].{Volume:VolumeId,State:State,GiB:Size,Instance:Attachments[0].InstanceId}' --output table
echo 'If you find an existing deployment, match the Terraform state before applying.'
echo 'This read-only inventory does not check billing or other regions.'
