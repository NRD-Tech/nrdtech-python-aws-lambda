# Python AWS Lambda App
This is a project template for a python application that will be triggered either by an Event Bridge schedule, an SQS queue, or an API Gateway endpoint

# Quick Start

`python3 setup.py` asks a few questions and does the steps below for you. They are here if you prefer to do it by hand.

## Prerequisites
- Python 3.15 and Poetry installed
- AWS account with OIDC role and Terraform state bucket configured (see [OIDC Pre-Requisite](#oidc-pre-requisite))
- Docker installed and running
- Git repository set up

## Initial Setup

Create the `.env` file for local development:
```bash
echo "PYTHONPATH=app" > .env
```

## Scheduled App (EventBridge)

1. **Enable GitHub Actions workflow:**
   ```bash
   # Rename the disabled workflow file to activate it
   mv .github/workflows/github_flow.yml.disabled .github/workflows/github_flow.yml
   ```

2. **Configure settings:**
   ```bash
   # Edit config.global - set at minimum:
   # APP_IDENT_WITHOUT_ENV, TERRAFORM_STATE_BUCKET, AWS_DEFAULT_REGION, AWS_ROLE_ARN
   ```

3. **Enable EventBridge trigger:** In config.global set `export trigger_type=eventbridge`. Edit schedule_expression in terraform/main/lambda_eventbridge_schedule.tf if needed.

4. **Enable handler code and test:**
   ```bash
   # Enable the EventBridge handler
   mv app/lambda_handler_eventbridge.py.disabled app/lambda_handler.py
   
   # Enable the corresponding test
   mv tests/unit/app/lambda_handler_test_eventbridge.py.disabled tests/unit/app/lambda_handler_test.py
   ```

5. **Verify tests pass:**
   ```bash
   poetry run pytest
   # The EventBridge test should pass
   ```

6. **Deploy:**
   ```bash
   # Commit
   git add .
   git commit -a -m 'init'

   git push origin main
   # This tests and plans. To deploy: Actions → Run workflow.
   ```

## API Gateway App

1. **Enable GitHub Actions workflow:**
   ```bash
   # Rename the disabled workflow file to activate it
   mv .github/workflows/github_flow.yml.disabled .github/workflows/github_flow.yml
   ```

2. **Configure settings:**
   ```bash
   # Edit config.global - set at minimum:
   # APP_IDENT_WITHOUT_ENV, TERRAFORM_STATE_BUCKET, AWS_DEFAULT_REGION, AWS_ROLE_ARN
   
   # Edit config.staging and config.prod - set:
   # API_ROOT_DOMAIN (must exist in Route53)
   # API_DOMAIN (e.g., api-staging.mydomain.com)
   ```

3. **Enable API Gateway trigger:** In config.global set `export trigger_type=api_gateway`. Set API_DOMAIN and API_ROOT_DOMAIN in config.staging and config.prod.

4. **Enable handler code and test:**
   ```bash
   # Enable the API Gateway handler
   mv app/lambda_handler_api_gateway.py.disabled app/lambda_handler.py
   
   # Enable the corresponding test
   mv tests/unit/app/lambda_handler_test_api_gateway.py.disabled tests/unit/app/lambda_handler_test.py
   
   # Install FastAPI dependencies (if not already installed)
   poetry add fastapi mangum uvicorn
   ```

5. **Verify tests pass:**
   ```bash
   poetry run pytest
   # The API Gateway test should pass
   ```

6. **Deploy:**
   ```bash
   git push origin main
   # This tests and plans. To deploy: Actions → Run workflow.
   ```

## SQS Triggered App

1. **Enable GitHub Actions workflow:**
   ```bash
   # Rename the disabled workflow file to activate it
   mv .github/workflows/github_flow.yml.disabled .github/workflows/github_flow.yml
   ```

2. **Configure settings:**
   ```bash
   # Edit config.global - set at minimum:
   # APP_IDENT_WITHOUT_ENV, TERRAFORM_STATE_BUCKET, AWS_DEFAULT_REGION, AWS_ROLE_ARN
   ```

3. **Enable SQS trigger:** In config.global set `export trigger_type=sqs` (default).

4. **Enable handler code and test:**
   ```bash
   # Enable the SQS handler
   mv app/lambda_handler_sqs.py.disabled app/lambda_handler.py
   
   # Enable the corresponding test
   mv tests/unit/app/lambda_handler_test_sqs.py.disabled tests/unit/app/lambda_handler_test.py
   ```

5. **Verify tests pass:**
   ```bash
   poetry run pytest
   # The SQS test should pass
   ```

6. **Deploy:**
   ```bash
   git push origin main
   # This tests and plans. To deploy: Actions → Run workflow.
   ```

---

# Technology Stack
* Python 3.15
* Docker
* Terraform (single main stack; state in S3)
* Tags + AWS Resource Groups for cost/resource grouping

# Setting Up Your Development Environment

## Clone and Clean the template (if using GitHub)
* Navigate to: https://github.com/NRD-Tech/nrdtech-python-aws-lambda.git
* Log into your GitHub account (otherwise the "Use this template" option will not show up)
* Click "Use this template" in the top right corner
  * Create a new repository
* Fill in your repository name, description, and public/private setting
* Clone your newly created repository
* If you want to change the license to be proprietary follow these instructions: [Go to Proprietary Licensing Section](#how-to-use-this-template-for-a-proprietary-project)

## Clone and Clean the template (if NOT using GitHub)
```
git clone https://github.com/NRD-Tech/nrdtech-python-aws-lambda.git my-project
cd my-project
rm -fR .git venv .idea
git init
git add .
git commit -m 'init'
```
* If you want to change the license to be proprietary follow these instructions: [Go to Proprietary Licensing Section](#how-to-use-this-template-for-a-proprietary-project)

## Dev Environment Pre-Requisites
1. Make sure Python 3.15 and Poetry are installed on your computer
```
# Mac Terminal
# Install brew if you haven't already
# /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

brew install python@3.15 poetry
```
```
# Windows PowerShell (run as an Administrator)
# Install choco if you haven't already
# https://chocolatey.org/install

# Install Python 3.15
choco install python --version=3.15 -y

# Install Poetry globally
$env:POETRY_HOME = "C:\Program Files\Poetry"
(Invoke-WebRequest -Uri https://install.python-poetry.org -UseBasicParsing).Content | python -

# Put Poetry and Python in the PATH
[System.Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\Program Files\Poetry\bin", [System.EnvironmentVariableTarget]::Machine)

# NOTE: You will need to open a new terminal after adding Poetry and Python to your PATH for it to take effect
```
2. Tell poetry to create virtual environments in the project folder
```
poetry config virtualenvs.in-project true
```

## VSCode Setup
1. Open the folder containing the project
2. Run the following in the terminal to set up the virtual environment
```
# Assure the use of python3.15
poetry env use python3.15

# Set up the virtual environment and installs dependencies
poetry install

# Verify Python Version in Use
poetry env info
```
3. Configure the Python Interpreter
* Mac: Command-Shift-P -> Python: Select Interpreter
* Windows: Control-Shift-P -> Python: Select Interpreter
* Choose the Python in .venv/bin/python


## PyCharm Setup
1. Open the folder containing the project
2. PyCharm should automatically detect the poetry project and offer to create the virtual environment - Click "OK"
  * If it doesn't, go to Settings -> Project -> Project Interpreter
  * Click Add Interpreter -> Add Local Interpreter
  * Configure:
    * Environment: Generate new
    * Type: Poetry
    * Base python: <path to your python 3.15>
    * Path to poetry: <path to poetry>
  * Click OK
  * Note: Sometimes I need to restart PyCharm after this for it to recognize the new interpereter correctly
3. Go to PyCharm Settings -> Project -> Project Structure
  * Mark the app folder as "Sources"
  * Mark the tests folder as "Tests"
  * Click "OK"
4. Run the following in the terminal
```
# Set up the virtual environment and installs dependencies
poetry install

# Verify Python Version in Use
poetry env info
```

## Enabling a Lambda Handler

When starting a new project, you need to enable one of the three handler types. Each handler is provided as a separate file with a `.py.disabled` extension:

- `app/lambda_handler_eventbridge.py.disabled` - For EventBridge scheduled functions
- `app/lambda_handler_sqs.py.disabled` - For SQS-triggered functions
- `app/lambda_handler_api_gateway.py.disabled` - For API Gateway functions

To enable a handler:

1. **Rename the desired handler file** to remove the `.py.disabled` extension:
   ```bash
   # For EventBridge
   mv app/lambda_handler_eventbridge.py.disabled app/lambda_handler.py
   
   # For SQS
   mv app/lambda_handler_sqs.py.disabled app/lambda_handler.py
   
   # For API Gateway
   mv app/lambda_handler_api_gateway.py.disabled app/lambda_handler.py
   ```

2. **Enable the corresponding test file** by removing the `.disabled` extension:
   ```bash
   # For EventBridge
   mv tests/unit/app/lambda_handler_test_eventbridge.py.disabled tests/unit/app/lambda_handler_test.py
   
   # For SQS
   mv tests/unit/app/lambda_handler_test_sqs.py.disabled tests/unit/app/lambda_handler_test.py
   
   # For API Gateway
   mv tests/unit/app/lambda_handler_test_api_gateway.py.disabled tests/unit/app/lambda_handler_test.py
   ```

**Note**: Only enable one handler and its corresponding test at a time. The enabled handler should be named `lambda_handler.py` as this is what the Lambda runtime expects. Test files are disabled by default to prevent failures when running `poetry run pytest` without an active handler.

## Create a .env file for local development environment variables
1. Create .env in your root folder and add at least the following:
```
PYTHONPATH=app
```

At this point you should have a fully working local development environment.  The steps below this are setting up to be able to deploy the project to AWS. Try it out by running:
```
poetry run pytest
```

**Note on Testing**: The test suite includes separate test files for each handler type, all disabled by default. When you enable a handler, you must also enable the corresponding test file by removing the `.disabled` extension. This prevents test failures when running `poetry run pytest` without an active handler. All tests must pass for deployment to succeed.
---

# Configuring the App for AWS Deployment

## OIDC Pre-Requisite
* You must have previously set up the AWS Role for OIDC and S3 bucket for the Terraform state files
* The easiest way to do this is to use the NRD-Tech Terraform Bootstrap template
  * https://github.com/NRD-Tech/nrdtech-terraform-aws-account-bootstrap
  * After following the README.md instructions in the bootstrap template project you should have:
    * An AWS Role ARN
    * An AWS S3 bucket for the Terraform state files

## Configure Settings
* Edit config.global
  * Each config is a little different per application but at a minimum you will need to change:
    * APP_IDENT_WITHOUT_ENV
    * TERRAFORM_STATE_BUCKET
    * AWS_DEFAULT_REGION
    * AWS_ROLE_ARN
* Set **trigger_type** in config.global (or config.\<env\>): `trigger_type=api_gateway`, `trigger_type=sqs`, or `trigger_type=eventbridge`. All three Terraform trigger files remain in the repo; only the one matching trigger_type is applied. Switching triggers (e.g. from API Gateway to SQS) is done by changing this value and re-deploying—no manual state fixes or comment/uncomment.
* Enable the matching Lambda handler and test (one of):
  * Event Bridge Scheduling (trigger_type=eventbridge):
    * Set schedule in terraform/main/lambda_eventbridge_schedule.tf if needed (cron/rate).
    * Enable the handler: `mv app/lambda_handler_eventbridge.py.disabled app/lambda_handler.py`
    * Enable the test: `mv tests/unit/app/lambda_handler_test_eventbridge.py.disabled tests/unit/app/lambda_handler_test.py`
  * SQS Triggered (trigger_type=sqs):
    * Enable the handler: `mv app/lambda_handler_sqs.py.disabled app/lambda_handler.py`
    * Enable the test: `mv tests/unit/app/lambda_handler_test_sqs.py.disabled tests/unit/app/lambda_handler_test.py`
  * API Gateway (trigger_type=api_gateway):
    * Set API_DOMAIN and API_ROOT_DOMAIN in config.staging / config.prod.
    * Enable the handler: `mv app/lambda_handler_api_gateway.py.disabled app/lambda_handler.py`
    * Enable the test: `mv tests/unit/app/lambda_handler_test_api_gateway.py.disabled tests/unit/app/lambda_handler_test.py`
* Commit your changes to git
```
git add .
git commit -a -m 'updated config'
```

## GitHub Actions (GitHub Flow)

`setup.py --enable-github-workflow` turns the workflow on (or rename `.github/workflows/github_flow.yml.disabled` to `github_flow.yml`). It reads the role and region from `config.global`.

| Event | What runs |
|-------|-----------|
| Pull request to `main` | Tests, Terraform scan, and a staging plan posted as a PR comment |
| Push to `main` | Tests, Terraform scan, and a staging plan |
| Publish a GitHub release (`./create-release.sh`) | Tests and a production plan |
| Actions → Run workflow | Deploys or destroys the environment you pick |
| Push a tag `destroy-staging-*` / `destroy-prod-*` | Destroys that environment |
| Every Monday | Drift check on staging and production |

`GITHUB_APPROVAL_MODE` in `config.global` decides how plans get applied:

- `dispatch` (default): a push or release only plans. To apply, use **Actions → Run workflow**. Production only runs from `main` or a `v*` tag.
- `environment`: a push or release also applies, after approval on the `staging` / `production` GitHub Environment. **Add required reviewers to both environments first.** Without them GitHub does not pause, and the apply runs straight away.

Destroy tags also go through those environments, so without required reviewers anyone who can push a tag can destroy production.

## Deploy from your machine

* Staging: `ENVIRONMENT=staging ./deploy.sh`
* Production: `ENVIRONMENT=prod ./deploy.sh`
* Destroy: add `-d`, e.g. `ENVIRONMENT=staging ./deploy.sh -d`

# Poetry Cheat Sheet
| **Action**                   | **Command**                                                                                  |
|-------------------------------|----------------------------------------------------------------------------------------------|
| **Install Poetry**            | `pipx install poetry==2.5.3`                                                                |
|                               | `poetry --version`                                                                          |
| **Initialize Project**        | New Project: `poetry new my_project`                                                        |
|                               | Existing Project: `poetry init`                                                             |
| **Add Dependencies**          | Regular: `poetry add requests`                                                              |
|                               | Dev-only: `poetry add --group dev pytest`                                                   |
|                               | Specific Version: `poetry add flask@2.3.2`                                                 |
|                               | From Git: `poetry add git+https://github.com/user/repo.git`                                  |
|                               | With Extras: `poetry add pandas[all]`                                                      |
| **Install Dependencies**      | `poetry install`                                                                            |
| **Virtual Environment**       | Activate: `eval $(poetry env activate)`                                                     |
|                               | Run w/o Activate: `poetry run python script.py`                                             |
|                               | Deactivate: `deactivate`                                                                    |
| **Update Dependencies**       | Update All: `poetry update`                                                                 |
|                               | Update Specific: `poetry update requests`                                                  |
| **Remove Dependencies**       | `poetry remove requests`                                                                    |
| **Lock File**                 | Regenerate: `poetry lock`                                                                   |
| **Check for Updates**         | `poetry show --outdated`                                                                    |
| **Build & Publish**           | Build: `poetry build`                                                                       |
|                               | Publish: `poetry publish --username <username> --password <password>`                       |
| **Configure Poetry**          | Show Config: `poetry config --list`                                                        |
|                               | Venv in Project: `poetry config virtualenvs.in-project true`                                |
|                               | Unset Config: `poetry config --unset <key>`                                                |

# Misc How-To's

## How to use this template for a proprietary project
This project's license (MIT License) allows for you to create proprietary code based on this template.

Here are the steps to correctly do this:
1. Replace the LICENSE file with your proprietary license terms if you wish to use your own license.
2. Optionally, include a NOTICE file stating that the original work is licensed under the MIT License and specify the parts of the project that are governed by your proprietary license.

## How to set up to use CodeArtifact dependencies

### One Time: setup of pyproject.tml to access the CodeArtifact dependencies
```
# Get the Repo Endpoint and add it to your pyproject.toml
export AWS_DEFAULT_REGION=us-east-1
export AWS_ACCOUNT_ID=1234567890
export CODEARTIFACT_DOMAIN=mycompanydomain
export CODEARTIFACT_REPOSITORY=mycompany-py-repo
export AWS_PROFILE=mycompany_aws_profile

export CODEARTIFACT_URL=$(aws --region $AWS_DEFAULT_REGION codeartifact get-repository-endpoint --domain $CODEARTIFACT_DOMAIN --domain-owner $AWS_ACCOUNT_ID --repository $CODEARTIFACT_REPOSITORY --format pypi --query repositoryEndpoint --output text)
poetry source add $CODEARTIFACT_DOMAIN $CODEARTIFACT_URL"simple" --priority=supplemental
```

### Each Day: Authenticate with CodeArtifact to access the private dependencies
```
export AWS_DEFAULT_REGION=us-east-1
export AWS_ACCOUNT_ID=1234567890
export CODEARTIFACT_DOMAIN=mycompanydomain
export AWS_PROFILE=mycompany_aws_profile

export CODEARTIFACT_TOKEN=$(aws --region $AWS_DEFAULT_REGION codeartifact get-authorization-token --domain $CODEARTIFACT_DOMAIN --domain-owner $AWS_ACCOUNT_ID --query authorizationToken --output text)
poetry config http-basic.$CODEARTIFACT_DOMAIN aws $CODEARTIFACT_TOKEN
```

### Private packages in the image build

In `config.global`, export `CODEARTIFACT_TOKEN` (the `get-authorization-token` command above prints it). In the `Dockerfile`, swap the `poetry install` step for the commented version below it. The token reaches the build as a BuildKit secret and is not stored in the image.

## How To run docker image locally
```
aws ecr get-login-password \
      --region us-west-2 | \
      docker login \
        --username AWS \
        --password-stdin 1234567890.dkr.ecr.us-west-2.amazonaws.com/myapp_lambda_repository

docker run --rm -p 9000:8080 -it 1234567890.dkr.ecr.us-west-2.amazonaws.com/myapp_lambda_repository:latest 

curl -XPOST "http://localhost:9000/2015-03-31/functions/function/invocations" -d '{}'

```

# How To Inspect docker image
```
alias dive="docker run -ti --rm  -v /var/run/docker.sock:/var/run/docker.sock wagoodman/dive"
dive 1234567890.dkr.ecr.us-west-2.amazonaws.com/myapp_lambda_repository:latest
```

# How to view the architecture (and other info) of a docker image
```
export AWS_PROFILE=mycompanyprofile
docker logout 1234567890.dkr.ecr.us-west-2.amazonaws.com
aws ecr get-login-password \
      --region us-west-2 | \
      docker login \
        --username AWS \
        --password-stdin 1234567890.dkr.ecr.us-west-2.amazonaws.com/myapp_lambda_repository
docker pull 1234567890.dkr.ecr.us-west-2.amazonaws.com/myapp_lambda_repository
docker inspect 1234567890.dkr.ecr.us-west-2.amazonaws.com/myapp_lambda_repository
```

## Security defaults

- **Public API:** the `api_gateway` trigger is open to the internet and has no authentication. Add an authorizer in `terraform/main/lambda_api_gateway.tf` or check callers in the app.
- **AWS access:** the function can write its own logs and publish CloudWatch metrics. Add any other permission it needs in `terraform/main/lambda.tf`.
- **SQS:** a failed message is retried on its own, without repeating the rest of the batch, then moves to the dead-letter queue, which keeps it for 14 days.
- **Images:** base images are pinned to a version, and the Docker build token for private packages is passed as a BuildKit secret, so it never lands in an image layer or a Terraform plan.
- **Logs:** CloudWatch logs are kept for `LOG_RETENTION_DAYS` (default 90).
- **Providers:** `terraform/main/.terraform.lock.hcl` is committed so every machine uses the same provider builds. After changing a version constraint, refresh it with:

  ```bash
  cd terraform/main && terraform init -backend=false -upgrade && terraform providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_amd64 -platform=darwin_arm64 -platform=windows_amd64
  ```

## Encryption defaults

- **API Gateway:** the API and its custom domain are Regional and use `SecurityPolicy_TLS13_1_2_PQ_2025_09`: TLS 1.3 and 1.2, plus hybrid post-quantum key exchange for clients that offer it. API Gateway offers this on Regional endpoints only, so the certificate is created in the API's own region. The endpoint access mode starts at `BASIC`; AWS recommends moving to `STRICT` once traffic is checked.
- **Outbound calls:** the Dockerfile adds X25519MLKEM768 to the image's OpenSSL policy, which Amazon Linux leaves out by default. Classical X25519 remains the fallback.
- **At rest:** the ECR repository and the SQS queues are encrypted with AES-256, set explicitly in Terraform. Images are scanned on push.
- These API Gateway settings need the AWS Terraform provider 6.x.
