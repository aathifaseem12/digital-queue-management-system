pipeline {
    agent {
        label 'rootless-docker'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        BACKEND_IMAGE = 'groups02/digital-queue-backend'
        FRONTEND_IMAGE = 'groups02/digital-queue-frontend'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Frontend Lint and Build') {
            steps {
                sh '''
                    docker run --rm \
                      -v "$WORKSPACE/frontend:/app" \
                      -w /app \
                      node:22-alpine \
                      sh -c "npm ci && npm run lint && npm run build"
                '''
            }
        }

        stage('Backend Tests and Package') {
            steps {
                sh '''
                    docker run --rm \
                      -v "$WORKSPACE/backend:/app" \
                      -w /app \
                      maven:3.9-eclipse-temurin-21 \
                      mvn clean verify
                '''
            }
        }

        stage('Build Docker Images') {
            steps {
                sh '''
                    docker build \
                      -t $BACKEND_IMAGE:$BUILD_NUMBER \
                      -t $BACKEND_IMAGE:latest \
                      ./backend

                    docker build \
                      -t $FRONTEND_IMAGE:$BUILD_NUMBER \
                      -t $FRONTEND_IMAGE:latest \
                      ./frontend
                '''
            }
        }

        stage('Push Images to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        echo "$DOCKERHUB_TOKEN" | docker login \
                          -u "$DOCKERHUB_USER" \
                          --password-stdin

                        docker push $BACKEND_IMAGE:$BUILD_NUMBER
                        docker push $BACKEND_IMAGE:latest

                        docker push $FRONTEND_IMAGE:$BUILD_NUMBER
                        docker push $FRONTEND_IMAGE:latest

                        docker logout
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'QueueLess CI completed. Both Docker images pushed successfully!'
        }

        failure {
            echo 'QueueLess pipeline failed. Check the stage logs.'
        }

        always {
            sh 'docker logout || true'
        }
    }
}
