# DevOps Assignment: AWS EKS, VPC, Terraform, and Node.js API

This project demonstrates a full-stack DevOps workflow using AWS infrastructure, Kubernetes, Terraform, Docker, and a Node.js REST API. It is structured to be production-ready and easily extensible for cloud-native deployments.

## Live Application Endpoint

Your application is deployed and accessible at:

**http://a3e37051cd66b4316b136da20dae7093-1957924916.ap-south-1.elb.amazonaws.com**

### Example API Usage

**Create a message:**
```sh
curl -X POST -H "Content-Type:application/json" http://a3e37051cd66b4316b136da20dae7093-1957924916.ap-south-1.elb.amazonaws.com/messages -d '{"text":"Hi again, World"}'
```

**Delete a message:**
```sh
curl -X DELETE -H "Content-Type:application/json" http://a3e37051cd66b4316b136da20dae7093-1957924916.ap-south-1.elb.amazonaws.com/messages/1
```

---


## Project Structure

```
.
├── .babelrc
├── .env
├── .gitignore
├── .prettierrc
├── .travis.yml
├── docker-compose.yml
├── Dockerfile
├── package.json
├── README.md
├── helm/
│   ├── Chart.yaml
│   ├── out.yaml
│   ├── values.yaml
│   └── templates/
│       ├── _helpers.tpl
│       ├── deployment.yaml
│       ├── hpa.yaml
│       └── service.yaml
├── src/
│   ├── index.js
│   ├── models/
│   │   └── index.js
│   └── routes/
│       ├── index.js
│       ├── message.js
│       ├── session.js
│       └── user.js
├── terraform/
│   ├── eks.tf
│   ├── locals.tf
│   ├── provider.tf
│   ├── terraform.tf
│   ├── versions.tf
│   ├── vpc.tf
│   ├── .terraform.lock.hcl
│   └── .terraform/
└── .github/
    └── workflows/
        ├── docker-build.yml
        └── terraform-ci.yml
```

## Features

- **Node.js REST API**: Located in `src/`, provides endpoints for user, session, and message management.
- **Dockerized**: Includes `Dockerfile` and `docker-compose.yml` for local development and containerization.
- **Kubernetes Deployment**: Helm charts in `helm/` for deploying the API to EKS.
- **Infrastructure as Code**: `terraform/` contains modules and configuration for provisioning AWS VPC, EKS, and related resources.
- **CI/CD**: GitHub Actions workflows for Docker builds and Terraform CI.
- **Prettier & Babel**: Code formatting and ES6+ support.
- **Environment Management**: `.env` for environment variables.

## Getting Started

### Prerequisites

- [Node.js](https://nodejs.org/)
- [Docker](https://www.docker.com/)
- [Terraform](https://www.terraform.io/)
- [AWS CLI](https://aws.amazon.com/cli/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- [Helm](https://helm.sh/)

### 1. Clone the Repository

```sh
git clone <repo-url>
cd devops-assignment-syvora
```

### 2. Environment Setup

- Copy `.env.example` to `.env` and fill in required values.

### 3. Build and Run Locally

```sh
docker-compose up --build
```

The API will be available at `http://localhost:3000`.

### 4. Infrastructure Provisioning

1. Initialize Terraform:

    ```sh
    cd terraform
    terraform init
    ```

2. Plan and apply:

    ```sh
    terraform plan
    terraform apply
    ```

This will provision the VPC, EKS cluster, and supporting AWS resources.

### 5. Deploy to Kubernetes

1. Package and deploy with Helm:

    ```sh
    helm upgrade --install node-api ./helm
    ```

2. Check deployment status:

    ```sh
    kubectl get pods
    ```

## Project Components

- **API Source**: `src/`
- **Helm Charts**: `helm/`
- **Terraform Modules**: `terraform/`
- **CI/CD Workflows**: `.github/workflows/`

## Contributing

1. Fork the repository.
2. Create a feature branch.
3. Commit your changes.
4. Open a pull request.

---

**Note:** Example configurations and modules are for demonstration and learning purposes. For production use, review AWS and Kubernetes best practices.


## Bonus

## Architecture
![alt text](architecture.jpeg)

### Monitoring with Prometheus and Grafana

- **Prometheus**: Deploy Prometheus to your EKS cluster using the [Prometheus Community Helm chart](https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack). This will enable scraping of Kubernetes metrics and your application's custom metrics (if you expose them).
    - Example Helm install:
      ```sh
      helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
      helm repo update
      helm install prometheus prometheus-community/kube-prometheus-stack
      ```
    - **Expose application metrics:**  
      Use a library like [prom-client](https://github.com/siimon/prom-client) in your Node.js app to expose a `/metrics` endpoint.  
      Example:
      ```js
      // In your Node.js app
      const client = require('prom-client');
      const express = require('express');
      const app = express();
      const collectDefaultMetrics = client.collectDefaultMetrics;
      collectDefaultMetrics();
      app.get('/metrics', async (req, res) => {
        res.set('Content-Type', client.register.contentType);
        res.end(await client.register.metrics());
      });
      ```
    - **Configure Prometheus to scrape your app:**  
      Add the following annotations to your Kubernetes deployment or service:
      ```yaml
      metadata:
        annotations:
          prometheus.io/scrape: "true"
          prometheus.io/path: "/metrics"
          prometheus.io/port: "3000"
      ```
      This tells Prometheus to scrape metrics from your application's `/metrics` endpoint.

- **Grafana**: The kube-prometheus-stack includes Grafana by default. Access Grafana via port-forwarding or a LoadBalancer.
    - **Create dashboards:**  
      - Log in to Grafana (default credentials are usually `admin/admin`).
      - Add Prometheus as a data source (if not already present).
      - Import or create dashboards to visualize your application's metrics (e.g., request rate, error rate, latency, custom business metrics).
      - You can use community dashboards or build your own using Prometheus queries.

### Logging with Loki and Promtail

- **Loki**: Deploy Loki to your cluster using the [Grafana Loki Helm chart](https://github.com/grafana/helm-charts/tree/main/charts/loki-stack).
    - Example Helm install:
      ```sh
      helm repo add grafana https://grafana.github.io/helm-charts
      helm repo update
      helm install loki grafana/loki-stack
      ```

- **Promtail**: Promtail is included in the Loki stack and will collect logs from your pods and send them to Loki.

- **Grafana Integration**: Add Loki as a data source in Grafana to visualize and query your logs alongside metrics.

#### References

- [Kube Prometheus Stack Helm Chart](https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack)
- [Grafana Loki Helm Chart](https://github.com/grafana/helm-charts/tree/main/charts/loki-stack)

---
