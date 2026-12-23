pipeline {
    agent {
        kubernetes {
            yaml '''
apiVersion: v1
kind: Pod
spec:
  containers:
    - name: jnlp
      image: jenkins/inbound-agent:jdk17
      tty: true
    - name: terraform
      image: hashicorp/terraform:1.14.3
      command:
        - sh
        - -c
      args:
        - sleep infinity
      tty: true
    - name: docker
      image: docker:29-cli
      command:
        - sh
        - -c
      args:
        - sleep infinity
      env:
        - name: DOCKER_HOST
          value: tcp://localhost:2375
      tty: true
    - name: dind
      image: docker:29-dind
      env:
        - name: DOCKER_TLS_CERTDIR
          value: ""
      securityContext:
        privileged: true
'''
        }
    }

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
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {
        stage('Docker Build') {
            steps {
                container('docker') {
                    sh '''
                        until docker info >/dev/null 2>&1; do
                            echo "Waiting for Docker-in-Docker..."
                            sleep 2
                        done
                        docker build \
                          --tag "${DOCKER_IMAGE}:${IMAGE_TAG}" \
                          --tag "${DOCKER_IMAGE}:build-${BUILD_NUMBER}" \
                          .
                    '''
                }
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
                    container('docker') {
                        sh '''
                            echo "$DOCKER_PASSWORD" | docker login docker.io -u "$DOCKER_USERNAME" --password-stdin
                            docker push "${DOCKER_IMAGE}:${IMAGE_TAG}"
                            docker push "${DOCKER_IMAGE}:build-${BUILD_NUMBER}"
                        '''
                    }
                }
            }
        }

        stage('Terraform Format') {
            steps {
                container('terraform') {
                    sh 'terraform fmt -check'
                }
            }
        }

        stage('Terraform Plan') {
            steps {
                container('terraform') {
                    sh '''
                        terraform init -input=false
                        terraform validate
                        terraform plan -input=false -out=tfplan
                    '''
                }
            }
        }

        stage('Terraform Apply') {
            when {
                expression { return params.DEPLOY_INFRA }
            }
            steps {
                container('terraform') {
                    sh 'terraform apply -input=false -auto-approve tfplan'
                }
            }
        }
    }

    post {
        cleanup {
            container('terraform') {
                sh 'rm -f tfplan'
            }
        }
    }
}