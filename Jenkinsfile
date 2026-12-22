pipeline{
    
    agent any
    stages{
        stage('Terraform Pipeline'){
            steps{
                sh '''
                terraform init
                terraform plan 
                '''
            }
        }
        }}