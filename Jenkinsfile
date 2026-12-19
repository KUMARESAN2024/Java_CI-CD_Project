pipeline {
    agent any

    tools {
        jdk 'Java21'
        maven 'Maven'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        DOCKERHUB_USERNAME = 'kumaresansoundappan'
        IMAGE_NAME = "${DOCKERHUB_USERNAME}/habitapp"
        IMAGE_TAG = "${BUILD_NUMBER}"
        TEST_CONTAINER = "habitapp-test-${BUILD_NUMBER}"
    }

    stages {

        // STEP 1: CHECKOUT

        stage('Checkout') {
            steps {
                echo 'Checking out HabitApp source code'
                checkout scm
            }
        }

        // STEP 2: MAVEN BUILD AND TEST

        stage('Maven Dependency Resolution') {
            steps {
                echo 'Resolving Maven dependencies'
                sh 'mvn -B dependency:resolve'
            }
        }

        stage('Maven Compilation') {
            steps {
                echo 'Compiling Java application'
                sh 'mvn -B clean compile'
            }
        }

        stage('Unit Testing') {
            steps {
                echo 'Executing Java unit tests'
                sh 'mvn -B test'
            }
            post {
                always {
                    junit '**/target/surefire-reports/*.xml'
                }
            }
        }

        stage('Maven Packaging') {
            steps {
                echo 'Packaging Java application'
                sh 'mvn -B package -DskipTests'
            }
        }

        stage('Archive Build Artifact') {
            steps {
                echo 'Archiving generated JAR'
                archiveArtifacts artifacts: 'target/*.jar',
                                 fingerprint: true
            }
        }

        // STEP 3: SONARQUBE ANALYSIS

        stage('SonarQube Analysis') {
            steps {
                echo 'Starting SonarQube code analysis'

                withSonarQubeEnv('SonarQube') {
                    sh '''
                        mvn -B sonar:sonar \
                        -Dsonar.projectKey=habitapp \
                        -Dsonar.projectName=HabitApp
                    '''
                }
            }
        }

        // STEP 3: QUALITY GATE

        stage('Quality Gate') {
            steps {
                echo 'Waiting for SonarQube Quality Gate result'

                timeout(time: 10, unit: 'MINUTES') {
                    script {
                        def qualityGate = waitForQualityGate(
                            abortPipeline: true
                        )

                        echo "Quality Gate Status: ${qualityGate.status}"
                    }
                }
            }
        }

        // STEP 4: DOCKER IMAGE BUILD

        stage('Docker Image Build') {
            steps {
                echo 'Building HabitApp Docker image'

                sh '''
                    docker build \
                    -t ${IMAGE_NAME}:${IMAGE_TAG} \
                    -t ${IMAGE_NAME}:latest .
                '''
            }
        }

        // STEP 4: DOCKER CONTAINER TEST

        stage('Docker Container Test') {
            steps {
                echo 'Testing HabitApp Docker container'

                sh '''
                    docker run -d \
                    --name ${TEST_CONTAINER} \
                    -p 18080:8080 \
                    ${IMAGE_NAME}:${IMAGE_TAG}

                    sleep 15

                    if [ "$(docker inspect -f '{{.State.Running}}' ${TEST_CONTAINER})" != "true" ]; then
                        echo "Docker container failed to start"
                        docker logs ${TEST_CONTAINER}
                        exit 1
                    fi

                    echo "Docker container started successfully"
                    docker logs ${TEST_CONTAINER}
                '''
            }

            post {
                always {
                    sh '''
                        docker rm -f ${TEST_CONTAINER} || true
                    '''
                }
            }
        }

        // STEP 4: DOCKER IMAGE VERIFICATION

        stage('Docker Image Verification') {
            steps {
                echo 'Verifying Docker image'

                sh '''
                    docker images ${IMAGE_NAME}

                    docker image inspect ${IMAGE_NAME}:${IMAGE_TAG} \
                    --format='Configured user: {{.Config.User}}'
                '''
            }
        }

        // STEP 5: DOCKER HUB LOGIN

        stage('Docker Hub Login') {
            steps {
                echo 'Logging into Docker Hub'

                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x

                        echo "$DOCKER_TOKEN" | docker login \
                            --username "$DOCKER_USER" \
                            --password-stdin
                    '''
                }
            }
        }

        // STEP 5: PUSH IMAGE TO DOCKER HUB

        stage('Push Docker Image') {
            steps {
                echo 'Pushing HabitApp image to Docker Hub'

                sh '''
                    docker push ${IMAGE_NAME}:${IMAGE_TAG}
                    docker push ${IMAGE_NAME}:latest
                '''

                echo "Docker image pushed successfully"
                echo "Version: ${IMAGE_NAME}:${IMAGE_TAG}"
                echo "Latest: ${IMAGE_NAME}:latest"
            }
        }
    }

    post {
        success {
            echo 'HabitApp Maven Build, Test, SonarQube, Docker and Docker Hub Pipeline SUCCESS'
        }

        failure {
            echo 'HabitApp Pipeline FAILED'
        }

        always {
            echo 'Jenkins pipeline execution completed'
        }
    }
}
