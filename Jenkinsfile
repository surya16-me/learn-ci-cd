pipeline {
    agent any

    environment {
        PROJECT_KEY = 'learn-ci-cd'
        SONAR_URL   = 'http://sonarqube:9000'
        IMAGE_NAME  = 'learn-ci-cd'
        IMAGE_TAG   = "${env.BUILD_NUMBER}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Restore & Build') {
            steps {
                sh 'dotnet restore learn-ci-cd.sln'
                sh 'dotnet build learn-ci-cd.sln --configuration Release --no-restore'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                // Buat credential "sonar-token" (Secret text) di Jenkins Credentials
                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh """
                        dotnet sonarscanner begin \
                            /k:"${PROJECT_KEY}" \
                            /d:sonar.host.url="${SONAR_URL}" \
                            /d:sonar.token="${SONAR_TOKEN}"
                        dotnet build learn-ci-cd.sln --configuration Release --no-restore
                        dotnet sonarscanner end /d:sonar.token="${SONAR_TOKEN}"
                    """
                }
            }
        }

        stage('Docker Build') {
            steps {
                sh "docker build -t ${IMAGE_NAME}:${IMAGE_TAG} -t ${IMAGE_NAME}:latest ."
            }
        }
    }

    post {
        success {
            echo "Pipeline sukses! Image ${IMAGE_NAME}:${IMAGE_TAG} siap."
        }
        failure {
            echo "Pipeline gagal. Cek log stage yang error."
        }
    }
}
