# CI/CD Setup Guide (Phase 5)

## GitHub Actions Setup

### 1. Repository Secrets
Add these secrets in GitHub repository settings:
- `DOCKER_USERNAME`: Your Docker Hub username
- `DOCKER_PASSWORD`: Your Docker Hub password/token

### 2. Update Image Names
In `.github/workflows/ci-cd.yml`, replace:
- `your-username/frontend` with your Docker Hub username
- `your-username/backend` with your Docker Hub username

### 3. Pipeline Features
- **Build & Test**: Runs npm test for both services
- **Security Scan**: Trivy vulnerability scanning
- **Docker Build**: Multi-stage builds with security best practices
- **Deploy**: Updates Kubernetes manifests with new image tags

### 4. SonarQube Integration (Optional)
Add to workflow:
```yaml
- name: SonarQube Scan
  uses: sonarqube-quality-gate-action@master
  env:
    SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
```

### 5. Manual Deployment
For manual deployment after pipeline:
```bash
# Update image tags in manifests
kubectl set image deployment/backend backend=your-registry/backend:latest -n devops-app
kubectl set image deployment/frontend frontend=your-registry/frontend:latest -n devops-app

# Check rollout status
kubectl rollout status deployment/backend -n devops-app
kubectl rollout status deployment/frontend -n devops-app
```