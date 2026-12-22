pipeline{
    
    agent any
    environment{
        AWS_DEFAULT_REGION = 'us-east-1'
        AWS_ACCESS_KEY_ID = credentials('user1-access-key-aws')
        AWS_SECRET_ACCESS_KEY=credentials('user-1-secret-key-aws')
    }
    stages{
        stage('Terraform Pipeline'){
            steps{
                sh '''
                aws sts get-caller-identity
                terraform init
                terraform plan 
                terraform apply -auto-approve
                '''
            }
        }
        }}