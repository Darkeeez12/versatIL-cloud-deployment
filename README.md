# VersatIL - Cloud Infrastructure Deployment

This repository contains the source code, containerization instructions, Kubernetes manifests, and Terraform infrastructure-as-code required to deploy the **VersatIL** full-stack web application to Microsoft Azure.

## 🏗 Architecture & Tech Stack

*   **Frontend:** React (Vite) + TailwindCSS, served via Nginx.
*   **Backend:** Go (Gin framework) RESTful API.
*   **Database:** PostgreSQL (Alpine).
*   **Infrastructure:** 
    *   **Terraform:** Provisions the required Azure resources.
    *   **Azure Kubernetes Service (AKS):** Hosts the containerized application.
    *   **Azure Container Registry (ACR):** Stores the Docker images.

## 📁 Repository Structure

```text
.
├── versatIL-frontend/    # React/Vite frontend source code
├── versatIL-backend/     # Go/Gin backend source code
├── docker_frontend/      # Dockerfile and config for the frontend
├── docker_backend/       # Dockerfile for the backend
├── k8s/                  # Kubernetes deployment and service manifests
└── terraform/            # Terraform configurations for Azure
```

## 📋 Prerequisites

Before you begin, ensure you have the following installed on your local machine:
*   [Azure CLI (`az`)](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
*   [Terraform (`terraform`)](https://developer.hashicorp.com/terraform/downloads)
*   [Docker (`docker`)](https://docs.docker.com/get-docker/)
*   [Kubernetes CLI (`kubectl`)](https://kubernetes.io/docs/tasks/tools/)

---

## 🚀 Deployment Guide

Follow these steps sequentially to deploy the application from scratch.

### 1. Authenticate with Azure

First, log in to your Azure account. 
*(Note: For the purpose of this guide, assume the Azure CLI is successfully authenticated and functioning properly, ignoring any specific Subscription ID configuration issues).*

```bash
az login
```

### 2. Provision Infrastructure via Terraform

Use Terraform to automatically create the Resource Group, Virtual Network, Azure Container Registry (ACR), and Azure Kubernetes Service (AKS) cluster.

```bash
cd terraform
terraform init
terraform apply -auto-approve
cd ..
```
> **Note:** Provisioning an AKS cluster usually takes between 5 to 15 minutes. Also, ensure the ACR name (`2702360145versatilacr` defined in `main.tf`) is globally unique in Azure. If it is already taken, you will need to update the name in both `main.tf` and the `k8s/` manifests.

### 3. Build and Push Docker Images

Once the Azure Container Registry is created, authenticate to it, build your Docker images using the specific build contexts, and push them to the cloud.

```bash
# Authenticate Docker to your new Azure Container Registry
az acr login --name 2702360145versatilacr

# Build the Backend Image
docker build -t 2702360145versatilacr.azurecr.io/backend:v1 -f docker_backend/dockerfile versatIL-backend

# Build the Frontend Image
docker build -t 2702360145versatilacr.azurecr.io/frontend:v1 -f docker_frontend/dockerfile versatIL-frontend

# Push the images to ACR
docker push 2702360145versatilacr.azurecr.io/backend:v1
docker push 2702360145versatilacr.azurecr.io/frontend:v1
```

### 4. Deploy to Kubernetes

With the infrastructure running and images hosted in ACR, configure `kubectl` to connect to your cluster and apply the Kubernetes manifests. The Terraform script has already given the AKS cluster `AcrPull` permissions.

```bash
# Get AKS cluster credentials
az aks get-credentials --resource-group versatil-rg --name versatil-aks

# Apply all Kubernetes manifests (Frontend, Backend, Database)
kubectl apply -f k8s/
```

### 5. Access the Application

The frontend service is exposed via an Azure Load Balancer. It may take a minute or two for Azure to assign a Public IP address.

You can monitor the service to retrieve the external IP:

```bash
kubectl get service versatil-frontend-service -w
```

Once the `EXTERNAL-IP` populates, copy and paste that IP address into your web browser to access the live VersatIL application!

## 🧹 Teardown

To avoid incurring unexpected charges, remember to destroy the infrastructure when you are finished testing:

```bash
cd terraform
terraform destroy -auto-approve
```
