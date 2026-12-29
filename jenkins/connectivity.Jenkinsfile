pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        timeout(time: 10, unit: 'MINUTES')
    }

    environment {
        AWS_DEFAULT_REGION = 'us-east-1'
        EKS_CLUSTER = 'tc2-dev-eks'
        K8S_NAMESPACE = 'tc2-app'
    }

    stages {

        stage('GitHub Checkout') {
            steps {
                git branch: 'main',
                    credentialsId: 'github-tc2-read',
                    url: 'https://github.com/SamuelYenla/tech-challenge-2.git'

                sh '''
                    git rev-parse --short HEAD
                    ls -la
                '''
            }
        }

        stage('Verify Tools') {
            steps {
                sh '''
                    java -version
                    git --version
                    docker version
                    aws --version
                    kubectl version --client
                    helm version
                '''
            }
        }

        stage('AWS Authentication') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

ROLE_ARN=$(aws sts get-caller-identity \
    --query Arn --output text)

echo "$ROLE_ARN"

case "$ROLE_ARN" in
    *:assumed-role/tc2-dev-jenkins/*)
        echo "Jenkins IAM role verified"
        ;;
    *)
        echo "Unexpected AWS identity"
        exit 1
        ;;
esac
'''
            }
        }

        stage('ECR Authentication') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

ACCOUNT_ID=$(aws sts get-caller-identity \
    --query Account --output text)

ECR_REGISTRY="$ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com"

export DOCKER_CONFIG=$(mktemp -d)
trap 'rm -rf "$DOCKER_CONFIG"' EXIT

aws ecr get-login-password --region us-east-1 \
    | docker login --username AWS \
      --password-stdin "$ECR_REGISTRY"

docker logout "$ECR_REGISTRY"
'''
            }
        }

        stage('EKS Connectivity') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

export KUBECONFIG="$TEMP_DIR/config"

aws eks update-kubeconfig \
    --name "$EKS_CLUSTER" \
    --region "$AWS_DEFAULT_REGION"

kubectl get pods -n "$K8S_NAMESPACE"
kubectl get deployments -n "$K8S_NAMESPACE"
kubectl get services -n "$K8S_NAMESPACE"
kubectl get ingress -n "$K8S_NAMESPACE"
kubectl get hpa -n "$K8S_NAMESPACE"

helm list -n "$K8S_NAMESPACE"
'''
            }
        }

        stage('Authorization Verification') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

export KUBECONFIG="$TEMP_DIR/config"

aws eks update-kubeconfig \
    --name "$EKS_CLUSTER" \
    --region "$AWS_DEFAULT_REGION"

kubectl auth can-i patch deployments -n "$K8S_NAMESPACE"
kubectl auth can-i create secrets -n "$K8S_NAMESPACE"
kubectl auth can-i patch ingresses -n "$K8S_NAMESPACE"
kubectl auth can-i patch horizontalpodautoscalers -n "$K8S_NAMESPACE"

RESULT=$(kubectl auth can-i delete deployments \
    -n kube-system 2>/dev/null || true)

if [ "$RESULT" != "no" ]; then
    echo "Security verification failed"
    exit 1
fi

echo "Restricted namespace access verified"
'''
            }
        }
    }

    post {
        success {
            echo 'All connectivity tests passed.'
        }

        failure {
            echo 'Connectivity verification failed.'
        }
    }
}
