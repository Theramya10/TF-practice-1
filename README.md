⚡ AZURE MASTER VM | TERRAFORM AUTOMATION
INFRASTRUCTURE AS CODE · MODULAR ARCHITECTURE · DYNAMIC PROVISIONING

<p align="center">
**ENGINEER THE CLOUD. AUTOMATE THE FUTURE.**
</p>

🌐 Project Vision

Azure Master VM — Terraform Modular Infrastructure is an Infrastructure as Code project built with Terraform and the AzureRM provider.

The project provisions Azure infrastructure through reusable child modules. Modules use typed `map(object(...))` inputs, `for_each`, and dynamic blocks where a resource contains repeatable nested configuration. A separate environment root selects and connects only the modules it needs.

The reusable module library covers:

- **Foundation and networking:** Resource Group creation and lookup, VNets, subnets, subnet associations, peering, NSGs, route tables, Public IPs, Private DNS, and Private Endpoints.
- **Network services:** Bastion, Firewall, Firewall Policy, Load Balancer, and Application Gateway.
- **Web security:** Reusable Application Gateway WAF policies with managed OWASP rules.
- **Platform services:** Key Vault, managed identities, RBAC assignments, ACR, AKS, and VMs.
- **Operations:** Log Analytics workspaces and diagnostic settings.

Keep environment-specific values, Terraform state configuration, and deployment pipelines in the consuming environment repository. Pin module sources to released version tags rather than a moving branch. Design philosophy: modular by design, dynamic by default, and explicit about dependencies.
🛰️ Infrastructure Architecture
mermaid
flowchart TD
    A["⚡ ROOT MODULE"] --> B["main.tf"]
    A --> C["variables.tf"]
    A --> D["terraform.tfvars"]
    A --> E["providers.tf"]

    A --> F["for_each + map(object)"]

    F --> G["RG MODULE"]
    F --> H["VNET MODULE"]
    F --> I["SUBNET MODULE"]
    F --> J["NIC MODULE"]
    F --> K["VM MODULE"]

    G --> L["Azure Resource Group"]
    H --> M["Azure Virtual Network"]
    I --> N["Azure Subnet"]
    J --> O["Azure Network Interface"]
    K --> P["Azure Virtual Machine"]

    L --> M
    M --> N
    N --> O
    O --> P

    style A fill:#101827,color:#00E5FF,stroke:#00E5FF
    style F fill:#172554,color:#FFFFFF,stroke:#38BDF8
    style P fill:#052E16,color:#FFFFFF,stroke:#22C55E


<text color="secondary" size="sm">Conceptual architecture: resource dependencies are connected through Terraform resource references and child-module outputs.</text>

🧬 Repository Structure
text
TF-practice-1/
│
├── README.md
│
├── dev/
│   ├── main.tf
│   ├── variables.tf
│   ├── terraform.tfvars
│   ├── outputs.tf
│   └── provides.tf
│
└── module/
    ├── application_gateway/
    ├── acr/
    ├── aks/
    ├── bastion/
    ├── diagnostic_settings/
    ├── firewall/
    ├── firewall_policy/
    ├── identity/
    ├── keyvault/
    ├── load_balancer/
    ├── log_analytics/
    ├── nic/
    ├── nsg/
    ├── peering/
    ├── private_dns_zone/
    ├── private_endpoint/
    ├── public_ip/
    ├── resource_group/
    ├── rg/                     # Look up existing Resource Groups
    ├── role_assignment/
    ├── route_table/
    ├── subnet/
    ├── subnet_association/
    ├── vm/
    ├── vnet/
    └── waf_policy/


Each module owns its resource configuration, typed input variables, outputs, and AzureRM provider requirement. The `dev/` root is still present in this working tree as an example; environment roots and branch-specific caller pipelines are planned for a separate repository.

The GitHub Actions workflow runs formatting and validation checks for `dev/` and `tests/module_validation/` on pull requests. After a push to `main`, its deployment job is gated by the `terraform-dev` GitHub Environment and then plans and applies the dev root. Configure required reviewers and restrict that environment to `main` in repository settings; also protect `main` with required pull requests and the validation check.

The `dev/` example uses a hub-and-spoke layout with symmetric Azure Firewall inspection. The Application Gateway WAF_v2 backend pool targets VM1's private IP directly; a specific route on the Application Gateway subnet sends that backend traffic through Azure Firewall, while its `0.0.0.0/0` route remains pointed to `Internet` for the v2 control plane. VM1 has return routes to the Application Gateway subnet and VM2 through the Firewall; VM2's route back to VM1 also uses the Firewall. Both VM subnets send default egress through the Firewall. Network rules allow only the configured App Gateway-to-VM1 and VM1-to-VM2 ports, plus HTTP/HTTPS egress. Private-to-private Firewall network traffic preserves source IPs, and the NSGs allow the actual source subnet rather than the Firewall subnet. No broad hub CIDR route or Firewall DNAT is used. See [Application Gateway UDR guidance](https://learn.microsoft.com/en-us/azure/application-gateway/configuration-infrastructure#supported-user-defined-routes); Microsoft notes that subnet UDRs can affect backend health reporting and telemetry.

The example listener uses HTTP on port 80 because no TLS certificate or hostname was supplied. Configure HTTPS with a Key Vault-backed certificate before exposing a production workload. The VM administrator passwords are sensitive inputs and must be provided outside `terraform.tfvars`, for example as a JSON map keyed by VM key through `TF_VAR_vm_admin_passwords`.

Terraform provisions the VMs and network path but doesn't install the frontend or backend application. VM1 must serve HTTP on port 80 for the Application Gateway health probe to become healthy; VM2 must listen on the configured backend port (80 by default). Because both VMs are private-only, administrative access must come through a separately deployed Bastion host or an existing VPN/private connection; this dev root doesn't deploy Bastion.

For new Private Endpoint configurations, create the Private DNS zones and VNet links with `private_dns_zone/`, then pass the resulting zone IDs to `private_endpoint/`. The endpoint module retains its inline DNS option for the existing `dev/` example; do not manage the same zone from both modules.

An environment root can consume a released module without copying its source:

```hcl
module "keyvault" {
  source   = "git::https://github.com/<ORG>/<MODULE_REPO>.git//module/keyvault?ref=v1.0.0"
  keyvault = var.keyvault
}
```

Declare and pin the AzureRM provider version in each root. This repository omits `.terraform.lock.hcl` files by project policy; for production environment roots, retaining the lock file is recommended to make provider selections reproducible. Update module tags through reviewed pull requests.

The `terraform-dev` GitHub Environment requires Azure OIDC configuration and the `ARM_CLIENT_ID`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID`, and `VM_ADMIN_PASSWORDS` Actions secrets. Configure a federated identity credential for this repository and environment, and grant the identity the required Azure permissions for both the Terraform state storage account and deployed resources. `VM_ADMIN_PASSWORDS` must be a JSON object keyed by the VM map keys.

⚙️ Technology Stack
Technology	Role
Terraform	Infrastructure provisioning and lifecycle management
Microsoft Azure	Cloud infrastructure platform
AzureRM Provider	Azure resource management
HCL	Declarative infrastructure configuration
for_each	Dynamic creation of module or resource instances
map(object(...))	Typed, structured infrastructure configuration
Root Module	Configuration, provider setup, and orchestration
Child Modules	Reusable Azure resource definitions
Git & GitHub	Version control and project collaboration
🔁 The Power of for_each + Map of Objects

A central objective of this project is to use a structured map of objects instead of repeating similar infrastructure definitions.

For example, a VM configuration can be represented as:

hcl
variable "vms" {
  description = "Azure VM configuration map"

  type = map(object({
    vm_size       = string
    admin_username = string
    subnet_key    = string
  }))
}


Example configuration:

hcl
vms = {
  master = {
    vm_size        = "Standard_B2s"
    admin_username = "azureadmin"
    subnet_key     = "management"
  }

  worker01 = {
    vm_size        = "Standard_B2s"
    admin_username = "azureadmin"
    subnet_key     = "workload"
  }
}


The VM module can then be instantiated dynamically:

hcl
module "vm" {
  source   = "./module/vm"
  for_each = var.vms

  vm_name        = each.key
  vm_size        = each.value.vm_size
  admin_username = each.value.admin_username
}


Illustrative example: The child module's input variables must match the arguments passed by the root module. The complete implementation must also provide the appropriate NIC ID, image settings, and authentication configuration.

Why this pattern matters
Scalability: Add another VM by adding another map entry.
Consistency: Use the same reusable module for multiple instances.
Stable addressing: Terraform identifies instances by their map keys.
Maintainability: Separate infrastructure logic from environment-specific values.
Extensibility: Add typed attributes such as availability zones, tags, or subnet assignments.
🧩 Root Module — The Control Plane

The root module coordinates infrastructure creation and manages the configuration passed into each child module.

File	Responsibility
main.tf	Calls RG, VNet, Subnet, NIC, and VM modules
variables.tf	Declares typed input variables
terraform.tfvars	Supplies environment-specific values
providers.tf	Configures Terraform requirements and AzureRM

The provider configuration should be defined in the root module. Child modules normally inherit the provider configuration from the root, making them reusable across configurations. <Cite refs={["turn700291search2","turn700291search5"]}/>

Example provider configuration:

hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}


Version note: This example uses Terraform 1.5+ and AzureRM 4.x as an illustrative baseline. Verify your installed versions and select a provider constraint compatible with your configuration. Commit .terraform.lock.hcl to preserve the selected provider versions.

📦 Child Modules — The Building Blocks
🏗️ 01. Resource Group Module

Path: module/rg/

Creates the logical Azure container that organizes and manages related resources.

Responsibilities:

Define the resource group name and Azure region.
Apply consistent resource tags.
Expose the resource group name and ID for downstream modules.
🌐 02. Virtual Network Module

Path: module/vnet/

Defines the private network boundary for the workload.

Responsibilities:

Configure the VNet name and address space.
Associate the VNet with the appropriate resource group.
Expose the VNet name and ID.
🔗 03. Subnet Module

Path: module/subnet/

Creates subnet address ranges inside the virtual network.

Responsibilities:

Configure subnet names and address prefixes.
Reference the correct VNet and resource group.
Expose subnet IDs for NIC attachment.
🔌 04. Network Interface Module

Path: module/nic/

Creates network interfaces that connect virtual machines to the Azure virtual network.

Responsibilities:

Configure NIC names and IP settings.
Attach IP configurations to the appropriate subnet.
Expose NIC IDs for VM provisioning.
🖥️ 05. Virtual Machine Module

Path: module/vm/

Defines the compute layer of the infrastructure.

Responsibilities:

Configure VM names, sizes, and operating system images.
Attach the corresponding network interface.
Configure secure authentication.
Expose VM IDs and other useful attributes.

Important: These responsibilities describe the intended design. The actual resource arguments depend on whether your implementation uses Linux or Windows VMs and on the Azure networking and authentication configuration.

🔗 Infrastructure Dependency Flow

The expected dependency chain is:

text
Resource Group
      │
      ▼
Virtual Network
      │
      ▼
Subnet
      │
      ▼
Network Interface
      │
      ▼
Virtual Machine


Terraform determines resource creation order from references between resources and module outputs. If a module needs a resource ID created by another module, expose that ID through an output and pass it into the dependent module.

This avoids hardcoded resource IDs and unnecessary explicit dependencies.

🚀 Deployment Protocol
01 — Authenticate to Azure

Use Azure CLI authentication for local development:

bash
az login
az account show


Confirm that the correct Azure subscription is selected before provisioning resources.

02 — Initialize Terraform
bash
terraform init


Downloads the required providers and initializes the working directory.

03 — Format and Validate
bash
terraform fmt -recursive
terraform validate


Checks configuration formatting and Terraform configuration validity.

04 — Preview the Deployment
bash
terraform plan


Review the proposed infrastructure changes before making them.

If your variables file is literally named terraform.tvvars rather than terraform.tfvars, use:

bash
terraform plan -var-file="terraform.tvvars"


Terraform automatically loads the conventional terraform.tfvars filename, not terraform.tvvars.

05 — Deploy Infrastructure
bash
terraform apply


Review the plan and approve the operation when prompted.

06 — Manage the Lifecycle
bash
terraform plan
terraform output
terraform state list


Use these commands to inspect proposed changes, available outputs, and Terraform-managed resources.

To destroy resources managed by the current configuration:

bash
terraform destroy


Operational safety: Review all planned changes before applying or destroying infrastructure. Azure resources can incur charges, and destruction may permanently remove data.

🔐 Security & Production Readiness

A modern infrastructure workflow should incorporate security from the beginning.

Use Azure CLI authentication, managed identities, or workload identity federation where appropriate.
Never commit passwords, private keys, client secrets, or other credentials to GitHub.
Add terraform.tfvars to .gitignore if it contains sensitive or environment-specific values.
Prefer SSH public keys for Linux VMs or supported Microsoft Entra ID authentication patterns where appropriate.
Use least-privilege Azure RBAC permissions.
Avoid public IP addresses unless explicitly required.
Use remote Terraform state with appropriate access controls, encryption, and locking support.
Pin provider versions and review provider upgrades before applying them.
Use Azure Policy, monitoring, and security controls appropriate to the workload.

Terraform's sensitive = true helps redact values from normal CLI output, but does not by itself prevent secrets from being stored in state files.

📈 Future-Ready Enhancements

Potential next steps for evolving this project toward a production-grade platform:

Remote state: Azure Storage backend with controlled access and state locking.
CI/CD: Automated formatting, validation, plan review, and approved deployment.
Environment isolation: Separate development, staging, and production configurations.
Network security: Network Security Groups, controlled ingress, and private connectivity.
Observability: Azure Monitor, diagnostic settings, and Log Analytics integration.
Governance: Standardized tags, naming conventions, policy enforcement, and cost controls.
Reusable modules: Versioned modules with documented inputs and outputs.
Static analysis: Add tools such as TFLint and Checkov to appropriate validation pipelines.

These are planned enhancements, not features implied to exist in the current configuration.

🎯 Learning Outcomes

By completing this project, you will gain hands-on experience with:

Terraform root and child module architecture.
AzureRM provider configuration.
for_each and strongly typed maps of objects.
Dependency management through module inputs and outputs.
Azure Resource Group, VNet, Subnet, NIC, and VM provisioning.
Terraform initialization, validation, planning, deployment, and state inspection.
Infrastructure security and reusable configuration practices.
🏁 Project Identity

Project: Azure Master VM — Terraform Modular Infrastructure

Cloud Platform: Microsoft Azure

Provider: AzureRM

Architecture: Root Module + Five Child Modules

Core Pattern: for_each + map(object(...))

Infrastructure Layers: Resource Group · VNet · Subnet · NIC · VM

Primary Goal: Scalable, reusable, and maintainable Azure infrastructure provisioning.

<p align="center">

⚡ CODE THE INFRASTRUCTURE. AUTOMATE THE CLOUD. BUILD FOR SCALE. ⚡

</p>

Built for Terraform learning, Azure automation, and cloud engineering skill development.