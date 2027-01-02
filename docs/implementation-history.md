# Historical Implementation Notes

These notes describe earlier project stages and may contain superseded configurations.

# tech-challenge-2
Automated application deployment on AWS EKS using Terraform, Docker, Jenkins, Helm, GitHub Actions and Argo CD


# Tech Challenge 2 — Application Deployment

## Containerization, Infrastructure as Code, Kubernetes, CI/CD and GitOps

## Project Overview

This project demonstrates the design and implementation of an automated, scalable containerized application deployment architecture on Amazon Web Services (AWS).

A simple Hello World web application will be containerized using Docker and deployed to Amazon Elastic Kubernetes Service (EKS). The underlying AWS infrastructure will be provisioned using Terraform.

The project will demonstrate both traditional CI/CD using Jenkins and GitOps-based deployment using GitHub Actions and Argo CD.

## Project Objectives

- Develop a simple Node.js web application.
- Containerize the application using Docker.
- Store container images in Amazon ECR.
- Provision AWS infrastructure using Terraform.
- Deploy the application to Amazon EKS using Helm and kubectl.
- Configure an Application Load Balancer for public access.
- Implement application-level and infrastructure-level auto-scaling.
- Automate application deployment using Jenkins.
- Implement GitOps using GitHub Actions and Argo CD.
- Document implementation, verification and troubleshooting.

## Technology Stack

| Category | Technology |
|---|---|
| Application | Node.js, Express |
| Version Control | Git, GitHub |
| Containerization | Docker |
| Container Registry | Amazon ECR |
| Infrastructure as Code | Terraform |
| Container Orchestration | Amazon EKS, Kubernetes |
| Deployment | Helm, kubectl |
| Load Balancing | AWS Application Load Balancer |
| Auto-Scaling | HPA, Cluster Autoscaler, Metrics Server |
| Traditional CI/CD | Jenkins |
| GitOps CI/CD | GitHub Actions, Argo CD |
| Security | AWS IAM, Temporary Credentials |
| Cost Management | AWS Budgets |

## Infrastructure Configuration

- AWS Region: us-east-1
- Worker Node Instance Type: t3.small
- Minimum Worker Nodes: 1
- Maximum Worker Nodes: 4
- Initial Application Replicas: 1
- Maximum Target Application Replicas: 12
- Target Maximum Application Pods per Node: 3
- CPU Utilization Target: 50%
- Memory Utilization Target: 50%

The pod placement and maximum replica capacity will be validated during implementation.

## Repository Structure

- app/ — Application source code.
- terraform/ — AWS infrastructure configurations.
- helm/ — Kubernetes Helm charts.
- scripts/ — Automation and testing scripts.
- docs/ — Architecture, screenshots and troubleshooting documentation.

## Deployment Workflows

### Main Branch — Traditional CI/CD

Jenkins will build, test and publish Docker images to Amazon ECR and deploy the application to Amazon EKS using Helm and kubectl.

### GitOps Branch — GitOps CI/CD

GitHub Actions will build and publish application images to Amazon ECR and update the image version in Git. Argo CD will synchronize the desired application configuration with Amazon EKS.

The GitOps branch will be introduced during the GitOps implementation phase.

## Project Progress

- [x] Step 1 — Architecture design.
- [x] Step 2 — Development environment setup.
- [x] Step 3 — AWS authentication and billing configuration.
- [ ] Step 4 — GitHub repository setup.
- [ ] Application development and containerization.
- [ ] AWS infrastructure provisioning.
- [ ] Kubernetes deployment.
- [ ] Auto-scaling implementation.
- [ ] Jenkins CI/CD implementation.
- [ ] GitOps implementation.
- [ ] Testing and validation.
- [ ] Final documentation and submission.

## Deployment Instructions

## Running the Application Locally

### Prerequisites

- Node.js 24
- npm
- Git

### Installation

```bash
cd app
npm ci
```

### Start the Application

```bash
npm start
```

Application URL: http://localhost:3000

Health-check URL: http://localhost:3000/health

### Application Testing

```bash
npm test
```

### Verify Endpoints

```bash
curl -i http://localhost:3000/
curl -i http://localhost:3000/health
```

The application provides two endpoints:

| Endpoint | Expected Response |
|---|---|
| GET / | Hello, World! |
| GET /health | Healthy status in JSON format |

The application listens on port 3000 by default and supports configuration through the PORT environment variable.

## Application URL

Pending deployment.

## Infrastructure Cleanup

Project infrastructure will be removed after successful testing, evidence collection and any required evaluation. Cleanup procedures and verification will be documented to prevent unnecessary AWS charges.

## Project Status

## Docker Containerization

The Hello World application is containerized using the official Node.js 24 Debian slim base image.

The Dockerfile installs production dependencies using npm ci, configures port 3000 and executes the application as a non-root user.

### Build the Image

```bash
docker buildx build --platform linux/amd64 --load -t tc2-hello-world:1.0.0 .
```

### Verify the Image

```bash
docker images tc2-hello-world
docker image inspect tc2-hello-world:1.0.0 --format '{{.Os}}/{{.Architecture}}'
```

The image targets Linux AMD64 for compatibility with the Amazon EKS t3.small worker nodes.
In progress.


## Running and Testing the Docker Container

The application image was built for Linux AMD64 compatibility with the planned Amazon EKS worker nodes.

### Run the Container

```bash
docker run -d \
  --name tc2-hello-world-container \
  --platform linux/amd64 \
  -p 127.0.0.1:8080:3000 \
  tc2-hello-world:1.0.0
```

### Application Endpoints

- Application: http://localhost:8080/
- Health check: http://localhost:8080/health

### Verify Application Functionality

```bash
docker ps
curl -i http://localhost:8080/
curl -i http://localhost:8080/health
docker logs tc2-hello-world-container
```

### Container Resource Utilization

```bash
docker stats --no-stream tc2-hello-world-container
```

### Container Lifecycle Management

```bash
docker stop tc2-hello-world-container
docker start tc2-hello-world-container
docker restart tc2-hello-world-container
```

### Local Container Cleanup

```bash
docker stop tc2-hello-world-container
docker rm tc2-hello-world-container
```

The local container is removed after testing. The Docker image is retained for future publication to Amazon ECR.



## Terraform Configuration

Terraform manages the AWS infrastructure for Tech Challenge 2.

The Terraform configuration is divided into two independent working directories:

- terraform/bootstrap/ — Provisions the S3 state bucket with encryption, versioning and public access protection.
- terraform/ — Manages the main AWS infrastructure using the S3 remote backend and native state locking.

### Authentication

AWS authentication uses temporary browser-based credentials through the tc2-dev profile. The tc2-terraform profile uses the AWS CLI credential process to provide compatible authentication for Terraform.

### Initialize the Backend

```bash
export AWS_PROFILE=tc2-terraform

cd terraform

export STATE_BUCKET=$(terraform -chdir=bootstrap output -raw state_bucket_name)

terraform init -backend-config="bucket=$STATE_BUCKET"
```

### Terraform Workflow

```bash
terraform fmt
terraform validate
terraform plan
terraform apply
```

Execution plans must be reviewed before applying changes.

### Infrastructure Cleanup

The main infrastructure must be destroyed before removing the Terraform state bucket. Local bootstrap state and remote state must be preserved until infrastructure cleanup has been verified.


## AWS Networking Architecture

The networking infrastructure is defined using Terraform and follows a multi-Availability Zone design in the AWS us-east-1 region.

### Network Components

- Custom VPC with a CIDR block of 10.0.0.0/16.
- Two public subnets across two Availability Zones.
- Two private subnets across two Availability Zones.
- Internet Gateway for public internet connectivity.
- Single NAT Gateway with an Elastic IP for private outbound connectivity.
- Separate public and private route tables.
- Security groups for the Application Load Balancer and Jenkins server.
- Kubernetes subnet discovery tags.
- Terraform outputs for integration with supporting infrastructure.

### Design Decisions

EKS worker nodes will operate in private subnets to reduce direct internet exposure. The Application Load Balancer will use public subnets to provide access to the application.

A single NAT Gateway was selected to reduce development costs, with the acknowledged trade-off of reduced outbound connectivity resilience.

The networking configuration is validated and reviewed using Terraform plan before infrastructure provisioning.

### Verification

- terraform fmt
- terraform validate
- terraform plan

Infrastructure provisioning is deferred until the full application infrastructure configuration is ready.

## AWS IAM and Security

Terraform defines separate IAM roles for:

- EKS control plane
- EKS worker nodes
- VPC CNI
- AWS Load Balancer Controller
- Cluster Autoscaler
- Jenkins
- GitHub Actions

EKS Pod Identity provides dedicated permissions to
Kubernetes controllers.

Jenkins uses an EC2 instance profile for AWS authentication.

GitHub Actions uses OIDC federation restricted to the
gitops branch, eliminating long-lived AWS access keys.

CI pipeline image publishing permissions are scoped
to the project ECR repository.

Cluster Autoscaler modification permissions are
restricted to the project's tagged Auto Scaling groups.

Kubernetes access entries and Pod Identity associations
will be configured during EKS provisioning.

## Amazon Elastic Container Registry (ECR)

Terraform defines a private ECR repository named
tc2-hello-world for storing application container images.

### Repository Configuration

- AES-256 encryption at rest.
- Immutable image tags.
- Basic vulnerability scanning on image push.
- Lifecycle policy retaining the latest 20 images.
- Untagged images expire after seven days.
- Repository URL and ARN exposed through Terraform outputs.

Jenkins and GitHub Actions publish uniquely tagged
container images to ECR.

EKS worker nodes pull application images using their
assigned IAM role.

The repository supports automated cleanup during
Terraform destruction for this development environment.


## Amazon Elastic Kubernetes Service (EKS)

Terraform defines an Amazon EKS cluster deployed
across two private subnets in separate Availability Zones.

### Cluster Configuration

- Cluster name: tc2-dev-eks
- Kubernetes version: 1.35
- Private and restricted public API endpoints
- EKS API-based authentication
- Standard Kubernetes version support
- CloudWatch control plane logging
- Seven-day log retention

### Managed Node Group

- Instance type: t3.small
- Operating system: Amazon Linux 2023
- Minimum nodes: 1
- Desired nodes: 1
- Maximum nodes: 4
- Encrypted 20 GiB gp3 storage
- IMDSv2 enforcement

### Kubernetes Add-ons

- Amazon VPC CNI
- CoreDNS
- kube-proxy
- EKS Pod Identity Agent
- Metrics Server

### Security

Jenkins receives namespace-scoped Kubernetes
deployment permissions through EKS access entries.

Dedicated Pod Identity associations provide AWS
permissions to the required Kubernetes controllers.

The administrative public API CIDR is supplied
through the TF_VAR_eks_admin_cidr environment variable.

Cluster Autoscaler and HPA will be configured
during subsequent deployment steps.

## Infrastructure Provisioning

The AWS infrastructure was provisioned using Terraform
with an S3 remote state backend and state locking.

### Deployment Commands

terraform init
terraform fmt
terraform validate
terraform plan -out=tc2-infra.tfplan
terraform apply tc2-infra.tfplan

### Infrastructure Verification

- VPC and four subnets available.
- NAT Gateway operational.
- Amazon EKS control plane active.
- Managed t3.small worker node ready.
- Kubernetes add-ons operational.
- Amazon ECR repository configured.
- Kubernetes API connectivity verified using kubectl.
- Terraform outputs recorded securely.

## Step 14 - Connect to the Amazon EKS Cluster

Configured local Kubernetes access using AWS CLI,
kubeconfig and kubectl.

### Implementation

- Configured kubeconfig using the tc2-terraform AWS profile.
- Verified the active Kubernetes context.
- Established connectivity to the EKS control plane.
- Verified worker node readiness.
- Verified Kubernetes system pods and resource metrics.

### Troubleshooting

Encountered an EKS API connection timeout after
the local public IP address changed.

Resolved the issue by updating the authorized
public access CIDR through Terraform.

Terraform result:
0 resources added, 1 changed, 0 destroyed.

Maintained restricted API access without exposing
the Kubernetes API to the entire internet.


## Step 15 - Push Docker Image to Amazon ECR

Published the containerized Hello World application
to a private Amazon ECR repository.

### Configuration

- Repository: tc2-hello-world
- Image tag: 1.0.0
- Architecture: linux/amd64
- Region: us-east-1
- Tag immutability: Enabled
- Image scanning: Enabled

### Implementation

1. Verified the local Docker image and architecture.
2. Retrieved the ECR repository URL from Terraform.
3. Authenticated Docker using AWS CLI.
4. Tagged and pushed the image to Amazon ECR.
5. Verified the uploaded image, digest and architecture.
6. Validated that the image could be pulled from ECR.

The image is available for deployment to Amazon EKS.


## Step 16 - Kubernetes Architecture

Reviewed the Kubernetes architecture and application
deployment lifecycle.

### Key Concepts

- AWS-managed Kubernetes control plane
- API Server, Scheduler, Controller Manager and etcd
- EC2 worker nodes, Kubelet and containerd
- Deployments, ReplicaSets, Pods and Services
- Kubernetes namespaces and reconciliation
- Horizontal Pod Autoscaling and Cluster Autoscaling

Explored existing cluster resources using kubectl.


## Step 17 - Kubernetes Application Deployment

Deployed the containerized Node.js Hello World
application to Amazon EKS using Kubernetes manifests.

### Configuration

- Cluster: tc2-dev-eks
- Namespace: tc2-app
- Deployment: tc2-hello-world
- Replicas: 1
- Image tag: 1.0.0
- Service type: ClusterIP
- Service port: 80
- Container port: 3000

### Resource Management

- CPU request: 100m
- CPU limit: 250m
- Memory request: 128Mi
- Memory limit: 256Mi

### Implementation

- Created Namespace, Deployment and Service manifests.
- Injected the ECR image URL from Terraform outputs
  using kubectl set image --local.
- Configured readiness and liveness probes.
- Enforced non-root container execution.
- Verified Deployment, ReplicaSet and Pod readiness.
- Tested application connectivity using port forwarding
  and internal Service networking.
- Verified CPU and memory utilization.


## Step 18 - Helm Application Packaging

Converted the Kubernetes manifests into a reusable
Helm chart for application deployment.

### Chart Configuration

- Chart: tc2-hello-world
- Chart version: 0.1.0
- Application version: 1.0.0
- Release: tc2-hello-world
- Namespace: tc2-app

### Implementation

- Created Chart.yaml and values.yaml.
- Converted Deployment and Service manifests
  into configurable Helm templates.
- Validated the chart using helm lint and helm template.
- Migrated existing Kubernetes resources to Helm
  using ownership labels and annotations.
- Preserved the existing Deployment and Service.
- Tested upgrading from one replica to two replicas.
- Successfully rolled back to the original configuration.
- Verified application connectivity after rollback.
- Packaged the chart using helm package.

Helm will serve as the application deployment
mechanism for Jenkins and the templating mechanism
for Argo CD.

## Step 19 - AWS Load Balancer Controller and ALB

Exposed the Kubernetes application to the internet
using an AWS Application Load Balancer.

### Configuration

- AWS Load Balancer Controller: v2.14.1
- Controller Helm chart: 1.14.1
- Application Helm chart: 0.2.0
- Authentication: EKS Pod Identity
- Ingress class: alb
- ALB scheme: Internet-facing
- Target type: IP
- Listener: HTTP 80
- Application port: 3000
- Health check: /health

### Implementation

- Installed AWS Load Balancer Controller using Helm.
- Reused Terraform-managed IAM permissions.
- Integrated Ingress into the application Helm chart.
- Configured public subnets and security groups.
- Verified ALB provisioning and target health.
- Tested public application and health endpoints.

### Application URL

http://k8s-tc2app-tc2hello-5676e1b4d0-822855372.us-east-1.elb.amazonaws.com



## Step 20 - Kubernetes Metrics Server

Metrics Server was provisioned as an Amazon EKS managed
add-on through Terraform.

Verified:
- Metrics Server add-on status is ACTIVE.
- Metrics Server Kubernetes deployment is available.
- Kubernetes Metrics API is operational.
- Worker node CPU and memory metrics are available.
- Application Pod CPU and memory metrics are available.
- Resource metrics are ready for Horizontal Pod Autoscaling.

Metrics Server remains managed through Infrastructure as Code.

## Step 21 - Horizontal Pod Autoscaler

Configured resource-based application autoscaling using
the Kubernetes autoscaling/v2 API through Helm.

Scaling configuration:
- Minimum replicas: 1
- Maximum replicas: 12
- CPU utilization target: 50%
- Memory utilization target: 50%
- CPU request: 510m per application Pod
- Maximum three application Pods per t3.small worker
- Theoretical maximum capacity: 4 workers x 3 Pods

Updated the Deployment template to allow HPA to manage
replicas independently of Helm.

Verified HPA configuration, resource metrics, application
readiness and continued public access through the ALB.

## Step 22 - Cluster Autoscaler

Installed Cluster Autoscaler using Helm with a compatible
Kubernetes 1.35 autoscaler image.

Configuration:
- Minimum worker nodes: 1
- Maximum worker nodes: 4
- Instance type: t3.small
- AWS Auto Scaling Group auto-discovery
- IAM permissions through EKS Pod Identity
- Dedicated Kubernetes service account and RBAC
- Terraform ignores dynamic desired capacity changes

Cluster Autoscaler responds to unschedulable Pods and
adjusts worker capacity within the configured limits.

Verified controller readiness, ASG discovery, IAM
integration and autoscaler status.


## Step 23 - Autoscaling and Load Testing

Successfully verified Horizontal Pod Autoscaler and
Cluster Autoscaler through controlled resource stress
and replica-capacity testing.

Results:
- CPU-based scaling: 1 to 3 replicas.
- Memory-based scaling: 1 to 2 replicas.
- Worker node scaling: 1 to 4 nodes.
- Maximum requested replicas: 12.
- Maximum running replicas: 11.
- Maximum application Pods per node: 3.
- One Pending Pod due to insufficient CPU resources
  and maximum node group capacity.
- Public ALB availability verified with HTTP 200.
- Automatic scale-down restored 1 Pod and 1 worker.

Documented the difference between theoretical and
observed scheduling capacity due to system overhead.


## Step 24 - Jenkins Automation Server

Provisioned a dedicated Jenkins EC2 server using Terraform.

### Infrastructure
- Ubuntu 24.04 LTS
- t3.medium EC2 instance
- 50 GiB encrypted gp3 root volume
- Private subnet with no public IP
- Existing Jenkins IAM instance profile
- IMDSv2 enforced

### Installed Tools
- Jenkins LTS
- OpenJDK 21
- Docker Engine
- Git
- AWS CLI v2
- kubectl
- Helm

### Security
- AWS Systems Manager administrative access
- Jenkins UI accessed through SSM port forwarding
- No public SSH or Jenkins ports
- Temporary IAM role credentials
- Namespace-scoped Kubernetes permissions

### Verification
- Jenkins and Docker services running
- Jenkins dashboard accessible
- Docker execution verified as Jenkins user
- ECR authentication successful
- EKS connectivity and Helm release access verified

Status: Completed


## Step 25 - Jenkins GitHub and AWS Integration

Integrated Jenkins with the private GitHub repository
and AWS services.

### Authentication and Authorization
- GitHub fine-grained read-only access token
- Jenkins credential store
- EC2 IAM instance profile
- Temporary Amazon ECR authentication
- EKS access entry
- Namespace-scoped Kubernetes authorization

### Connectivity Testing
Created a Jenkins diagnostic pipeline to verify:
- Private GitHub repository checkout
- CI/CD tooling availability
- AWS IAM identity
- Amazon ECR authentication
- EKS and Helm connectivity
- Restricted Kubernetes permissions

Connectivity pipeline completed successfully.

Status: Completed


## Step 26 - Jenkins CI/CD Pipeline

Implemented a declarative Jenkins pipeline as code
using a version-controlled Jenkinsfile.

### Pipeline Stages
- GitHub checkout
- Application and Helm chart testing
- Docker image build
- Container functionality testing
- Optional vulnerability scanning
- Amazon ECR image publication
- Helm application deployment
- Kubernetes rollout verification
- Public application smoke testing

### Security and Reliability
- EC2 IAM role authentication
- Unique immutable image tags
- Namespace-scoped Kubernetes authorization
- Concurrent build prevention
- Helm upgrade failure rollback
- Existing Ingress and HPA configuration preserved
- Temporary credential cleanup

### Verification
- Jenkins pipeline completed successfully
- Container image published to Amazon ECR
- Kubernetes Deployment updated to new image
- Application and health endpoints returned HTTP 200

Status: Completed

## Step 27 — Continuous Deployment with Jenkins

Configured Jenkins SCM polling using `H/2 * * * *`
to automatically detect changes to the GitHub main branch.

Deployment is restricted to the main branch through
the Jenkins job configuration and pipeline-level branch validation.

### Security Remediation

- Integrated mandatory Trivy vulnerability scanning.
- Identified 35 HIGH and CRITICAL vulnerability findings
  in the original Debian-based container image.
- Implemented a multi-stage Docker build.
- Removed unnecessary runtime package management tools.
- Migrated to an Alpine-based Node.js runtime.
- Applied operating system security updates.
- Achieved zero detected HIGH and CRITICAL findings
  in the final local Trivy scan.
- Verified successful Jenkins security gate execution.

### Continuous Deployment Verification

- Jenkins Build #7 was automatically triggered by an SCM change.
- Git commit: 59c0741c3636.
- All pipeline stages completed successfully.
- Published a uniquely tagged container image to Amazon ECR.
- Automatically deployed the updated application using Helm.
- Verified Kubernetes rollout and ALB HTTP 200 responses.

### Rollback and Recovery Verification

- Revision 7: Known working baseline.
- Revision 8: Automated application update.
- Revision 9: Successful rollback to revision 7.
- Revision 10: Successful restoration of revision 8.
- Verified Kubernetes rollout and application responses
  following both operations.

Result: Continuous deployment and manual rollback
recovery successfully validated.


## Step 28 — GitOps Workflow Separation

Created a dedicated gitops branch to implement GitHub
Actions and Argo CD without interfering with the existing
Jenkins CI/CD workflow on main.

Defined separate namespaces, application release names,
deployment ownership and reconciliation responsibilities.

The GitOps workflow follows a declarative pull-based
deployment model, using Git as the source of truth.


## Step 29 — GitHub Actions GitOps CI

Successfully implemented and validated GitHub Actions
continuous integration using AWS OIDC authentication,
Docker, Trivy, Amazon ECR and automated Git-managed
Helm configuration updates.

### Results

- Successful workflow execution in 53 seconds
- Application and container tests passed
- Mandatory vulnerability scanning passed
- Container image published to Amazon ECR
- Helm desired state updated automatically
- Helm validation completed with zero failures
- Jenkins deployment ownership preserved

### Troubleshooting

Resolved an AWS OIDC authentication failure caused by
a mismatch between the legacy IAM trust policy and
GitHub's immutable OIDC subject claim format.

Corrected the trust policy through Terraform while
preserving least-privilege security controls.

Detailed incident documentation:
[GitHub Actions OIDC Root Cause Analysis](docs/github-actions-oidc-rca.md)


## Step 30 — Argo CD Installation and Configuration

Installed Argo CD on Amazon EKS using Helm chart
version 10.20.14 and Argo CD version v3.6.7.

### Implementation

- Dedicated argocd namespace
- Version-pinned Helm installation
- Resource requests and limits
- ClusterIP service with HTTPS
- Restricted localhost port forwarding
- Administrator password rotation
- Initial password secret removal
- Private GitHub repository integration
- Read-only repository authentication
- Dedicated tc2-gitops namespace and AppProject
- Restricted default AppProject

### Verification

- Argo CD components running
- Dashboard and CLI accessible
- Private GitHub repository successfully connected
- GitOps deployment ownership isolated
- Existing Jenkins application remains operational


## Step 31 — Argo CD Application Bootstrap

Bootstrapped the GitOps application using a declarative
Argo CD Application resource referencing the gitops
branch and the Helm chart.

### Implementation

- Git-based desired state management
- Dedicated GitOps Helm values
- Automated image version integration
- Automated application synchronization
- Self-healing configuration
- Automated resource pruning
- HPA replica ownership preservation
- Isolated deployment namespace and AppProject

### Verification

- Argo CD application Synced and Healthy
- Kubernetes resources created automatically
- ECR image version matches Git desired state
- HPA operational
- Application smoke tests passed
- Existing Jenkins deployment remains operational


## End-to-End GitOps Delivery Validation

The GitOps delivery workflow was validated independently
of the Jenkins CI/CD pipeline.

### Validation
- Application changes pushed to the gitops branch.
- GitHub Actions executed application and container tests.
- Trivy enforced the vulnerability scanning quality gate.
- AWS OIDC provided temporary AWS authentication.
- A uniquely tagged container image was published to ECR.
- GitHub Actions committed the updated image reference
  to Git-managed Helm values.
- Argo CD automatically reconciled the desired state.
- Application and health endpoints returned HTTP 200.
- Intentional configuration drift was automatically corrected.
- Git-based rollback restored the previous working image.
- The latest application version was subsequently restored.

### Deployment Ownership
Jenkins manages tc2-app from the main branch.
Argo CD manages tc2-gitops from the gitops branch.

Git remains the source of truth for GitOps deployment.
No conflicting deployment ownership exists between
Jenkins and Argo CD.

## Author

Samuel
