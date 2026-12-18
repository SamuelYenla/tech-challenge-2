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

## Author

Samuel
