# Tech Challenge 2 — AWS EKS Application Delivery

Containerization, infrastructure as code, Kubernetes, automated CI/CD, GitOps, observability and operational security.

**Author:** Samuel Nchiminyi
**Environment:** Development / demonstration
**Region:** `us-east-1`
**Validation snapshot:** January 2, 2027

## Overview

This project implements two independent application delivery workflows on a shared Amazon EKS cluster. A Node.js/Express application is packaged as a Docker image, published to Amazon ECR and deployed using Helm. Terraform provisions the supporting AWS infrastructure.

- **Traditional CI/CD:** Jenkins checks out the `main` branch, tests and builds the application, scans the container, publishes an immutable image, deploys with Helm and validates the rollout.
- **GitOps:** GitHub Actions builds, tests, scans and publishes an image from the `gitops` branch, then commits the new image reference to Git. Argo CD reconciles the declared Helm configuration with EKS.
- **Operations:** Metrics Server, Horizontal Pod Autoscaler (HPA), Cluster Autoscaler, Prometheus, Grafana and CloudWatch support scaling, visibility and troubleshooting.

The two pipelines deliberately use different namespaces and application names to avoid competing deployment ownership.

## Architecture

```mermaid
flowchart LR
    Dev[Developer] --> Main[GitHub main]
    Dev --> GitOps[GitHub gitops]
    Main --> Jenkins[Jenkins on private EC2]
    GitOps --> Actions[GitHub Actions]
    Jenkins --> ECR[Amazon ECR]
    Actions --> ECR
    Actions -->|Commit image reference| GitOps
    GitOps -->|Read desired state| Argo[Argo CD]
    Jenkins -->|Helm deployment| App
    Argo -->|Reconcile Helm manifests| GitApp
    Internet[Internet client] --> ALB[Public ALB]
    ALB --> App
    subgraph EKS[Amazon EKS - private worker nodes]
        App[tc2-app / tc2-hello-world]
        GitApp[tc2-gitops / tc2-hello-world-gitops]
        Metrics[Metrics Server and HPA]
        Monitoring[Prometheus and Grafana]
        Argo
        Metrics --> App
        Metrics --> GitApp
    end
    ECR -->|Image pulls| App
    ECR -->|Image pulls| GitApp
    Monitoring -.-> App
    Monitoring -.-> GitApp
    EKS -.-> CW[CloudWatch control plane logs and AWS metrics]
```

Terraform provisions the VPC, two public and two private subnets across two Availability Zones, route tables, Internet Gateway, NAT Gateway, IAM roles, ECR, EKS and Jenkins EC2 infrastructure. The public ALB routes to application Pod IP targets on port 3000. Worker nodes and Jenkins do not have public IP addresses. The GitOps application uses an internal ClusterIP Service rather than a second public ALB.

A single NAT Gateway limits development costs at the expense of outbound network redundancy. Public application HTTP is suitable for this demonstration but would require HTTPS / ACM and additional hardening for production.

## Technology stack

| Area | Implementation |
|---|---|
| Application | Node.js 24, Express, Node test runner |
| Container | Docker, Linux AMD64, multi-stage build, non-root runtime |
| Source control | Git, private GitHub repository |
| Infrastructure | Terraform, S3 remote state and native locking |
| AWS | VPC, EC2, EKS, ECR, IAM, ALB, SSM, CloudWatch, AWS Budgets |
| Kubernetes | Deployments, Services, Ingress, readiness/liveness probes, HPA |
| Deployment | Helm |
| Traditional CI/CD | Jenkins, private EC2 instance, main branch |
| GitOps | GitHub Actions, OIDC, Argo CD, gitops branch |
| Security | IAM roles, EKS access entries, EKS Pod Identity, Trivy, immutable images |
| Monitoring | Metrics Server, Prometheus, Grafana, CloudWatch |

## Validated infrastructure and deployment ownership

| Configuration | Value |
|---|---|
| EKS cluster | `tc2-dev-eks` |
| Kubernetes version | 1.35 |
| VPC | `10.0.0.0/16` |
| Worker nodes | `t3.small`, Amazon Linux 2023, min 1 / initial desired 1 / max 4 |
| Jenkins server | `t3.medium`, Ubuntu 24.04 LTS, private subnet |
| ECR repository | `tc2-hello-world` |
| Application port | 3000 (Service port 80) |
| Main namespace / Helm release | `tc2-app` / `tc2-hello-world` |
| GitOps namespace / Argo CD app | `tc2-gitops` / `tc2-hello-world-gitops` |
| Argo CD namespace / Helm release | `argocd` / `argocd` |
| Monitoring namespace / Helm release | `monitoring` / `tc2-monitoring` |
| HPA, main | 1–12 replicas; CPU and memory targets 50% |
| HPA, GitOps | 1–2 replicas; CPU and memory targets 50% |

Observed releases at the validation snapshot:

| Helm release | Chart version | Application version | Revision / status |
|---|---|---|---|
| tc2-hello-world | 0.3.0 | 1.0.0 | 12 / deployed |
| aws-load-balancer-controller | 1.14.1 | v2.14.1 | 1 / deployed |
| cluster-autoscaler | 9.59.0 | 1.35.0 | 1 / deployed |
| argocd | 10.20.14 | v3.6.7 | 1 / deployed |
| tc2-monitoring | 97.3.1 | v0.96.0 (operator) | 3 / deployed |

Argo CD deploys rendered Helm manifests rather than a separately installed Helm release for the GitOps application. Its last recorded state was **Synced / Healthy**.

## Repository structure and branches

The following structure is present on the `gitops` branch; the `main` branch contains the traditional delivery workflow and shared infrastructure but not the later GitOps and monitoring files.

```text
.
├── .github/workflows/gitops-ci.yml
├── Dockerfile
├── Jenkinsfile
├── app/
│   ├── server.js
│   ├── package.json
│   ├── package-lock.json
│   └── tests/server.test.js
├── terraform/
│   ├── bootstrap/
│   ├── backend.tf
│   ├── vpc.tf
│   ├── security-groups.tf
│   ├── iam.tf
│   ├── iam-ci.tf
│   ├── ecr.tf
│   ├── eks.tf
│   ├── eks-nodes.tf
│   ├── eks-addons.tf
│   ├── eks-access.tf
│   ├── jenkins.tf
│   ├── policies/
│   ├── scripts/
│   ├── variables.tf
│   └── outputs.tf
├── k8s/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   └── service.yaml
├── helm/
│   ├── addons/
│   └── tc2-hello-world/
│       ├── Chart.yaml
│       ├── values.yaml
│       ├── values-gitops.yaml
│       ├── values-gitops-image.yaml
│       └── templates/
├── jenkins/
│   ├── connectivity.Jenkinsfile
│   └── http-test.cjs
├── gitops/
│   ├── README.md
│   └── argocd/
├── monitoring/
│   ├── chart-version.txt
│   ├── values.yaml
│   └── dashboards/tc2-eks-observability.json
└── docs/
    ├── setup-notes.md
    ├── github-actions-oidc-rca.md
    ├── monitoring-observability.md
    └── security-cost-review.md
```

- `main`: Jenkins owns `tc2-app`.
- `gitops`: GitHub Actions owns image publication and Git image-reference updates; Argo CD owns `tc2-gitops`.
- Both share one EKS cluster and ECR repository. Do not merge the pipelines indiscriminately or install the GitOps application with Helm as a second deployment manager.

Repository: [SamuelYenla/aws-eks-application-deployment](https://github.com/SamuelYenla/aws-eks-application-deployment) (private; authorized GitHub access required).

## Recreate the environment

The commands below are a runbook for a new deployment or authorized recovery, not a request to rerun provisioning on the live environment. Inspect the committed Terraform configuration, chart values and workflow triggers before executing. Account-specific inputs (including the remote-state bucket, EKS administrator CIDR and GitHub immutable IDs) must match the target account and repository.

### 1. Prerequisites and authentication

Install Git, Node.js 24 / npm, Docker with Buildx, Terraform, AWS CLI v2, kubectl, Helm, jq, GitHub CLI and the AWS Session Manager plugin. The original environment used temporary AWS credentials via the `tc2-dev` profile and a credential-process-based `tc2-terraform` profile. Configure and authenticate the approved AWS profile for your environment before proceeding.

```bash
gh auth status
git clone https://github.com/SamuelYenla/aws-eks-application-deployment.git
cd aws-eks-application-deployment
git switch gitops

export AWS_PROFILE=tc2-terraform
export AWS_DEFAULT_REGION=us-east-1
export AWS_PAGER=""
aws sts get-caller-identity

node --version
npm --version
docker version
terraform version
aws --version
kubectl version --client
helm version
```

Use compatible versions from Terraform constraints and lockfiles, the Dockerfile, package lockfile and saved chart-version files. Do not commit tokens, keys, kubeconfig, Terraform state, plan files or private environment files.

### 2. Run and test the application locally

From the repository root:

```bash
(cd app && npm ci && npm test)
(cd app && npm start)
```

In another terminal:

```bash
curl -i http://127.0.0.1:3000/
curl -i http://127.0.0.1:3000/health
```

The root endpoint returns a deployment-specific Hello World message; `/health` returns HTTP 200 with a healthy JSON response. The application listens on port 3000 by default.

### 3. Build and test the container

The current multi-stage Dockerfile uses a hardened Alpine-based Node.js runtime, superseding the original Debian slim image. Build for Linux AMD64 to match the EKS worker architecture.

```bash
docker buildx build --platform linux/amd64 --load \
  -t tc2-hello-world:local .

docker image inspect tc2-hello-world:local \
  --format '{{.Os}}/{{.Architecture}}'

docker run -d --name tc2-local \
  --platform linux/amd64 \
  -p 127.0.0.1:8080:3000 tc2-hello-world:local

curl -i http://127.0.0.1:8080/
curl -i http://127.0.0.1:8080/health
docker exec tc2-local id
docker logs tc2-local
docker stop tc2-local
docker rm tc2-local
```

If Trivy is installed, run the same severity gate used in CI:

```bash
trivy image --scanners vuln --severity HIGH,CRITICAL \
  --exit-code 1 tc2-hello-world:local
```

### 4. Bootstrap Terraform state and provision infrastructure

Terraform uses an independent bootstrap working directory to create the encrypted, versioned, private S3 state bucket. The main infrastructure uses that bucket and native state locking. For recreation with an existing backend, reuse the original bucket and bootstrap state instead of creating a competing state location.

For a brand-new backend only, from the repository root:

```bash
terraform -chdir=terraform/bootstrap init
terraform -chdir=terraform/bootstrap validate
terraform -chdir=terraform/bootstrap plan -out=bootstrap.tfplan
# Review the plan before applying.
terraform -chdir=terraform/bootstrap apply bootstrap.tfplan
```

Review `terraform/variables.tf`, `terraform/bootstrap/variables.tf`, `terraform/iam-ci.tf` and `terraform/backend.tf` first. Supply the approved values for:

- `aws_region`, `project_name`, `environment`, `vpc_cidr`
- `ecr_repository_name`, `github_repository`
- `eks_version`, `eks_admin_cidr`, `node_instance_type`, `app_namespace`
- `create_github_oidc_provider` and `manage_ecr_registry_scanning` (account-level settings; review existing resources before enabling management).

Set `TF_VAR_eks_admin_cidr` to your approved administrator IPv4 CIDR, normally your current public IPv4 address with a /32 prefix. Never use an unrestricted CIDR just to work around a connection error. Revalidate the GitHub OIDC trust against the actual immutable owner and repository IDs when recreating under a different GitHub identity. See the [OIDC RCA](docs/github-actions-oidc-rca.md).

```bash
export STATE_BUCKET="$(terraform -chdir=terraform/bootstrap output -raw state_bucket_name)"
test -n "$STATE_BUCKET" || exit 1

# Set TF_VAR_eks_admin_cidr and any other required variables before planning.

terraform -chdir=terraform init -backend-config="bucket=$STATE_BUCKET"
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform validate
terraform -chdir=terraform plan -out=tc2-infra.tfplan
terraform -chdir=terraform show tc2-infra.tfplan

# After confirming the account, region and plan:
terraform -chdir=terraform apply tc2-infra.tfplan
```

Preserve the bootstrap state and remote backend configuration securely. Review Terraform outputs locally rather than committing state or full output dumps.

### 5. Connect to EKS and validate the infrastructure

```bash
export CLUSTER_NAME="$(terraform -chdir=terraform output -raw eks_cluster_name)"
export ECR_URI="$(terraform -chdir=terraform output -raw ecr_repository_url)"
export ECR_NAME="$(terraform -chdir=terraform output -raw ecr_repository_name)"

aws eks update-kubeconfig --name "$CLUSTER_NAME" --region "$AWS_DEFAULT_REGION"
kubectl config current-context
kubectl get nodes -o wide
kubectl get pods -n kube-system
kubectl top nodes
aws eks describe-cluster --name "$CLUSTER_NAME" \
  --query 'cluster.{Status:status,Version:version,Public:resourcesVpcConfig.endpointPublicAccess,Private:resourcesVpcConfig.endpointPrivateAccess}'
aws ecr describe-repositories --repository-names "$ECR_NAME" \
  --query 'repositories[].{Name:repositoryName,Mutability:imageTagMutability,Encryption:encryptionConfiguration}'
```

The EKS managed add-ons include VPC CNI, CoreDNS, kube-proxy, Pod Identity Agent and Metrics Server. Confirm their health before installing controllers and workloads.

### 6. Install the controllers

Terraform provides the required IAM roles and Pod Identity associations. Review `helm/addons/aws-load-balancer-controller-values.yaml` and `helm/addons/cluster-autoscaler-values.yaml` before installing, especially any environment-specific cluster name, region, VPC ID, service account and ASG discovery values.

```bash
helm repo add eks https://aws.github.io/eks-charts
helm repo add autoscaler https://kubernetes.github.io/autoscaler
helm repo update

helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller \
  --namespace kube-system --version 1.14.1 \
  -f helm/addons/aws-load-balancer-controller-values.yaml \
  --wait --timeout 10m

helm upgrade --install cluster-autoscaler autoscaler/cluster-autoscaler \
  --namespace kube-system \
  --version "$(cat helm/addons/cluster-autoscaler-chart-version.txt)" \
  -f helm/addons/cluster-autoscaler-values.yaml \
  --wait --timeout 10m

kubectl get deployments -n kube-system
helm list -n kube-system
```

Verify the controller service account names match their Terraform Pod Identity associations. Cluster Autoscaler must discover only the intended node group and Terraform must not reset its dynamic desired capacity.

### 7. Publish a bootstrap image and deploy the traditional application

If recreating from an empty ECR repository, publish a fresh image from the desired source branch. Never overwrite an existing tag. The commands below use source from `main` for the initial traditional application; if the existing chart has environment-specific values, update them to match the recreated infrastructure before deploying.

```bash
git switch main

export IMAGE_TAG="bootstrap-$(git rev-parse --short HEAD)-$(date +%s)"
export REGISTRY="${ECR_URI%%/*}"

docker buildx build --platform linux/amd64 --load -t "$ECR_URI:$IMAGE_TAG" .
aws ecr get-login-password --region "$AWS_DEFAULT_REGION" | \
  docker login --username AWS --password-stdin "$REGISTRY"
docker push "$ECR_URI:$IMAGE_TAG"

aws ecr describe-images --repository-name "$ECR_NAME" \
  --image-ids "imageTag=$IMAGE_TAG"

helm lint helm/tc2-hello-world
```

Review `helm/tc2-hello-world/values.yaml` and the Deployment, Ingress and HPA templates. Confirm that the image keys are `image.repository` and `image.tag`, that any ALB security group or subnet references match the current Terraform outputs, and that Ingress is enabled for the main deployment only. Then dry-run the rendered release:

```bash
helm template tc2-hello-world helm/tc2-hello-world \
  --namespace tc2-app \
  --set-string image.repository="$ECR_URI" \
  --set-string image.tag="$IMAGE_TAG" > /tmp/tc2-main-rendered.yaml

kubectl create namespace tc2-app --dry-run=client -o yaml | kubectl apply -f -
kubectl apply --dry-run=server -n tc2-app -f /tmp/tc2-main-rendered.yaml
```

For a **fresh** traditional deployment only, after inspecting the rendered image and Ingress:

```bash
helm upgrade --install tc2-hello-world helm/tc2-hello-world \
  --namespace tc2-app \
  --set-string image.repository="$ECR_URI" \
  --set-string image.tag="$IMAGE_TAG" \
  --wait --timeout 10m

kubectl rollout status deployment/tc2-hello-world -n tc2-app
kubectl get deployments,svc,hpa,ingress -n tc2-app
```

The raw `k8s/` manifests document the original Kubernetes deployment. Use the Helm chart for a fresh installation, rather than creating competing resources from both sets of manifests.

### 8. Configure Jenkins (main only)

Terraform provisions the private Jenkins server using `terraform/scripts/jenkins-bootstrap.sh.tftpl`. It installs Jenkins, Java, Docker, Git, AWS CLI, kubectl and Helm. Verify its SSM connectivity and service readiness.

```bash
export JENKINS_ID="$(terraform -chdir=terraform output -raw jenkins_instance_id)"

aws ssm start-session --target "$JENKINS_ID" \
  --document-name AWS-StartPortForwardingSession \
  --parameters '{"portNumber":["8080"],"localPortNumber":["8080"]}'
```

Keep the session running and open http://127.0.0.1:8080 locally.

1. Complete Jenkins setup and install the plugins required by the Pipeline and Git integration.
2. Add private-repository read-only credentials to the Jenkins credential store; obtain the token privately, not from a committed file.
3. Configure pipeline-from-SCM using the repository, `main` branch and `Jenkinsfile`. Match the credential IDs and environment settings in the existing Jenkinsfile.
4. Run the diagnostic pipeline from `jenkins/connectivity.Jenkinsfile` to verify Git, IAM, ECR, EKS and Helm access, then run the main pipeline.
5. Configure Poll SCM using `H/2 * * * *`. Keep the pipeline-level main-branch guard intact.
6. Check successful test, Trivy, build, ECR publish, Helm rollout and HTTP smoke-test stages.

Jenkins authenticates to AWS via its instance profile, not static IAM keys, and its EKS edit policy is scoped to `tc2-app`.

### 9. Configure GitHub Actions and Argo CD (gitops only)

```bash
git switch gitops

export AWS_ROLE_ARN="$(terraform -chdir=terraform output -raw github_actions_role_arn)"
gh variable set AWS_ROLE_ARN --repo SamuelYenla/aws-eks-application-deployment --body "$AWS_ROLE_ARN"
```

Confirm the workflow in `.github/workflows/gitops-ci.yml` has the required permissions and branch filters. The OIDC role must trust the intended immutable GitHub owner/repository identity and `gitops` branch. Use repository Actions settings to permit the intended bot commit to the image-values file; ensure branch rules are respected.

Trigger the workflow with a legitimate change matching its push path filters. If this workflow includes a manual trigger, it can also be used for recreation. Confirm that CI publishes an image to the current ECR repository and commits the new reference to `helm/tc2-hello-world/values-gitops-image.yaml`. Do not bootstrap Argo CD using an old tag from a destroyed repository. Pull the generated Git commit before continuing.

```bash
git pull --ff-only origin gitops
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
helm upgrade --install argocd argo/argo-cd \
  --namespace argocd --create-namespace \
  --version "$(cat gitops/argocd/chart-version.txt)" \
  -f gitops/argocd/values.yaml --wait --timeout 10m

kubectl create namespace tc2-gitops --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f gitops/argocd/default-project.yaml
kubectl apply -f gitops/argocd/project.yaml
```

Use local access in a separate terminal:

```bash
kubectl port-forward --address 127.0.0.1 -n argocd svc/argocd-server 8081:443
```

Open https://127.0.0.1:8081. Verify the local endpoint and configured certificate. Retrieve the initial administrator credential privately using Argo CD's initial-password procedure, rotate it and remove the initial-password secret after verifying new access. Add the private GitHub repository in Argo CD Settings with a read-only token or other authorized repository credential. Do not commit credentials or their decoded Secret values.

Review `gitops/argocd/application.yaml` and verify the Git source, target revision, namespace, Helm values, automated pruning and self-healing, and the replica ignore-difference configuration. Then bootstrap and inspect the application:

```bash
helm lint helm/tc2-hello-world \
  -f helm/tc2-hello-world/values-gitops.yaml \
  -f helm/tc2-hello-world/values-gitops-image.yaml

kubectl apply -f gitops/argocd/application.yaml
kubectl get applications -n argocd
kubectl get deployments,svc,hpa -n tc2-gitops
```

Git is the desired-state source. Pushing an image to ECR is not a deployment until the desired image reference in Git changes and Argo CD reconciles it. Confirm the application is Synced and Healthy, uses the new image, has no public Ingress, and does not overwrite HPA-managed replica counts.

### 10. Install monitoring and import the dashboard

On `gitops`, review the pinned chart and the resource configuration that resolved the observed Grafana memory failures.

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

helm template tc2-monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --version "$(cat monitoring/chart-version.txt)" \
  -f monitoring/values.yaml > /dev/null

helm upgrade --install tc2-monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace \
  --version "$(cat monitoring/chart-version.txt)" \
  -f monitoring/values.yaml --wait --timeout 10m

kubectl get pods,daemonsets,svc -n monitoring
kubectl top pods -n monitoring --containers
```

Open Grafana using localhost-only port forwarding:

```bash
kubectl port-forward --address 127.0.0.1 -n monitoring svc/tc2-grafana 3001:80
```

Open http://127.0.0.1:3001, authenticate with the privately obtained administrator credential, and import `monitoring/dashboards/tc2-eks-observability.json`. Select the installed Prometheus data source if prompted. Verify each panel returns data, including node readiness, CPU, memory, workload usage and HPA replicas.

CloudWatch provides AWS infrastructure metrics and EKS control plane logs. Review configured log types and retention:

```bash
aws eks describe-cluster --name "$CLUSTER_NAME" --query 'cluster.logging.clusterLogging'
aws logs describe-log-groups --log-group-name-prefix "/aws/eks/$CLUSTER_NAME/"
```

See [Monitoring and observability](docs/monitoring-observability.md) for the documented resource tuning, dashboard and incident evidence. The demonstration uses limited monitoring retention and is not an archival monitoring or alerting solution.

## Validation and rollback

### Verify both applications

```bash
helm list -A
kubectl get deployments,svc,hpa,ingress -n tc2-app
kubectl get deployments,svc,hpa,ingress -n tc2-gitops
kubectl get applications -n argocd
kubectl get nodes -o wide
kubectl top nodes
kubectl top pods -A

kubectl exec -n tc2-app deployment/tc2-hello-world -- id
kubectl exec -n tc2-gitops deployment/tc2-hello-world-gitops -- id
```

Discover the live ALB URL rather than depending on an old DNS name:

```bash
export ALB_HOST="$(kubectl get ingress tc2-hello-world -n tc2-app \
  -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')"
curl -fsS "http://$ALB_HOST/"
curl -fsS "http://$ALB_HOST/health"
```

For the GitOps endpoint, keep the following command running in a dedicated terminal:

```bash
kubectl port-forward --address 127.0.0.1 -n tc2-gitops \
  svc/tc2-hello-world-gitops 8082:80
```

In another terminal:

```bash
curl -fsS http://127.0.0.1:8082/
curl -fsS http://127.0.0.1:8082/health
```

Public endpoint observed on January 2, 2027:
`http://k8s-tc2app-tc2hello-5676e1b4d0-822855372.us-east-1.elb.amazonaws.com`

This is historical evidence; recreation generates a new address, and teardown makes the original endpoint unavailable.

### Observed test results

| Test | Recorded result |
|---|---|
| Local application tests | Application and health endpoint tests passed |
| Container functionality | Linux AMD64 image; HTTP endpoints validated |
| Jenkins automatic delivery | Build #7 triggered by SCM change; deployment and smoke tests passed |
| Jenkins Helm rollback | Rolled back to known working release, then restored updated release; HTTP 200 verified |
| CPU-based HPA test | 1 to 3 replicas |
| Memory-based HPA test | 1 to 2 replicas |
| Cluster Autoscaler test | 1 to 4 worker nodes |
| Replica capacity test | 12 requested, 11 running, 1 Pending due to insufficient CPU at maximum node capacity |
| Scale-down | Returned to 1 application Pod and 1 worker after the original scaling test |
| GitHub Actions CI | A recorded successful run completed in 53 seconds |
| GitOps delivery | ECR publication, automatic Git image update, Argo CD reconciliation and endpoint checks |
| GitOps drift | Self-healing validated |
| GitOps rollback | Previous image restored by Git revert, then latest image restored |
| Monitoring recovery | Helm revision 3 deployed; Grafana 3/3 ready and Node Exporter 3/3 running after remediation |
| Final application state | Both deployments 1/1 ready; Argo CD Synced / Healthy; both HPA replica counts at 1 |
| Container identity | UID/GID 1000 (node), non-root in both namespaces |

The theoretical main HPA upper bound of 12 application Pods is not a guarantee of schedulability. The original load test recorded at most three application Pods per worker; the node group maximum and available CPU permitted 11 of 12 requested replicas. System and monitoring workloads consume capacity as well. Repeat controlled load tests only in an authorized test environment and watch availability and costs.

### Rollback principles

For Jenkins, use `helm history tc2-hello-world -n tc2-app`, identify a known-good revision and perform a reviewed `helm rollback` followed by rollout and health verification. Pause automatic Jenkins deployment as appropriate so that a subsequent build does not unintentionally reverse the rollback.

For GitOps, revert the reviewed image-reference commit in Git, push the revert to the `gitops` branch and wait for Argo CD to reconcile. Do not use a live Deployment edit as a durable rollback while self-healing is enabled. Confirm the prior image has not been expired by ECR lifecycle rules.

Recorded GitOps history includes image promotion `6bd4f35`, revert `8651bde`, restoration `d1000e7` and validation documentation `4e5932f`.

## Troubleshooting, security and cost optimization

| Issue | Resolution / learning |
|---|---|
| EKS API timed out after local public IP changed | Updated the authorized administrator CIDR through Terraform; kept restricted public access. |
| Jenkins Pipeline / SCM issues | Fixed pipeline syntax and checkout configuration; enabled main-only Poll SCM and verified automatic build. |
| Original container image scan | 35 detected HIGH/CRITICAL findings; multi-stage Alpine runtime and OS security updates resulted in zero detected HIGH/CRITICAL findings in the final recorded local scan. This is a point-in-time scan, not a permanent guarantee. |
| GitHub OIDC trust mismatch | Corrected the IAM trust to the immutable owner/repository subject format and preserved branch-restricted federation. |
| GitHub Actions YAML / container assertion failures | Corrected YAML indentation and updated the container test to match the new GitOps application response. |
| Grafana sidecar OOMKilled (137) | Inspected container termination reasons; adjusted chart resource allocations and redeployed successfully. |
| Node Exporter Pending | Identified per-node Pod capacity (11 allocatable Pods per node) and node-specific DaemonSet scheduling constraints; redistributed workload placement and verified all exporters running. |
| Cost masked by credits | Distinguished gross usage from net billed cost; recorded budget forecast and memory/pod-density constraints. |

Detailed references:

- [Environment setup notes](docs/setup-notes.md)
- [GitHub Actions OIDC root cause analysis](docs/github-actions-oidc-rca.md)
- [GitOps delivery notes](gitops/README.md)
- [Monitoring and observability](docs/monitoring-observability.md)
- [Security and cost optimization review](docs/security-cost-review.md)

At the final audit, three t3.small workers and one private t3.medium Jenkins server were running. Worker CPU utilization was 4%, 3% and 5%, with memory at 68%, 61% and 86% respectively. Memory and Pod density warrant attention more than CPU at this observation.

The account-wide billing review (September 1, 2026–January 2, 2027) recorded approximately $69.65 gross usage, approximately $0 net after promotional credits, and December gross usage of $58.17. These figures are not exclusively attributable to Tech Challenge 2. Budget alerts report spending risk and are not a hard spending cap.

Security controls include restricted EKS endpoint access, private EC2 instances, Jenkins SSM access, a namespace-scoped EKS access policy, separate IAM roles, GitHub OIDC, encrypted ECR storage, immutable image tags, registry-level BASIC scan-on-push, lifecycle expiration, mandatory Trivy CI gates and non-root containers. Argo CD AppProject restrictions and separate deployment ownership reduce accidental conflicts; they do not constitute a complete cluster security boundary.

Production improvements include TLS with ACM, tighter workload and administrative permissions, comprehensive secret scanning and rotation, monitored retention and alerting, durable monitoring storage, stronger recovery testing, and right-sizing worker capacity from historical utilization.

## Cleanup and disaster recovery

**Do not execute destructive steps until evidence is preserved, any required evaluation is complete, and the target environment is confirmed.**

1. Save the final Git commit IDs, screenshots, architecture, deployment results, non-secret configuration, Grafana export and relevant image references. Preserve required images or rebuildable source and lockfiles if ECR images will be deleted.
2. Stop Jenkins polling/builds and GitHub Actions delivery; suspend Argo CD automated reconciliation as appropriate before removing its workload. Confirm no automation will recreate deleted resources.
3. Delete the public application Ingress and any project-owned LoadBalancer Services while the AWS Load Balancer Controller and EKS cluster are still running. Verify the corresponding ALB, target groups and related resources are gone. Do not delete unrelated account resources.
4. Remove the GitOps application and project workloads, monitoring, Argo CD and add-on Helm releases in a controlled order after external load balancer cleanup.
5. Use the same Terraform backend, profile, region and input values to generate a destroy plan for the main infrastructure. Review every destruction carefully.
6. Confirm the main infrastructure has been removed and check residual AWS resources, including EKS, EC2, EBS, load balancers, NAT Gateways, Elastic IPs, ECR, CloudWatch log groups and S3. Review actual charges after billing data refreshes.
7. Retain the S3 backend and bootstrap state until the main environment has been verified as destroyed. Remove the bootstrap bucket only if no other environments depend on it and any required state versions have been securely archived. Never delete the backend prematurely.

For a later, explicitly authorized teardown:

```bash
aws sts get-caller-identity
kubectl config current-context
kubectl get ingress,svc -A

# Only after load balancer and application cleanup has been verified:
terraform -chdir=terraform plan -destroy -out=tc2-destroy.tfplan
terraform -chdir=terraform show tc2-destroy.tfplan

# Execute only after reviewing the plan and authorizing deletion:
# terraform -chdir=terraform apply tc2-destroy.tfplan
```

At the January 2 validation snapshot the environment was still operational. Infrastructure destruction and full disaster-recovery recreation had not yet been verified. Record their actual completion and any retained resources separately.

To rebuild, use the documented provisioning sequence, compatible version pins, approved AWS profile and variables, the bootstrap/backend state as applicable, and newly published image references. Revalidate application health, both delivery workflows, scaling, monitoring and security. Do not reuse obsolete ALB DNS names, account-specific resource IDs, credentials or expired ECR tags.

## Reference documentation

- [Terraform S3 backend and state locking](https://developer.hashicorp.com/terraform/language/backend/s3)
- [Amazon EKS deletion prerequisites](https://docs.aws.amazon.com/eks/latest/userguide/delete-cluster.html)
- [Kubernetes resource management](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/)
- [Amazon ECR registry scanning](https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-scanning-filters.html)

## Status

Implementation and the recorded validation tests are complete. This consolidated runbook is based on the committed implementation history and the January 2, 2027 repository audit. A clean-environment replay has not yet been performed; review account-specific settings and verify each step when recreating. Final submission, evaluation and controlled teardown are subsequent activities.

## Final Decommissioning Update — January 2, 2027

The AWS environment has been successfully decommissioned.

- 59 main Terraform resources destroyed.
- 4 bootstrap resources destroyed.
- Residual infrastructure checks passed in us-east-1.
- Private GitHub repository and both branches preserved.

See [Disaster Recovery and Infrastructure Lifecycle](docs/disaster-recovery.md).

Full recreation has been documented but not executed.
Final billing verification is pending the billing refresh.
