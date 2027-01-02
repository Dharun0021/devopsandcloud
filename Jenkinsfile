pipeline {
    agent any

    environment {
        SCANNER_HOME  = tool 'sonar-scanner'
        AWS_REGION  = 'ap-southeast-2'
        ECR_REGISTRY = '951614974292.dkr.ecr.ap-southeast-2.amazonaws.com'
        BACKEND_REPO = 'proshop-backend'
        FRONTEND_REPO = 'proshop-frontend'
    }

    stages {
        stage('Checkout Code') {
            steps {
                echo 'Checking out code from GitHub...'
                checkout scm
            }
        }

        // stage('SonarQube Analysis') {
        //     steps {
        //         withSonarQubeEnv('sonar-server') {
        //             withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
        //                 sh '''
        //                     $SCANNER_HOME/bin/sonar-scanner \
        //                     -Dsonar.projectName=proshop-mern \
        //                     -Dsonar.projectKey=proshop-mern \
        //                     -Dsonar.sources=. \
        //                     -Dsonar.exclusions=**/node_modules/**,**/frontend/build/** \
        //                     -Dsonar.login=$SONAR_TOKEN
        //                 '''
        //             }
        //         }
        //     }
        // }

        stage('Docker Build') {
            steps {
                sh '''
                    docker build -t proshop-backend:$BUILD_NUMBER -f backend/Dockerfile.backend .
                    docker build -t proshop-frontend:$BUILD_NUMBER -f frontend/Dockerfile ./frontend
                    docker images | grep proshop
                '''
            }
        }

        stage('Trivy IaC Scan (Terraform & Helm)') {
            steps {
                sh '''
                    trivy config --exit-code 0 --severity HIGH,CRITICAL -q \
                        -o trivy-terraform-report.txt ./terraform
                    trivy config --exit-code 0 --severity HIGH,CRITICAL -q \
                        -o trivy-helm-report.txt ./proshop
                '''
            }
            post {
                always {
                    archiveArtifacts artifacts: 'trivy-terraform-report.txt,trivy-helm-report.txt', allowEmptyArchive: true
                }
            }
        }

        stage('Terraform Validate & Plan') {
            steps {
                dir('terraform') {
                    sh '''
                        terraform init -input=false
                        terraform validate
                        terraform plan -out=tfplan
                    '''
                }
            }
        }

        stage('Trivy Image Scan') {
            steps {
                sh '''
                    trivy image --exit-code 0 --severity CRITICAL --no-progress --skip-version-check \
                        -o trivy-backend-report.txt proshop-backend:${BUILD_NUMBER}
                    trivy image --exit-code 0 --severity CRITICAL --no-progress --skip-version-check \
                        -o trivy-frontend-report.txt proshop-frontend:${BUILD_NUMBER}
                '''
            }
            post {
                always {
                    archiveArtifacts artifacts: 'trivy-*.txt', allowEmptyArchive: true
                }
            }
        }

        stage('Push to Amazon ECR') {
            steps {
                sh '''
                    # 1. Login to ECR using EC2 IAM Role (no hardcoded keys!)
                    aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${ECR_REGISTRY}

                    # 2. Tag images with build number + latest
                    docker tag proshop-backend:${BUILD_NUMBER} ${ECR_REGISTRY}/${BACKEND_REPO}:${BUILD_NUMBER}
                    docker tag proshop-backend:${BUILD_NUMBER} ${ECR_REGISTRY}/${BACKEND_REPO}:latest

                    docker tag proshop-frontend:${BUILD_NUMBER} ${ECR_REGISTRY}/${FRONTEND_REPO}:${BUILD_NUMBER}
                    docker tag proshop-frontend:${BUILD_NUMBER} ${ECR_REGISTRY}/${FRONTEND_REPO}:latest

                    # 3. Push both images to ECR
                    docker push ${ECR_REGISTRY}/${BACKEND_REPO}:${BUILD_NUMBER}
                    docker push ${ECR_REGISTRY}/${BACKEND_REPO}:latest

                    docker push ${ECR_REGISTRY}/${FRONTEND_REPO}:${BUILD_NUMBER}
                    docker push ${ECR_REGISTRY}/${FRONTEND_REPO}:latest
                '''
            }
        }

        stage('Helm Lint & Template') {
            steps {
                sh '''
                    helm lint ./proshop
                    helm template proshop ./proshop --set backend.image.tag=$BUILD_NUMBER --set frontend.image.tag=$BUILD_NUMBER
                '''
            }
        }
    }
}