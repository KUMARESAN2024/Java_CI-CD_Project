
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
    }

    post {
        success {
            echo 'HabitApp Maven Build and Test SUCCESS'
        }

        failure {
            echo 'HabitApp Maven Build or Test FAILED'
        }

        always {
            echo 'Jenkins pipeline execution completed'
        }
    }
}
