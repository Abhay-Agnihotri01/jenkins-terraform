pipeline {
    agent any

    parameters {
        string(name: 'DOCKER_IMAGE', defaultValue: 'docker.io/abhayagnihotri/jenkins-terraform-sample', description: 'Docker image name')
        string(name: 'IMAGE_TAG', defaultValue: 'latest', description: 'Docker image tag')
        booleanParam(name: 'PUSH_IMAGE', defaultValue: false, description: 'Push the Docker image to Docker Hub')
        booleanParam(name: 'DEPLOY_INFRA', defaultValue: false, description: 'Apply Terraform changes')
    }

    environment {
        AWS_DEFAULT_REGION = 'us-east-1'
        AWS_ACCESS_KEY_ID = credentials('user1-access-key-aws')
        AWS_SECRET_ACCESS_KEY = credentials('user-1-secret-key-aws')
        DOCKER_IMAGE = "${params.DOCKER_IMAGE}"
        IMAGE_TAG = "${params.IMAGE_TAG}"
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
                    credentialsId: 'docker-hub-credentials',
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
