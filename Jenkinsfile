pipeline {
    agent any

    parameters {
        string(name: 'DOCKER_IMAGE', defaultValue: 'docker.io/abhayagnihotri786/jenkins-terraform-sample', description: 'Docker image name')
        string(name: 'IMAGE_TAG', defaultValue: 'latest', description: 'Docker image tag')
        booleanParam(name: 'PUSH_IMAGE', defaultValue: false, description: 'Push the Docker image to Docker Hub')
        booleanParam(name: 'DEPLOY_INFRA', defaultValue: false, description: 'Apply Terraform changes')
        booleanParam(name: 'DEPLOY_K8S', defaultValue: false, description: 'Deploy the Docker image to Kubernetes')
        string(name: 'K8S_NAMESPACE', defaultValue: 'jenkins-apps', description: 'Kubernetes namespace')
    }

    environment {
        AWS_DEFAULT_REGION = 'us-east-1'
        AWS_ACCESS_KEY_ID = credentials('user1-access-key-aws')
        AWS_SECRET_ACCESS_KEY = credentials('user-1-secret-key-aws')
        DOCKER_IMAGE = "${params.DOCKER_IMAGE}"
        IMAGE_TAG = "${params.IMAGE_TAG}"
        K8S_NAMESPACE = "${params.K8S_NAMESPACE}"
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {
        stage('Docker Build') {
            steps {
                sh '''
                    docker build \
                      --tag "${DOCKER_IMAGE}:${IMAGE_TAG}" \
                      --tag "${DOCKER_IMAGE}:build-${BUILD_NUMBER}" \
                      .
                '''
            }
        }

        stage('Docker Push') {
            when {
                expression { return params.PUSH_IMAGE }
            }
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'user1-docker-hub-token',
                    usernameVariable: 'DOCKER_USERNAME',
                    passwordVariable: 'DOCKER_PASSWORD'
                )]) {
                    sh '''
                        echo "$DOCKER_PASSWORD" | docker login docker.io -u "$DOCKER_USERNAME" --password-stdin
                        docker push "${DOCKER_IMAGE}:${IMAGE_TAG}"
                        docker push "${DOCKER_IMAGE}:build-${BUILD_NUMBER}"
                    '''
                }
            }
        }

        stage('Kubernetes Deploy') {
            when {
                expression { return params.PUSH_IMAGE && params.DEPLOY_K8S }
            }
            steps {
                withCredentials([file(
                    credentialsId: 'kubeconfig',
                    variable: 'KUBECONFIG'
                )]) {
                    sh '''
                        kubectl create namespace "${K8S_NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -
                        kubectl apply -n "${K8S_NAMESPACE}" -f k8s/deployment.yaml
                        kubectl set image deployment/jenkins-terraform-sample \
                          nginx="${DOCKER_IMAGE}:${IMAGE_TAG}" \
                          -n "${K8S_NAMESPACE}"
                        kubectl rollout status deployment/jenkins-terraform-sample \
                          -n "${K8S_NAMESPACE}" --timeout=3m
                    '''
                }
            }
        }

        stage('Terraform Format') {
            steps {
                sh 'terraform fmt -check'
            }
        }

        stage('Terraform Plan') {
            steps {
                sh '''
                    terraform init -input=false
                    terraform validate
                    terraform plan -input=false -out=tfplan
                '''
            }
        }

        stage('Terraform Apply') {
            when {
                expression { return params.DEPLOY_INFRA }
            }
            steps {
                sh 'terraform apply -input=false -auto-approve tfplan'
            }
        }
    }

    post {
        cleanup {
            sh 'rm -f tfplan'
        }
    }
}
