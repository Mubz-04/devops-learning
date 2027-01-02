#!/usr/bin/env bash
# Linux x86-64 GitHub Codespaces. Installs missing tools only under your home.
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"
if [[ "$(uname -sm)" != "Linux x86_64" ]]; then
  echo "Outside an x86-64 codespace, install Terraform 1.7+ and AWS CLI v2 first." >&2
  exit 1
fi
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
mkdir -p "$HOME/.local/bin"
cd "$temp"

if ! command -v terraform >/dev/null; then
  echo 'Downloading Terraform for this codespace...'
  curl -fsSL --retry 3 -o tf.zip https://releases.hashicorp.com/terraform/1.17.3/terraform_1.17.3_linux_amd64.zip
  echo 'c020da3e2b9e6ab1484119034bfe4233aa2b1669fc10e2455edded020ccd0510  tf.zip' | sha256sum --check
  unzip -q tf.zip terraform
  install -m 0755 terraform "$HOME/.local/bin/terraform"
fi
terraform version

if ! command -v aws >/dev/null; then
  echo 'Downloading AWS CLI for this codespace...'
  curl -fsSL --retry 3 -o cli.zip https://awscli.amazonaws.com/awscli-exe-linux-x86_64-2.44.8.zip
  echo '26bcf80dd4a42ea441b4d0e6a993bc517814e4aa2af56d9b943996148cbeae32  cli.zip' | sha256sum --check
  unzip -q cli.zip
  ./aws/install --install-dir "$HOME/.local/aws-cli" --bin-dir "$HOME/.local/bin"
fi
aws --version
