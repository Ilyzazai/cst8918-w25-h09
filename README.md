# CST8918 H09 – Azure Kubernetes Service with Terraform

## Student Information

**Student:** Ilyas Zazai  
**Course:** CST8918 – DevOps: Infrastructure as Code  
**Lab:** Hybrid H09 – Azure Kubernetes Service Cluster with Terraform

---

## Project Overview

This project demonstrates how to provision an Azure Kubernetes Service (AKS) cluster using Terraform and deploy a multi-tier containerized application using Kubernetes manifests.

The infrastructure and deployment include:

- A new Azure resource group
- An Azure Kubernetes Service cluster
- An automatically scaling Kubernetes node pool
- A system-assigned managed identity
- Terraform kubeconfig output
- A RabbitMQ message broker
- An order service
- A product service
- A Vue-based store frontend
- An Azure public LoadBalancer

The application was deployed successfully and verified through its public IP address.

---

## Project Objectives

The objectives of this project were to:

1. Define an AKS cluster using Terraform.
2. Create the cluster in a new Azure resource group.
3. Configure cluster autoscaling between one and three nodes.
4. Use the `Standard_B2s` virtual machine size.
5. Configure a system-assigned managed identity.
6. output the AKS kubeconfig as a sensitive Terraform value.
7. Connect to the cluster using `kubectl`.
8. Deploy a multi-tier application to Kubernetes.
9. Expose the frontend using an Azure LoadBalancer.
10. Verify that the application is accessible over HTTP.

---

## Technologies Used

| Technology | Purpose |
|---|---|
| Microsoft Azure | Cloud platform hosting the infrastructure |
| Terraform | Provisioning the Azure resource group and AKS cluster |
| AzureRM provider | Terraform integration with Azure |
| Azure Kubernetes Service | Managed Kubernetes platform |
| Kubernetes | Container orchestration and application deployment |
| kubectl | Kubernetes cluster management |
| RabbitMQ | Message broker for application orders |
| Azure Load Balancer | Public access to the store frontend |
| Git and GitHub | Source control and project documentation |

---

## Architecture

```text
                            Internet
                                |
                                v
                    Azure Public Load Balancer
                                |
                                v
                         Store Frontend
                         Vue Application
                           /          \
                          /            \
                         v              v
              Product Service     Order Service
                                        |
                                        v
                                     RabbitMQ
```

### Infrastructure flow

```text
Terraform Configuration
          |
          v
Azure Resource Group
          |
          v
Azure Kubernetes Service
          |
          v
Kubernetes Node Pool
          |
          v
Kubernetes Deployments and Services
          |
          v
Public Store Application
```

---

## AKS Configuration

The AKS cluster was created with the following settings:

| Setting | Configuration |
|---|---|
| Resource group | `rg-cst8918-h09-ilyas` |
| AKS cluster | `aks-cst8918-h09-ilyas` |
| Azure region | Canada Central |
| Node pool name | `default` |
| Initial node count | 1 |
| Minimum nodes | 1 |
| Maximum nodes | 3 |
| Autoscaling | Enabled |
| Virtual machine size | `Standard_B2s` |
| Managed identity | System-assigned |
| Kubernetes version | Latest supported version selected by Azure |
| AKS pricing tier | Free |
| Frontend service | LoadBalancer |

---

## Project Structure

```text
.
├── evidence/
│   └── deployment-verification.txt
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
├── outputs.tf
├── variables.tf
├── sample-app.yaml
└── README.md
```

Files containing credentials, Terraform state, generated plans and local kubeconfig data are excluded from Git.

---

## Terraform Configuration

### `main.tf`

The `main.tf` file configures the AzureRM provider and creates the Azure infrastructure.

The resource group is created with:

```hcl
resource "azurerm_resource_group" "app" {
  name     = "rg-cst8918-h09-ilyas"
  location = var.location
}
```

The AKS cluster uses a system-assigned managed identity:

```hcl
identity {
  type = "SystemAssigned"
}
```

The default node pool has autoscaling enabled:

```hcl
default_node_pool {
  name                 = "default"
  node_count           = 1
  min_count            = 1
  max_count            = 3
  auto_scaling_enabled = true
  vm_size              = "Standard_B2s"
}
```

### `variables.tf`

This file defines configurable values such as:

- Azure subscription ID
- Azure deployment location

The subscription ID is supplied through a local `terraform.tfvars` file that is excluded from Git.

### `outputs.tf`

The kubeconfig is returned as a sensitive Terraform output:

```hcl
output "kube_config" {
  value     = azurerm_kubernetes_cluster.app.kube_config_raw
  sensitive = true
}
```

Marking it as sensitive prevents Terraform from displaying the complete kubeconfig directly in normal terminal output.

### `sample-app.yaml`

The Kubernetes manifest defines:

- Four deployments
- Four services
- A RabbitMQ configuration map
- Resource requests and limits
- Internal ClusterIP services
- One public LoadBalancer service

---

## Implementation Steps

### 1. Verify Azure authentication

```bash
az account show --output table
```

Required Azure resource providers were registered:

```bash
az provider register \
  --namespace Microsoft.ContainerService \
  --wait

az provider register \
  --namespace Microsoft.Compute \
  --wait

az provider register \
  --namespace Microsoft.Network \
  --wait
```

---

### 2. Format the Terraform files

```bash
terraform fmt -recursive
```

This applies Terraform's standard formatting conventions.

---

### 3. Initialize Terraform

```bash
terraform init
```

Terraform downloaded the AzureRM provider and created the dependency lock file:

```text
.terraform.lock.hcl
```

---

### 4. Validate the configuration

```bash
terraform validate
```

Successful result:

```text
Success! The configuration is valid.
```

---

### 5. Create the Terraform plan

```bash
terraform plan -out=tfplan
```

The plan showed:

```text
Plan: 2 to add, 0 to change, 0 to destroy.
```

The two managed Terraform resources were:

```text
azurerm_resource_group.app
azurerm_kubernetes_cluster.app
```

---

### 6. Provision the Azure infrastructure

```bash
terraform apply -auto-approve tfplan
```

Successful result:

```text
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

The AKS cluster took several minutes to provision.

---

### 7. Save the kubeconfig

The sensitive Terraform output was saved to a local file:

```bash
terraform output -raw kube_config > kubeconfig
chmod 600 kubeconfig
```

The kubeconfig file was then selected for `kubectl`:

```bash
export KUBECONFIG="$PWD/kubeconfig"
```

The local `kubeconfig` file is excluded from Git because it contains cluster authentication and connection data.

---

### 8. Verify cluster connectivity

```bash
kubectl get nodes
```

The AKS worker node returned the `Ready` status:

```text
NAME                              STATUS
aks-default-39718125-vmss000000   Ready
```

This confirmed that `kubectl` was connected to the Terraform-created AKS cluster.

---

## Application Deployment

The sample application was deployed with:

```bash
kubectl apply -f sample-app.yaml
```

The deployment created:

```text
deployment.apps/rabbitmq
configmap/rabbitmq-enabled-plugins
service/rabbitmq
deployment.apps/order-service
service/order-service
deployment.apps/product-service
service/product-service
deployment.apps/store-front
service/store-front
```

---

## Kubernetes Components

### RabbitMQ

RabbitMQ provides messaging between the application's services.

It is exposed internally using a `ClusterIP` service on:

- Port `5672` for AMQP messaging
- Port `15672` for RabbitMQ management

### Order service

The order service processes customer orders and sends order information to RabbitMQ.

The service connects to RabbitMQ using Kubernetes DNS:

```text
rabbitmq:5672
```

An init container waits for RabbitMQ to become available before the main order-service container starts.

### Product service

The product service provides product information to the frontend.

It is available internally on:

```text
product-service:3002
```

### Store frontend

The frontend communicates with:

```text
http://order-service:3000/
http://product-service:3002/
```

It is exposed externally through a Kubernetes service of type:

```yaml
type: LoadBalancer
```

Azure assigned a public IP address to this service.

---

## Deployment Verification

### Verify deployments

```bash
kubectl get deployments
```

Expected result:

```text
NAME              READY
order-service     1/1
product-service   1/1
rabbitmq          1/1
store-front       1/1
```

### Verify pods

```bash
kubectl get pods
```

The active application pods reached the `Running` state:

```text
order-service     1/1   Running
product-service   1/1   Running
rabbitmq          1/1   Running
store-front       1/1   Running
```

A temporary `Completed` pod was visible during the rolling update. This was an old replica being replaced and was not an active deployment failure.

### Verify services

```bash
kubectl get services
```

The application services included:

```text
order-service     ClusterIP
product-service   ClusterIP
rabbitmq          ClusterIP
store-front       LoadBalancer
```

The `ClusterIP` services are accessible only inside the Kubernetes cluster.

The `store-front` LoadBalancer provides external access to the application.

---

## HTTP Verification

The external IP was retrieved dynamically:

```bash
EXTERNAL_IP=$(kubectl get service store-front \
  -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

echo "Application URL: http://$EXTERNAL_IP"
```

The application was tested with:

```bash
curl -I --max-time 20 "http://$EXTERNAL_IP"
```

Successful response:

```text
HTTP/1.1 200 OK
Server: nginx
Content-Type: text/html
```

This confirmed that:

- The Azure LoadBalancer was working.
- The frontend container was running.
- Kubernetes networking was functioning.
- The application was accessible over the internet.

---

## Troubleshooting Performed

### Problem 1: Invalid `terraform.tfvars` string

The original variable file had a missing closing quotation mark:

```text
Error: Invalid multi-line string
Error: Unterminated template string
```

It was corrected using:

```bash
printf 'subscription_id = "%s"\n' \
"$(az account show --query id --output tsv | tr -d '\r')" \
> terraform.tfvars
```

After correction, Terraform initialization, validation and planning succeeded.

### Problem 2: Order service entered an error state

The original Kubernetes manifest used changing `latest` image tags.

The order-service container repeatedly restarted and entered a backoff state:

```text
Back-off restarting failed container order-service
```

The Azure sample application images were pinned to the stable `2.2.0` version:

```bash
sed -i 's#:latest#:2.2.0#g' sample-app.yaml
```

The updated configuration was applied:

```bash
kubectl apply -f sample-app.yaml
```

The Kubernetes deployments performed rolling updates, and all active pods reached the `Running` state.

### Verify rollout completion

```bash
kubectl rollout status deployment/rabbitmq --timeout=10m
kubectl rollout status deployment/order-service --timeout=10m
kubectl rollout status deployment/product-service --timeout=10m
kubectl rollout status deployment/store-front --timeout=10m
```

---

## Security and Repository Protection

The following local or sensitive files are excluded through `.gitignore`:

```text
.terraform/
*.tfstate
*.tfstate.*
terraform.tfvars
tfplan
kubeconfig
crash.log
```

These exclusions are important because:

- `terraform.tfvars` contains the subscription ID.
- Terraform state can contain sensitive infrastructure information.
- `kubeconfig` contains cluster access information.
- `.terraform/` contains downloaded provider files.
- `tfplan` is a generated execution-plan file.

The dependency lock file is committed because it records the selected provider versions:

```text
.terraform.lock.hcl
```

---

## Useful Commands

### Terraform

```bash
terraform fmt -recursive
terraform init
terraform validate
terraform plan
terraform apply
terraform state list
terraform output
terraform destroy
```

### Kubernetes

```bash
kubectl get nodes
kubectl get deployments
kubectl get pods
kubectl get services
kubectl describe pod <pod-name>
kubectl logs <pod-name>
kubectl apply -f sample-app.yaml
kubectl rollout status deployment/<deployment-name>
```

---

## Cleanup

The Azure resources should be removed after the work has been verified and submitted to avoid continued charges.

Delete the Terraform-managed infrastructure with:

```bash
terraform destroy -auto-approve
```

The Kubernetes workloads and Azure LoadBalancer are removed when the AKS cluster and resource group are destroyed.

The destruction can be verified with:

```bash
terraform state list
```

An empty result means Terraform no longer manages any deployed resources.

---

## Final Result

This project successfully demonstrated the complete infrastructure and application workflow:

```text
Terraform code
      |
      v
Terraform validation and planning
      |
      v
Azure resource group and AKS cluster
      |
      v
Terraform kubeconfig output
      |
      v
kubectl cluster connection
      |
      v
Kubernetes application deployment
      |
      v
Azure public LoadBalancer
      |
      v
HTTP 200 application response
```

The completed project shows how Terraform and Kubernetes can be combined to provision, configure, deploy and validate a cloud-native application on Microsoft Azure.
