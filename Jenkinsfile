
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

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out HabitApp source code'
                checkout scm
            }
        }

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

        // STEP 3: SONARQUBE CODE ANALYSIS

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

        // STEP 3: QUALITY GATE VALIDATION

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
    }

    post {
        success {
            echo 'HabitApp Maven Build, Test and SonarQube Analysis SUCCESS'
        }

        failure {
            echo 'HabitApp Pipeline FAILED'
        }

        always {
            echo 'Jenkins pipeline execution completed'
        }
    }
}
