# NOTE: Do not call this directly - it is called from ./deploy.sh

set -euo pipefail

#########################################################
# Generate the backend.tf file for main
#########################################################

cd terraform/main
rm -fR .terraform
cat > backend.tf << EOF
terraform {
  backend "s3" {
    bucket = "${TERRAFORM_STATE_BUCKET}"
    key    = "terraform-${TERRAFORM_STATE_IDENT}.tfstate"
    region = "${AWS_DEFAULT_REGION}"
    use_lockfile = true
  }
}
EOF

#########################################################
# Run Terraform
#########################################################

# Initialize terraform
terraform init

echo "Destroying resources..."
terraform destroy -auto-approve
