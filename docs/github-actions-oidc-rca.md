
# Root Cause Analysis — GitHub Actions AWS OIDC Authentication

## Incident Summary

During the implementation of the GitOps CI pipeline
for Tech Challenge 2, GitHub Actions successfully
completed application testing, Docker image builds,
container testing and Trivy vulnerability scanning.

However, the workflow failed during AWS OIDC
authentication, preventing image publication to
Amazon ECR and automated Helm configuration updates.

## Error Observed

Could not assume role with OIDC:
Not authorized to perform sts:AssumeRoleWithWebIdentity

## Root Cause

The AWS IAM trust policy used the legacy GitHub
OIDC subject claim format.

Legacy format:

repo:OWNER/REPOSITORY:ref:refs/heads/gitops

GitHub introduced immutable OIDC subject claims by
default for repositories created after July 15, 2026.

Updated format:

repo:OWNER@OWNER-ID/REPOSITORY@REPOSITORY-ID:ref:refs/heads/gitops

The Tech Challenge 2 repository was created on
December 17, 2026, after this change.

The IAM trust policy therefore expected an identity
format that did not match the repository's new
default OIDC subject format.

## Troubleshooting Methodology

1. Inspected GitHub Actions workflow execution logs.
2. Confirmed application tests, Docker builds and
   Trivy scanning had passed.
3. Corrected the IAM role ARN repository variable.
4. Inspected the deployed IAM trust policy using AWS CLI.
5. Reviewed current GitHub OIDC documentation.
6. Retrieved the GitHub repository creation date,
   immutable owner ID and repository ID using GitHub CLI.
7. Identified the trust policy subject format mismatch.

## Resolution

Updated the IAM trust policy through Terraform to
include the immutable GitHub owner and repository IDs.

Preserved the following security controls:

- Exact repository identity matching
- StringEquals conditions
- Authorization restricted to the gitops branch
- AWS STS audience validation
- Repository-specific ECR permissions
- Temporary federated AWS credentials

Validated the Terraform plan and applied the IAM
trust policy correction.

Corrected a separate YAML indentation error and
triggered a fresh GitHub Actions workflow.

## Verification and Results

- GitHub Actions workflow #3 succeeded.
- Total workflow execution time: 53 seconds.
- AWS OIDC authentication succeeded.
- Mandatory Trivy vulnerability scanning passed.
- Docker image published successfully to Amazon ECR.
- Git-managed Helm image configuration updated automatically.
- Helm lint completed with zero failures.
- Existing Jenkins-managed application remained operational.

## Security and Operational Impact

Resolved the authentication issue without introducing
long-lived AWS access keys or broadening IAM permissions.

Maintained separation between the Jenkins deployment
workflow and the GitOps continuous integration workflow.

## Lessons Learned

- IAM permissions and IAM trust relationships serve
  different purposes.
- OIDC authentication depends on exact identity matching.
- Cloud platform identity formats can evolve over time.
- Official documentation is essential when troubleshooting
  previously valid infrastructure configurations.
- Infrastructure corrections should be version-controlled
  and implemented through infrastructure as code.

## Preventive Measures

- Validate OIDC subject formats when onboarding repositories.
- Verify repository creation dates and immutable identities.
- Review IAM trust policies when authentication fails.
- Avoid wildcard trust policies as a troubleshooting shortcut.
- Validate workflow YAML before pushing configuration changes.

## References

https://docs.github.com/en/actions/reference/security/oidc

https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws

