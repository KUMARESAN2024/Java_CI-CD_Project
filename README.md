# Java Application CI/CD Using Jenkins, Maven, SonarQube, Docker, Helm & Argo CD

## Project Overview

This project demonstrates an automated DevOps workflow for deploying a sample Java application using modern CI/CD and GitOps tools.

The application is built using Java and Maven. Jenkins automates the build and testing process, SonarQube performs code quality analysis, and Docker packages the application into a container image.

The container image is stored in a container registry and deployed to Kubernetes using Helm. Argo CD manages continuous deployment by monitoring the Git repository and synchronizing application configurations with the Kubernetes cluster.

## Tech Stack

### Application Development
- Java 21
- Spring Boot
- Maven
- REST API
- HTML, CSS, JavaScript

### DevOps & Cloud Tools
- Git & GitHub – Version control
- Jenkins – CI/CD automation
- Maven – Build management
- SonarQube – Code quality analysis
- JaCoCo – Code coverage
- Docker – Containerization
- Docker Hub – Image registry
- Kubernetes – Container orchestration
- Helm – Package management
- Argo CD – GitOps deployment
- AWS EC2 – Cloud infrastructure
- Ubuntu Linux – Operating system

## Port Configuration

| Component | Port |
|---|---:|
| Jenkins | 8080 |
| Java Application | 8081 |
| Docker Application | 8082 |
| Argo CD | 8083 |
| Helm | 8085 |
| SonarQube | 9000 |

## Application Features

- Sample Java application.
- REST API endpoints.
- Maven-based build process.
- Automated unit testing.
- Code quality analysis.
- Docker image generation.
- Kubernetes deployment.
- Helm-based configuration management.
- GitOps-based continuous deployment.
- Application monitoring and logging.

## Project Architecture

The project follows an automated CI/CD and GitOps architecture.

1. Developer pushes source code to GitHub.
2. Jenkins retrieves the application source code.
3. Maven compiles and builds the application.
4. Unit tests validate application functionality.
5. SonarQube analyzes source code quality.
6. Docker creates the application container image.
7. The image is pushed to a container registry.
8. Jenkins updates the Helm deployment configuration.
9. Updated configuration is committed to GitHub.
10. Argo CD detects repository changes.
11. Argo CD synchronizes the configuration with Kubernetes.
12. Kubernetes deploys and manages application containers.

## CI/CD Workflow

```text
       Developer
           |
           v
         GitHub
           |
           v
      Jenkins (8080)
           |
           v
       Maven Build
           |
           v
       Unit Testing
           |
           v
     SonarQube (9000)
           |
           v
      Docker Build
           |
           v
     Container Registry
           |
           v
      Helm Charts
           |
           v
         GitHub
           |
           v
      Argo CD (8083)
           |
           v
       Kubernetes
           |
           v
     Java Application
```

## Project Structure

```text
Java-CICD-Project/
│
├── src/
│   ├── main/
│   │   ├── java/
│   │   └── resources/
│   │
│   └── test/
│
├── helm-chart/
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── deployment.yaml
│       ├── service.yaml
│       ├── configmap.yaml
│       └── ...
│
├── Dockerfile
├── .dockerignore
├── Jenkinsfile
├── pom.xml
├── sonar-project.properties
└── README.md
```

## Requirements

- Java 21 or higher
- Maven 3.6+
- Git
- Docker
- Jenkins
- SonarQube
- Kubernetes cluster
- kubectl
- Helm
- Argo CD
- AWS EC2 instance

## Local Application Setup

### 1. Clone Repository

```bash
git clone <repository-url>
cd Java-CICD-Project
```

### 2. Build Application

```bash
mvn clean package
```

### 3. Run Application

```bash
java -jar target/application.jar
```

Application URL:

```text
http://localhost:8081
```

## Maven Build & Testing

Maven manages application dependencies, compilation, testing, and packaging.

### Compile Application

```bash
mvn clean compile
```

### Execute Unit Tests

```bash
mvn test
```

### Package Application

```bash
mvn clean package
```

The generated application JAR file is stored inside the `target/` directory.

## SonarQube Code Quality Analysis

SonarQube analyzes application source code to identify potential bugs, vulnerabilities, and code quality issues.

### Start SonarQube

```bash
docker run -d \
--name sonarqube \
-p 9000:9000 \
sonarqube:community
```

Access SonarQube:

```text
http://localhost:9000
```

### Run Code Analysis

```bash
mvn clean verify sonar:sonar \
-Dsonar.host.url=http://localhost:9000 \
-Dsonar.token=YOUR_TOKEN
```

Analysis results can be viewed in the SonarQube dashboard.

## Docker Containerization

Docker packages the Java application and its runtime dependencies into a container image.

### Build Docker Image

```bash
docker build -t sample-app:latest .
```

### Run Docker Container

```bash
docker run -d \
--name sample-app \
-p 8082:8080 \
sample-app:latest
```

Access the containerized application:

```text
http://localhost:8082
```

### Verify Container

```bash
docker ps
```

### View Container Logs

```bash
docker logs sample-app
```

## Container Registry

The container registry stores and manages application images.

### Login

```bash
docker login
```

### Tag Image

```bash
docker tag sample-app:latest \
<dockerhub-username>/sample-app:1
```

### Push Image

```bash
docker push <dockerhub-username>/sample-app:1
```

### Pull Image

```bash
docker pull <dockerhub-username>/sample-app:1
```

Jenkins automates image creation, tagging, and publishing.

## Kubernetes Deployment Using Helm

Helm manages Kubernetes deployment configurations using reusable charts.

### Validate Helm Chart

```bash
helm lint ./helm-chart
```

### Install Application

```bash
helm upgrade --install sample-app ./helm-chart \
--namespace sample-app \
--create-namespace
```

### Check Deployment

```bash
kubectl get pods -n sample-app

kubectl get deployments -n sample-app

kubectl get services -n sample-app
```

### View Application Logs

```bash
kubectl logs -f deployment/sample-app \
-n sample-app
```

### Helm Configuration

The Helm chart manages:

- Kubernetes Deployment.
- Kubernetes Service.
- ConfigMap.
- Secret configuration.
- Resource requests and limits.
- Readiness probes.
- Liveness probes.
- Application image versions.

Port 8085 is reserved for any separately configured Helm-related service. Helm CLI does not require a dedicated listening port.

## GitOps Deployment Using Argo CD

Argo CD manages continuous deployment using GitOps principles.

### Access Argo CD

```text
https://localhost:8083
```

### Port Forwarding

```bash
kubectl port-forward svc/argocd-server \
-n argocd 8083:443
```

Argo CD provides:

- Git repository monitoring.
- Automatic change detection.
- Kubernetes synchronization.
- Application health monitoring.
- Deployment status tracking.
- Self-healing capabilities.

## Jenkins CI/CD Pipeline

Jenkins automates the Continuous Integration process using a Declarative Pipeline.

### Pipeline Stages

1. Checkout
2. Maven Build
3. Unit Test
4. SonarQube Analysis
5. Quality Gate
6. Docker Build
7. Image Versioning
8. Push Image
9. Update Helm Configuration
10. Commit Deployment Changes

### Jenkins Dashboard

```text
http://localhost:8080
```

Jenkins credentials are configured securely using the Jenkins Credentials Manager.

## Jenkins and Argo CD Integration

Jenkins handles Continuous Integration, while Argo CD handles Continuous Deployment.

### Workflow

```text
GitHub
   |
   v
Jenkins
   |
   v
Maven Build & Test
   |
   v
SonarQube
   |
   v
Docker Build
   |
   v
Container Registry
   |
   v
Update Helm Values
   |
   v
Git Repository
   |
   v
Argo CD
   |
   v
Kubernetes
   |
   v
Application
```

Jenkins updates the deployment configuration in GitHub. Argo CD monitors the repository and synchronizes changes with Kubernetes.

Jenkins does not directly deploy the application using kubectl.

## Security Implementation

The project follows basic DevOps security practices:

- Secure credential management.
- No hardcoded passwords or tokens.
- Non-root Docker container execution.
- Kubernetes Secrets for sensitive configuration.
- Controlled container permissions.
- Secure GitHub authentication.
- Restricted Kubernetes access.

## Deployment and Rollback

Kubernetes supports rolling updates and application rollback.

### Check Deployment Status

```bash
kubectl rollout status deployment/sample-app \
-n sample-app
```

### Check Rollout History

```bash
kubectl rollout history deployment/sample-app \
-n sample-app
```

### Rollback Deployment

```bash
kubectl rollout undo deployment/sample-app \
-n sample-app
```

### Helm Rollback

```bash
helm rollback sample-app 1 \
-n sample-app
```

For GitOps deployments, update the Git repository to the intended previous configuration to keep Argo CD synchronized.

## Monitoring and Logging

Kubernetes commands help monitor application health and troubleshoot issues.

### Check Nodes

```bash
kubectl get nodes
```

### Check Pods

```bash
kubectl get pods -n sample-app -o wide
```

### Check Services

```bash
kubectl get svc -n sample-app
```

### Check Resource Usage

```bash
kubectl top pods -n sample-app
```

### View Application Logs

```bash
kubectl logs -f deployment/sample-app \
-n sample-app
```

### Watch Pod Status

```bash
kubectl get pods -n sample-app -w
```

## Learning Outcomes

Through this project, I gained practical experience in:

- Java application build automation.
- Maven dependency and build management.
- Jenkins CI/CD pipeline implementation.
- SonarQube code quality analysis.
- Docker containerization.
- Container registry management.
- Kubernetes orchestration.
- Helm chart development.
- Argo CD GitOps implementation.
- Jenkins and GitHub integration.
- Deployment automation.
- Kubernetes rollback strategies.
- Application monitoring and logging.
- AWS cloud infrastructure management.

## Conclusion

This project demonstrates a complete DevOps workflow for automating Java application deployment using modern CI/CD and GitOps technologies.

By integrating Jenkins, Maven, SonarQube, Docker, Kubernetes, Helm, and Argo CD, the project illustrates how application building, testing, containerization, and deployment can be automated.

It provides practical exposure to cloud-native application deployment, infrastructure management, continuous integration, continuous deployment, and DevOps automation.

---

**Project:** Java Application CI/CD Pipeline

**Application:** Sample Java Application

**GitHub Repository:** `<repository-url>`

**Docker Hub Repository:** `<dockerhub-repository>`

**Application Port:** 8081

**Jenkins Port:** 8080

**Docker Port:** 8082

**Argo CD Port:** 8083

**Helm Reserved Port:** 8085

**SonarQube Port:** 9000
