pipeline {
    agent any

    environment {
        SCANNER_HOME = tool 'sonar-scanner'
    }

    stages {
        stage('Checkout Code') {
            steps {
                echo 'Checking out code from GitHub...'
                checkout scm
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('sonar-server') {
                    withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                        sh '''
                            $SCANNER_HOME/bin/sonar-scanner \
                            -Dsonar.projectName=proshop-mern \
                            -Dsonar.projectKey=proshop-mern \
                            -Dsonar.sources=. \
                            -Dsonar.exclusions=**/node_modules/**,**/frontend/build/** \
                            -Dsonar.login=$SONAR_TOKEN
                        '''
                    }
                }
            }
        }
        stage('Docker Build') {
            steps {
                sh '''
                    docker build -t proshop-backend:$BUILD_NUMBER -f backend/Dockerfile.backend .
                    docker build -t proshop-frontend:$BUILD_NUMBER -f frontend/Dockerfile ./frontend
                    docker images | grep proshop
                '''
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
    }
}
