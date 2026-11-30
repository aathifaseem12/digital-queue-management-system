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

        COMPOSE_PROJECT_NAME = 'digital-queue-management-system'
        DEPLOY_ENV_FILE = '/home/user/digital-queue-management-system/.env'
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
                        set -eu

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

        stage('Deploy to Server') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        set -eu

                        echo "Starting deployment of build $BUILD_NUMBER"

                        # Check deployment environment file
                        test -r "$DEPLOY_ENV_FILE"

                        # Use this Jenkins build number as image version
                        export IMAGE_TAG="$BUILD_NUMBER"

                        # Login to Docker Hub
                        echo "$DOCKERHUB_TOKEN" | docker login \
                          -u "$DOCKERHUB_USER" \
                          --password-stdin

                        # Logout even if deployment fails
                        trap 'docker logout >/dev/null 2>&1 || true' EXIT

                        # Use the existing production Compose project
                        COMPOSE="docker compose --project-name $COMPOSE_PROJECT_NAME --env-file $DEPLOY_ENV_FILE -f $WORKSPACE/compose.prod.yaml"

                        # Validate deployment configuration
                        $COMPOSE config --quiet

                        # Pull only backend and frontend images
                        $COMPOSE pull backend frontend

                        # Update only backend and frontend.
                        # Do not recreate or restart MySQL.
                        $COMPOSE up -d --no-deps backend frontend

                        # Display deployment status
                        $COMPOSE ps backend frontend

                        echo "Deployment of build $BUILD_NUMBER completed!"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'QueueLess CI/CD completed successfully! Application deployed.'
        }

        failure {
            echo 'QueueLess CI/CD failed. Check the stage logs.'
        }

        always {
            sh 'docker logout || true'
        }
    }
}
