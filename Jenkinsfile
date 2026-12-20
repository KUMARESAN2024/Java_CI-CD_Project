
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

        // Same repository monitored by Argo CD
        GITHUB_REPO = 'https://github.com/KUMARESAN2024/Java_CI-CD_Project.git'
        DEPLOY_BRANCH = 'main'
        HELM_VALUES = 'habitapp/values.yaml'
    }

    stages {

        // STEP 1: CHECKOUT

        stage('Checkout') {
            steps {
                echo 'Checking out HabitApp source and Helm configuration'

                git branch: "${DEPLOY_BRANCH}",
                    credentialsId: 'github-credentials',
                    url: "${GITHUB_REPO}"

                sh '''
                    set -eu
                    echo "Checked-out repository:"
                    git remote -v
                    echo "Current branch:"
                    git branch --show-current
                    test -f "${HELM_VALUES}"
                '''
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

        // STEP 4: QUALITY GATE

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

        // STEP 5: DOCKER IMAGE BUILD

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

        // STEP 6: DOCKER CONTAINER TEST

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

        // STEP 7: DOCKER IMAGE VERIFICATION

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

        // STEP 8: DOCKER HUB LOGIN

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

        // STEP 9: PUSH IMAGE TO DOCKER HUB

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

        // STEP 10: UPDATE HELM CONFIGURATION

        stage('Update Helm Configuration') {
            steps {
                echo 'Updating Helm values.yaml with new Docker image'

                sh '''
                    set -eu

                    if [ ! -f "${HELM_VALUES}" ]; then
                        echo "ERROR: Helm values.yaml not found: ${HELM_VALUES}"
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

        // STEP 11: COMMIT AND PUSH DEPLOYMENT CHANGE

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

                        test -f "${HELM_VALUES}"

                        git config user.name "Jenkins CI"
                        git config user.email "jenkins@users.noreply.github.com"

                        git add "${HELM_VALUES}"

                        if git diff --cached --quiet; then
                            echo "No Helm configuration changes to commit."
                            exit 0
                        fi

                        git commit -m "Update HabitApp image to ${IMAGE_TAG} [skip ci]"

                        ASKPASS="$WORKSPACE/.git-askpass"
                        trap 'rm -f "$ASKPASS"' EXIT

                        cat > "$ASKPASS" <<'EOF'
#!/bin/sh
case "$1" in
    *Username*) printf '%s\n' "$GIT_USERNAME" ;;
    *Password*) printf '%s\n' "$GIT_TOKEN" ;;
    *) exit 1 ;;
esac
EOF

                        chmod 700 "$ASKPASS"

                        export GIT_ASKPASS="$ASKPASS"
                        export GIT_TERMINAL_PROMPT=0

                        // Fetch latest main branch
                        git fetch origin \
                            "+refs/heads/${DEPLOY_BRANCH}:refs/remotes/origin/${DEPLOY_BRANCH}"

                        // Rebase Jenkins commit on latest remote main
                        git rebase "origin/${DEPLOY_BRANCH}"

                        // Push to the same branch monitored by Argo CD
                        git push origin \
                            "HEAD:refs/heads/${DEPLOY_BRANCH}"

                        echo "Deployment configuration pushed successfully."
                        echo "Repository: ${GITHUB_REPO}"
                        echo "Branch: ${DEPLOY_BRANCH}"
                        echo "Helm values: ${HELM_VALUES}"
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

            Argo CD monitors:
            KUMARESAN2024/Java_CI-CD_Project
            Branch: main
            Path: habitapp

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
