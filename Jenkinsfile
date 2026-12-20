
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

        GITHUB_REPO = 'https://github.com/Vennilavanguvi/HabitApp.git'
        DEPLOY_BRANCH = 'main'
        HELM_VALUES = 'habitapp/values.yaml'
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
                    set -e

                    docker run -d \
                    --name ${TEST_CONTAINER} \
                    ${IMAGE_NAME}:${IMAGE_TAG}

                    echo "Waiting for application startup..."

                    sleep 20

                    if [ "$(docker inspect -f '{{.State.Running}}' ${TEST_CONTAINER})" != "true" ]; then
                        echo "Docker container failed to start"
                        docker logs ${TEST_CONTAINER}
                        exit 1
                    fi

                    echo "Checking application HTTP response..."

                    docker exec ${TEST_CONTAINER} \
                    bash -c 'for i in {1..10}; do
                        if command -v curl >/dev/null 2>&1; then
                            curl -fsS http://localhost:8080/ && exit 0
                        elif command -v wget >/dev/null 2>&1; then
                            wget -qO- http://localhost:8080/ && exit 0
                        fi
                        sleep 3
                    done
                    exit 1'

                    echo "HabitApp HTTP health check successful"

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
            }
        }

        // STEP 6: UPDATE HELM CONFIGURATION

        stage('Update Helm Configuration') {
            steps {
                echo 'Updating Helm values.yaml with new Docker image'

                sh '''
                    set -e

                    if [ ! -f "${HELM_VALUES}" ]; then
                        echo "ERROR: Helm values.yaml not found"
                        exit 1
                    fi

                    sed -i -E \
                    '/^image:/,/^[^[:space:]#]/ s|^([[:space:]]*tag:[[:space:]]*).*|\\1"'"${IMAGE_TAG}"'"|' \
                    "${HELM_VALUES}"

                    echo "Updated Helm image configuration:"

                    grep -A 3 '^image:' "${HELM_VALUES}"

                    grep -q "tag: \\"${IMAGE_TAG}\\"" "${HELM_VALUES}"

                    echo "Helm image tag updated successfully"
                '''
            }
        }

        // STEP 7: COMMIT AND PUSH DEPLOYMENT CHANGE

        stage('Commit Deployment Change') {
            steps {
                echo 'Committing updated Helm configuration to GitHub'

                withCredentials([
                    usernamePassword(
                        credentialsId: 'github-credentials',
                        usernameVariable: 'GIT_USERNAME',
                        passwordVariable: 'GIT_TOKEN'
                    )
                ]) {
                    sh '''
                        set -eu
                        set +x

                        git config user.name "Jenkins CI"
                        git config user.email "jenkins@example.com"

                        git add "${HELM_VALUES}"

                        if git diff --cached --quiet; then
                            echo "No Helm configuration changes to commit"
                            exit 1
                        fi

                        git commit -m "Update HabitApp image to ${IMAGE_TAG} [skip ci]"

                        ASKPASS="$WORKSPACE/.git-askpass"

                        trap 'rm -f "$ASKPASS"' EXIT

                        cat > "$ASKPASS" <<'EOF'
#!/bin/sh
case "$1" in
    *Username*) printf '%s\\n' "$GIT_USERNAME" ;;
    *Password*) printf '%s\\n' "$GIT_TOKEN" ;;
    *) exit 1 ;;
esac
EOF

                        chmod 700 "$ASKPASS"

                        git fetch "$GITHUB_REPO" \
                            "refs/heads/${DEPLOY_BRANCH}"

                        git rebase "FETCH_HEAD"

                        GIT_ASKPASS="$ASKPASS" \
                        GIT_TERMINAL_PROMPT=0 \
                        git push "$GITHUB_REPO" \
                        HEAD:refs/heads/${DEPLOY_BRANCH}

                        echo "Deployment configuration pushed successfully"
                        echo "Docker image: ${IMAGE_NAME}:${IMAGE_TAG}"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo '''
            ==========================================
            HABITAPP CI PIPELINE SUCCESS!
            ==========================================

            Maven Build: SUCCESS
            Unit Tests: SUCCESS
            SonarQube Analysis: SUCCESS
            Quality Gate: SUCCESS
            Docker Build: SUCCESS
            Docker Container Test: SUCCESS
            Docker Image Verification: SUCCESS
            Docker Hub Push: SUCCESS
            Helm Configuration Update: SUCCESS
            GitHub Deployment Commit: SUCCESS

            Argo CD will detect the GitHub change
            and synchronize the Kubernetes deployment.

            ==========================================
            '''
        }

        failure {
            echo 'HabitApp Pipeline FAILED'
            echo 'Check Jenkins console output for details'
        }

        always {
            echo 'Jenkins pipeline execution completed'
        }
    }
}
