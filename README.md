# 🏗️ AWS Landing Zone with Terraform

A production-grade AWS multi-account landing zone provisioned entirely with Terraform. Implements AWS best practices for Organizations, Service Control Policies, centralized logging, least-privilege IAM, and hub-and-spoke networking.

> **Why this exists:** Every greenfield AWS engagement starts the same way — set up accounts, configure networking, lock down IAM, enable logging. I built this to be a reusable starting point that encodes the lessons I've learned across multiple enterprise and government deployments at Innovative Solutions.

---

## 🏗️ Architecture

```mermaid
flowchart TD
    subgraph Org["AWS Organization"]
        Mgmt[Management Account]
        subgraph OUs["Organizational Units"]
            Core[Core OU]
            Workload[Workload OU]
            Sandbox[Sandbox OU]
        end
        SCP1[SCPs - Core]
        SCP2[SCPs - Workload]
        SCP3[SCPs - Sandbox]
    end

    subgraph Shared["Shared Services - Core OU"]
        LogAcct[Centralized Logging]
        SecAcct[Security Account]
        NetAcct[Network Account]
    end

    subgraph Prod["Production - Workload OU"]
        ProdAcct[Prod Workload Account]
        subgraph VPC["VPC Architecture"]
            PubSub[Public Subnets]
            PrivSub[Private Subnets]
            DBSub[Database Subnets]
        end
    end

    subgraph NonProd["Non-Prod - Workload OU"]
        DevAcct[Dev Workload Account]
        StageAcct[Staging Account]
    end

    Mgmt --> Core
    Mgmt --> Workload
    Mgmt --> Sandbox
    Core --> SCP1
    Workload --> SCP2
    Sandbox --> SCP3
    Core --> LogAcct
    Core --> SecAcct
    Core --> NetAcct
    Workload --> Prod
    Workload --> NonProd
    Prod --> ProdAcct
    ProdAcct --> VPC
    VPC --> PubSub
    VPC --> PrivSub
    VPC --> DBSub
    NonProd --> DevAcct
    NonProd --> StageAcct
```

---

## 🧱 What's Provisioned

### Organization Structure
| Component | Description |
|---|---|
| **AWS Organization** | Root organization with all features enabled |
| **Organizational Units** | Core, Workload, and Sandbox OUs |
| **Service Control Policies** | Guardrails per OU — restrict regions, prevent IAM wildcards, block public S3 |
| **Account Factory** | Automated account provisioning via Terraform |

### Core Accounts (Core OU)
| Account | Purpose |
|---|---|
| **Logging** | Centralized CloudTrail, Config, and S3 access logs |
| **Security** | GuardDuty delegated admin, Security Hub, Macie |
| **Network** | Transit Gateway hub, shared VPCs, DNS resolution |

### Networking (per workload account)
| Component | Configuration |
|---|---|
| **VPC** | /16 CIDR with 3-tier subnet architecture |
| **Public Subnets** | /22 — ALBs, NAT Gateways, Bastion hosts |
| **Private Subnets** | /22 — Application compute (EKS, ECS, EC2) |
| **Database Subnets** | /24 — RDS, ElastiCache, no internet route |
| **Transit Gateway** | Hub-and-spoke connectivity between accounts |
| **Flow Logs** | VPC Flow Logs to centralized logging account |

### Security Baseline (all accounts)
| Control | Implementation |
|---|---|
| **IAM Password Policy** | Minimum 14 chars, MFA required, 90-day rotation |
| **Public Access Block** | S3 Block Public Access enabled org-wide |
| **Default EBS Encryption** | Enabled at the account level |
| **AWS Config** | Conformance packs for CIS benchmarks |
| **CloudTrail** | Organization trail to logging account |

---

## 📁 Repository Structure

```
aws-landing-zone-tf/
├── main.tf                          # Root module orchestration
├── variables.tf                     # Global input variables
├── outputs.tf                       # Root outputs
├── terraform.tfvars.example         # Variable template
├── modules/
│   ├── organization/                # AWS Organization + OUs + SCPs
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── policies/
│   │       ├── core_scp.json        # Core OU guardrails
│   │       ├── workload_scp.json.tpl # Workload OU guardrails
│   │       └── sandbox_scp.json.tpl  # Sandbox OU guardrails
│   ├── accounts/                    # Account provisioning
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── networking/                  # VPC, subnets, TGW, route tables
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── security/                    # IAM policies, Config, GuardDuty
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── logging/                     # Centralized CloudTrail + S3 logs
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── .github/
│   └── workflows/
│       ├── plan.yml                 # Terraform plan on PRs
│       └── apply.yml               # Terraform apply on merge to main
├── .gitignore
└── README.md
```

---

## 🚀 Quick Start

### Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.5
- AWS CLI with credentials for the management account
- AWS Organization already created (or let Terraform create it)
- S3 bucket + DynamoDB table for remote state

### Deploy

1. **Clone the repo**
   ```bash
   git clone https://github.com/hotcoffey/aws-landing-zone-tf.git
   cd aws-landing-zone-tf
   ```

2. **Set variables**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit with your account IDs, CIDR ranges, and region preferences
   ```

3. **Initialize and plan**
   ```bash
   terraform init
   terraform plan
   ```

4. **Apply**
   ```bash
   terraform apply
   ```

---

## 🔄 CI/CD Pipeline

| Workflow | Trigger | Action |
|---|---|---|
| `plan.yml` | Pull Request to `main` | Runs `terraform plan` and comments the result on the PR |
| `apply.yml` | Push to `main` | Runs `terraform apply -auto-approve` |

Both workflows use **OIDC authentication** — no long-lived AWS credentials in GitHub.

---

## 🔒 Security Highlights

- **Least-privilege SCPs** — every OU has guardrails preventing privilege escalation, public resource exposure, and unapproved regions
- **No `*:*` IAM policies** — all roles use scoped actions and resource ARNs
- **Centralized logging** — all CloudTrail events and VPC Flow Logs land in a single logging account
- **Encryption everywhere** — default EBS encryption, S3 SSE-S3 or SSE-KMS, TLS in transit
- **No secrets in code** — all sensitive values via `.tfvars` (gitignored) or AWS Secrets Manager

---

## 💡 What I Learned

- **SCPs are not IAM policies.** SCPs act as permission boundaries, not grants. An SCP can only restrict — it never grants access. This distinction trips up a lot of people and leads to overly permissive policies that don't actually protect anything.
- **Account factory velocity matters.** The biggest win of a landing zone isn't the security — it's the speed. When a new team needs an AWS account, you can provision one with all the right networking, logging, and guardrails in under 15 minutes instead of weeks of manual setup.
- **Transit Gateway route tables are the real firewall.** The TGW route table design determines which accounts can talk to each other. Getting this right early saves painful network refactors later.
- **Remote state is non-negotiable.** Local state works for demos. For anything shared or production, S3 + DynamoDB locking prevents corruption and enables team collaboration.

---

## 📄 License

MIT — use this as a foundation for your own AWS landing zone!

---

> 🔗 **See also:** [serverless-portfolio](https://github.com/hotcoffey/serverless-portfolio) — a simpler Terraform project showing S3 + CloudFront deployment
