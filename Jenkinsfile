
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '15'))
        timeout(time: 30, unit: 'MINUTES')
    }

    triggers {
       pollSCM('H/2 * * * *')
    }

    parameters {
        booleanParam(
            name: 'SCAN_IMAGE',
            defaultValue: false,
            description: 'Run Trivy vulnerability scanning'
        )
    }

    environment {
        AWS_DEFAULT_REGION = 'us-east-1'
        ECR_REPOSITORY = 'tc2-hello-world'
        EKS_CLUSTER = 'tc2-dev-eks'
        K8S_NAMESPACE = 'tc2-app'
        HELM_RELEASE = 'tc2-hello-world'
        HELM_CHART = 'helm/tc2-hello-world'
    }

    stages {

        stage('Checkout') {
            steps {
                script {
                      def scmInfo = checkout scm

			    if (scmInfo.GIT_BRANCH != 'origin/main') {
        			error("Deployment is restricted to main")
    }

    echo "Main branch verification passed"
}

                script {
                    env.COMMIT_SHA = sh(
                        script: 'git rev-parse --short=12 HEAD',
                        returnStdout: true
                    ).trim()

                    env.AWS_ACCOUNT_ID = sh(
                        script: 'aws sts get-caller-identity --query Account --output text',
                        returnStdout: true
                    ).trim()

                    def timestamp = sh(
                        script: 'date -u +%Y%m%d%H%M%S',
                        returnStdout: true
                    ).trim()

                    env.IMAGE_TAG = "jenkins-${env.BUILD_NUMBER}-${env.COMMIT_SHA}-${timestamp}"

                    env.ECR_REGISTRY = "${env.AWS_ACCOUNT_ID}.dkr.ecr.${env.AWS_DEFAULT_REGION}.amazonaws.com"

                    env.IMAGE_REPOSITORY = "${env.ECR_REGISTRY}/${env.ECR_REPOSITORY}"

                    env.IMAGE_URI = "${env.IMAGE_REPOSITORY}:${env.IMAGE_TAG}"

                    echo "Building image: ${env.IMAGE_URI}"
                }
            }
        }

        stage('Test Application') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

NODE_IMAGE=$(awk 'toupper($1) == "FROM" && $2 ~ /^node:/ {print $2; exit}' Dockerfile)

test -n "$NODE_IMAGE"

docker run --rm \
    --platform linux/amd64 \
    -e PORT=3000 \
    -v "$PWD/app:/source:ro" \
    -v "$PWD/jenkins/http-test.cjs:/http-test.cjs:ro" \
    -w /tmp/app \
    "$NODE_IMAGE" sh -ec '
        cp -R /source/. .
        npm ci
        npm start > /tmp/application.log 2>&1 &
        APP_PID=$!
        trap "kill $APP_PID 2>/dev/null || true" EXIT

        if ! node /http-test.cjs; then
            cat /tmp/application.log
            exit 1
        fi
    '

helm lint "$HELM_CHART"
'''
            }
        }

        stage('Docker Build') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

docker build \
    --platform linux/amd64 \
    --label "org.opencontainers.image.revision=$COMMIT_SHA" \
    -t "$IMAGE_URI" .

docker image inspect "$IMAGE_URI" \
    --format '{{.Os}}/{{.Architecture}}'
'''
            }
        }

        stage('Container Test') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

TEST_CONTAINER="tc2-test-$IMAGE_TAG"

trap 'docker rm -f "$TEST_CONTAINER" >/dev/null 2>&1 || true' EXIT

docker run -d \
    --name "$TEST_CONTAINER" \
    -e PORT=3000 \
    "$IMAGE_URI"

if ! docker exec -i "$TEST_CONTAINER" node - \
    < jenkins/http-test.cjs; then
    docker logs "$TEST_CONTAINER"
    exit 1
fi

echo "Built container passed application tests"
'''
            }
        }

        stage('Image Scan') {
    steps {
        sh '''
            trivy image \
              --scanners vuln \
              --severity HIGH,CRITICAL \
              --exit-code 1 \
              "$IMAGE_URI"
        '''
    }
}

            steps {
                sh '''#!/bin/bash
set -euo pipefail

command -v trivy >/dev/null || {
    echo "Trivy must be installed before enabling scanning"
    exit 1
}

trivy image \
    --scanners vuln \
    --severity HIGH,CRITICAL \
    --exit-code 1 \
    "$IMAGE_URI"
'''
            }
        }

        stage('Push to ECR') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

export DOCKER_CONFIG=$(mktemp -d)
trap 'rm -rf "$DOCKER_CONFIG"' EXIT

aws ecr get-login-password \
    --region "$AWS_DEFAULT_REGION" \
    | docker login \
        --username AWS \
        --password-stdin "$ECR_REGISTRY"

docker push "$IMAGE_URI"

docker logout "$ECR_REGISTRY"

echo "Published image: $IMAGE_URI"
'''
            }
        }

        stage('Helm Deployment') {
            steps {
                script {
                    env.KUBE_DIR = sh(
                        script: 'mktemp -d',
                        returnStdout: true
                    ).trim()

                    env.KUBECONFIG = "${env.KUBE_DIR}/config"
                }

                sh '''#!/bin/bash
set -euo pipefail

aws eks update-kubeconfig \
    --name "$EKS_CLUSTER" \
    --region "$AWS_DEFAULT_REGION"

HELM_HELP=$(helm upgrade --help)

if [[ "$HELM_HELP" == *"--rollback-on-failure"* ]]; then
    ROLLBACK_FLAG="--rollback-on-failure"
else
    ROLLBACK_FLAG="--atomic"
fi

helm upgrade "$HELM_RELEASE" "$HELM_CHART" \
    --namespace "$K8S_NAMESPACE" \
    --reuse-values \
    --set-string image.repository="$IMAGE_REPOSITORY" \
    --set-string image.tag="$IMAGE_TAG" \
    "$ROLLBACK_FLAG" \
    --wait \
    --timeout 10m

helm list -n "$K8S_NAMESPACE"
'''
            }
        }

        stage('Rollout Verification') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

kubectl rollout status \
    deployment/tc2-hello-world \
    -n "$K8S_NAMESPACE" \
    --timeout=5m

DEPLOYED_IMAGE=$(kubectl get deployment tc2-hello-world \
    -n "$K8S_NAMESPACE" \
    -o jsonpath='{.spec.template.spec.containers[?(@.name=="hello-world")].image}')

test "$DEPLOYED_IMAGE" = "$IMAGE_URI"

kubectl get pods -n "$K8S_NAMESPACE" -o wide
kubectl get hpa -n "$K8S_NAMESPACE"
kubectl get ingress -n "$K8S_NAMESPACE"

echo "Deployment image verified: $DEPLOYED_IMAGE"
'''
            }
        }

        stage('Smoke Test') {
            steps {
                sh '''#!/bin/bash
set -euo pipefail

ALB_DNS=$(kubectl get ingress tc2-hello-world \
    -n "$K8S_NAMESPACE" \
    -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

test -n "$ALB_DNS"

APP_URL="http://$ALB_DNS"

for attempt in {1..15}; do
    if ROOT_CODE=$(curl -sS --max-time 10 \
        -o "$KUBE_DIR/response.txt" \
        -w '%{http_code}' "$APP_URL/") \
        && [ "$ROOT_CODE" = "200" ] \
        && grep -Fxq 'Hello, World!' "$KUBE_DIR/response.txt" \
        && HEALTH_CODE=$(curl -sS --max-time 10 \
        -o /dev/null -w '%{http_code}' "$APP_URL/health") \
        && [ "$HEALTH_CODE" = "200" ]; then

        echo "Public application: HTTP 200"
        echo "Health endpoint: HTTP 200"
        echo "Application URL: $APP_URL"
        cat "$KUBE_DIR/response.txt"

        exit 0
    fi

    echo "Smoke test attempt $attempt failed"
    sleep 5
done

echo "Application smoke test failed"
exit 1
'''
            }
        }
    }

    post {
        success {
            echo "CI/CD pipeline completed successfully"
            echo "Deployed image: ${env.IMAGE_URI}"
        }

        failure {
            echo 'Pipeline failed. Review the failed stage.'
        }

        always {
            sh '''#!/bin/bash
if [ -n "${IMAGE_TAG:-}" ]; then
    docker rm -f "tc2-test-$IMAGE_TAG" \
        >/dev/null 2>&1 || true
fi

if [ -n "${IMAGE_URI:-}" ]; then
    docker image rm "$IMAGE_URI" \
        >/dev/null 2>&1 || true
fi

if [ -n "${KUBE_DIR:-}" ]; then
    rm -rf -- "$KUBE_DIR"
fi
'''
        }
    }
}

