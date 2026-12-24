# Deploys use the content-hash tag. Tags stay mutable because rolling back to earlier code
# rebuilds and pushes that same hash again, which an immutable repository would reject.
#trivy:ignore:AWS-0031
resource "aws_ecr_repository" "ecr_repository" {
  name = "${var.APP_IDENT}_repository"
  image_tag_mutability = "MUTABLE"
  force_delete = true

  # Images are encrypted at rest (AES-256) and scanned for known vulnerabilities on push.
  encryption_configuration {
    encryption_type = "AES256"
  }
  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "lifecycle_policy" {
  depends_on = [ aws_ecr_repository.ecr_repository ]
  repository = "${var.APP_IDENT}_repository"

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep last 10 images"
        selection    = {
          tagStatus = "any"
          countType = "imageCountMoreThan"
          countNumber = 10
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

# Single platform and no attestations so ECR image uses a manifest type Lambda/ECS support (Docker v2 / OCI).
# Attestations or manifest lists would be rejected.
locals {
  docker_platform = var.CPU_ARCHITECTURE == "ARM64" ? "linux/arm64" : "linux/amd64"
  docker_command  = "docker buildx build --platform ${local.docker_platform} --provenance=false --sbom=false"
}

resource "null_resource" "push_image" {
  triggers = {
    code_hash = filemd5(var.CODE_HASH_FILE)
    ecr_repo = aws_ecr_repository.ecr_repository.repository_url
    force = 1
  }

  # NOTE: Modify the docker build command below to specify either x86_64 or ARM64
  #       * Bitbucket pipelines only supports x86_64
  #       * GitHub supports both
  provisioner "local-exec" {
    command = <<EOF
    set -e # Exit immediately if a command exits with a non-zero status.
    cd ../..

    echo "Running docker build: ${path.cwd}"

    echo "Log into AWS ECR Container Repository"
    aws ecr get-login-password \
      --region ${data.aws_region.current.region} | \
      docker login \
        --username AWS \
        --password-stdin ${aws_ecr_repository.ecr_repository.repository_url}

    # ARM64 (GitHub Only): docker buildx build --platform linux/arm64 \
    # x86_64 (BitBucket): docker build \
    # x86_64 (GitHub): docker buildx build --platform linux/amd64 \
    # CODEARTIFACT_TOKEN (optional) comes from the shell environment as a BuildKit secret.
    # Do not turn it into a build arg or a Terraform variable: build args are readable in the
    # image history, and variables are stored in the saved plan that CI uploads.
    echo "Build the Docker Image"
    ${local.docker_command} \
      --no-cache \
      --push \
      --secret id=codeartifact_token,env=CODEARTIFACT_TOKEN \
      -t ${aws_ecr_repository.ecr_repository.repository_url}:${self.triggers.code_hash} \
      -t ${aws_ecr_repository.ecr_repository.repository_url}:latest \
      .

    sleep 10
    EOF
  }
}
