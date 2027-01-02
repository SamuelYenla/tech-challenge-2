# Disaster Recovery and Infrastructure Lifecycle

## Decommissioning record

Date: January 2, 2027
Environment: tc2-dev
Region: us-east-1

The AWS development environment was intentionally
decommissioned after implementation and evidence collection.

### Verified destruction results

- Main Terraform infrastructure: 59 resources destroyed.
- Terraform state backend: 4 resources destroyed.
- Total: 63 Terraform-managed resources destroyed.
- Kubernetes-managed Ingress and ALB removed before EKS.
- Jenkins EC2 stopped before infrastructure destruction.
- Argo CD automated synchronization disabled.
- No persistent Kubernetes volumes remained.
- The versioned S3 state bucket was emptied and destroyed.

### Residual resource verification

The final AWS CLI inspection returned no EKS clusters,
ECR repositories, load balancers, active NAT Gateways,
EBS volumes, Elastic IP addresses or EBS snapshots
in the inspected region.

The former public application endpoint is unavailable.

### Source code preservation

The private GitHub repository remains intact.

Verified branch references before closure:
- main: b37c083
- gitops: b8dd77d

Terraform configuration, Jenkins pipelines, Helm charts,
GitHub Actions workflows, Argo CD definitions, monitoring
configuration and implementation documentation are preserved.

## Environment recreation procedure

Follow the detailed recreation runbook in the root README.

1. Clone the private GitHub repository.
2. Check out the appropriate branch.
3. Authenticate to the approved AWS account.
4. Review budgets, current pricing and Terraform variables.
5. Recreate the Terraform bootstrap S3 bucket.
6. Obtain the new state bucket name.
7. Initialize or reconfigure the main Terraform backend.
8. Review and apply the main infrastructure plan.
9. Configure kubectl and verify EKS nodes and add-ons.
10. Install the AWS Load Balancer Controller and
    Cluster Autoscaler using the documented chart versions.
11. Rebuild and publish fresh container images to ECR.
12. Deploy the main application using Helm.
13. Configure Jenkins through SSM and restore approved
    pipeline credentials and SCM configuration.
14. Update GitHub Actions OIDC configuration if required.
15. Publish a fresh GitOps image and update its Git reference.
16. Install Argo CD and restore repository authorization.
17. Reconcile the GitOps application.
18. Install Prometheus and Grafana and restore the dashboard.
19. Validate application availability, CI/CD, scaling,
    security, monitoring and rollback.

## Important recovery considerations

- The previous Terraform state bucket has been deleted.
  Create the backend before initializing the main stack.
- Use terraform init -reconfigure when reconnecting an
  existing working directory to the newly created backend.
- Do not reuse previous VPC, subnet, security group,
  instance or load balancer identifiers.
- Previous ECR images were deleted. Rebuild images from
  source and publish new immutable tags.
- Obtain new application URLs from the recreated Ingress.
- Reconfigure credentials securely; never commit secrets.
- Review worker sizing before repeating the capacity test.

## Recovery verification

A full recreation drill has not been performed after
decommissioning to avoid incurring unnecessary AWS costs.

Recovery time and recovery point objectives remain unmeasured.

Billing should be reviewed again after AWS refreshes
its cost data to identify any delayed charges.
