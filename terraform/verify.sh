#!/usr/bin/env bash
# Read-only website check. Use a project name when the original state is unavailable.
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH" AWS_PAGER=""
region=${2:-${AWS_REGION:-${AWS_DEFAULT_REGION:-eu-west-2}}}
case "${1:-${PWD##*/}}" in
  wordpress|assignment-1-wordpress)
    tag=assignment-1-wordpress
    marker='wp-content/|wp-includes/'
    ;;
  nginx|assignment-2-cloud-init)
    tag=terraform-cloud-init-nginx
    marker='Welcome to nginx!'
    ;;
  *) echo 'Usage: bash verify.sh wordpress|nginx [region]' >&2; exit 2 ;;
esac

if [[ $# == 0 ]]; then
  # The instance ID survives changes to the public address after a stop/start.
  id=$(terraform output -raw instance_id)
  lookup=(--instance-ids "$id")
else
  lookup=(--filters "Name=tag:Name,Values=$tag" 'Name=instance-state-name,Values=running,stopped,pending,stopping')
fi

rows=$(aws ec2 describe-instances --region "$region" "${lookup[@]}" \
  --query 'Reservations[].Instances[].[State.Name,PublicIpAddress]' --output text)
if [[ -z "$rows" || "$rows" == None ]]; then
  echo "No matching instance for $tag in $region. Check your account, region and Name tag." >&2
  exit 1
fi
if [[ "$rows" == *$'\n'* ]]; then
  echo 'More than one instance matched. Check the EC2 console and use the correct Terraform state.' >&2
  exit 1
fi
read -r state ip <<< "$rows"
if [[ "$state" != running || ! "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  echo "The instance is $state or has no public IPv4 address. No request sent." >&2
  exit 1
fi

url="http://$ip/"
body=$(mktemp)
trap 'rm -f "$body"' EXIT
echo "Checking $tag in $region at $url"
for attempt in {1..60}; do
  if code=$(curl -s --connect-timeout 3 --max-time 6 -o "$body" -w '%{http_code}' "$url") &&
      [[ "$code" == 200 ]] && grep -Eqi "$marker" "$body"; then
    echo "HTTP 200 and the expected page were found. Open $url to check the site."
    exit 0
  fi
  echo "Waiting for cloud-init ($attempt/60)..."
  sleep 10
done
echo 'Website not confirmed. Check HTTP access, the internet route and cloud-init logs.' >&2
exit 1
