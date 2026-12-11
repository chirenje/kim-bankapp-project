# Network infrastructure (BANKKIM-3)

Terraform for the BankApp network in **eu-west-3 (Paris)**.

## What it creates
- VPC `172.16.0.0/16` (DNS enabled)
- 2 public subnets (172.16.1.0/24, 172.16.2.0/24) and 2 private subnets (172.16.3.0/24, 172.16.4.0/24) across eu-west-3a / 3b
- Internet gateway; public route table (0.0.0.0/0 → IGW)
- Elastic IP + NAT gateway in public subnet 1; private route table (0.0.0.0/0 → NAT)
- 8 security groups (SG chain: internet → ALB → app → RDS; admin IP → bastion → servers)
- EC2 key pair (public key only)

## Prerequisites
- Terraform >= 1.10, AWS CLI, profile `kim-bankapp` (`export AWS_PROFILE=kim-bankapp`)
- State bucket created once by `terraform/bootstrap`
- SSH key: `ssh-keygen -t ed25519 -f ~/.ssh/bankappkim -C "bankappkim"`
- `cp terraform.tfvars.example terraform.tfvars` and set your IP (`curl -s https://checkip.amazonaws.com`)

## Deploy
```bash
cd terraform/network
terraform init -backend-config=backend.hcl
terraform fmt -check
terraform validate
terraform plan -out=tfplan     # review before applying
terraform apply tfplan
```

## Files
| File | Contents |
|---|---|
| providers.tf | Terraform/provider versions, S3 backend, default tags |
| backend.hcl | Remote state settings (S3, native locking) |
| variables.tf | Inputs (region, CIDRs, admin IP, key path) |
| vpc.tf, subnets.tf, igw.tf, nat.tf, routes.tf | Network |
| security_groups.tf | All security groups |
| keypair.tf | EC2 key pair |
| outputs.tf | IDs used by later modules |

## Inputs
(list the variables: name, purpose, default)

## Outputs
(paste `terraform output` with the account-specific values removed, or just list the names and what each is for)

## Dependencies (build order)
VPC → subnets + IGW → public route table → EIP → NAT → private route table → security groups → key pair.
Terraform works this out from references; `depends_on` is used only where the dependency is hidden (EIP/NAT need the IGW).

## Controlled destroy procedure
**Cost saving (NAT is ~$1/day):** destroy only the NAT and EIP when idle
```bash
terraform plan -destroy -target=aws_nat_gateway.main -target=aws_eip.nat -out=destroy.tfplan
terraform apply destroy.tfplan
# later: terraform plan -out=tfplan && terraform apply tfplan   (recreates them)
```
**Full teardown:** destroy in reverse order: app/servers first, then network, bootstrap never
```bash
terraform plan -destroy -out=destroy.tfplan   # review the list
terraform apply destroy.tfplan
```
- The state bucket (`terraform/bootstrap`) has `prevent_destroy` and is kept on purpose; it holds the state history.
- Security groups in use by servers can't be deleted, so destroy the servers first.

## Troubleshooting
- `no such host` on sts/s3: DNS problem, so retry or set DNS to 1.1.1.1
- `Saved plan is stale`: state changed after the plan, so run `plan -out=tfplan` again
- `Error acquiring the state lock`: check no other run is active, then `terraform force-unlock <ID>`