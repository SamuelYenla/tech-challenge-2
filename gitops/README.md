# GitOps Workflow

## Objective

Implement an alternative CI/CD workflow using GitHub
Actions and Argo CD on Amazon EKS.

## Deployment Ownership

Traditional CI/CD:
- Branch: main
- CI/CD engine: Jenkins
- Namespace: tc2-app
- Helm release: tc2-hello-world

GitOps:
- Branch: gitops
- CI engine: GitHub Actions
- CD engine: Argo CD
- Namespace: tc2-gitops
- Argo CD application: tc2-hello-world-gitops
- Helm release name: tc2-hello-world-gitops
- Argo CD namespace: argocd

## GitOps Design

GitHub Actions will:
- Check out application source code.
- Execute application tests.
- Build the Docker image.
- Scan the image using Trivy.
- Authenticate to AWS through OIDC.
- Publish a uniquely tagged image to Amazon ECR.
- Update the desired image configuration in Git.

Argo CD will:
- Monitor the gitops branch.
- Render the Helm chart.
- Reconcile the desired state with Amazon EKS.
- Manage application resources exclusively in tc2-gitops.

## Separation Controls

- Jenkins deploys exclusively from main to tc2-app.
- GitHub Actions operates on the gitops branch.
- Argo CD deploys exclusively to tc2-gitops.
- Separate application resource ownership is maintained.
- Shared cluster capacity will be evaluated before scaling.
