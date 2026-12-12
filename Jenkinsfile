pipeline {
    agent any

    environment {
        PROJECT_KEY = 'learn-ci-cd'
        SONAR_URL   = 'http://sonarqube:9000'
        REGISTRY    = 'ghcr.io'
        IMAGE_NAME  = 'ghcr.io/surya16-me/learn-ci-cd'
        IMAGE_TAG   = "build-${env.BUILD_NUMBER}"
        GITOPS_REPO = 'github.com/surya16-me/learn-cicd-infra.git'
    }

    stages {
        stage('Restore & Build') {
            steps {
                sh 'dotnet restore learn-ci-cd.sln'
                sh 'dotnet build learn-ci-cd.sln --configuration Release --no-restore'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                // Credential ID "sonar-token" (Secret text) di Jenkins Credentials
                withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
                    sh '''
                        dotnet sonarscanner begin \
                            /k:"$PROJECT_KEY" \
                            /d:sonar.host.url="$SONAR_URL" \
                            /d:sonar.token="$SONAR_TOKEN"
                        dotnet build learn-ci-cd.sln --configuration Release --no-restore
                        dotnet sonarscanner end /d:sonar.token="$SONAR_TOKEN"
                    '''
                }
            }
        }

        stage('Docker Build & Push') {
            steps {
                // Credential ID "github-token" (Username with password: username GitHub + PAT scope repo & write:packages)
                withCredentials([usernamePassword(credentialsId: 'github-token', usernameVariable: 'GITHUB_USER', passwordVariable: 'GITHUB_PAT')]) {
                    sh '''
                        set +x
                        echo "$GITHUB_PAT" | docker login "$REGISTRY" -u "$GITHUB_USER" --password-stdin
                        set -x
                        docker build -t "${IMAGE_NAME}:${IMAGE_TAG}" -t "${IMAGE_NAME}:latest" .
                        docker push "${IMAGE_NAME}:${IMAGE_TAG}"
                        docker push "${IMAGE_NAME}:latest"
                    '''
                }
            }
        }

        stage('Update GitOps Manifest') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'github-token', usernameVariable: 'GITHUB_USER', passwordVariable: 'GITHUB_PAT')]) {
                    sh '''
                        set +x
                        rm -rf gitops-repo
                        git clone "https://${GITHUB_USER}:${GITHUB_PAT}@${GITOPS_REPO}" gitops-repo
                        cd gitops-repo
                        git config user.name "Jenkins CI"
                        git config user.email "jenkins@learn-cicd.local"
                        sed -i "s|image: .*|image: ${IMAGE_NAME}:${IMAGE_TAG}|g" apps/learn-ci-cd/deployment.yaml
                        git add apps/learn-ci-cd/deployment.yaml
                        if git diff --cached --quiet; then
                            echo "Tidak ada perubahan manifest."
                        else
                            git commit -m "chore(cd): bump learn-ci-cd image to ${IMAGE_TAG}"
                            git push origin main
                        fi
                    '''
                }
            }
        }
    }

    post {
        always {
            sh 'rm -rf gitops-repo'
        }
        success {
            echo "Pipeline sukses! Image ${IMAGE_NAME}:${IMAGE_TAG} sudah di-push dan GitOps manifest sudah di-update."
        }
        failure {
            echo "Pipeline gagal. Cek log stage yang error."
        }
    }
}
