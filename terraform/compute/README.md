# Compute (BANKKIM-11 onwards)

Servers for the BankApp, in **eu-west-3**. Separate Terraform state from the network
(`compute/terraform.tfstate`) to reduce the blast radius: server changes can't break the VPC.

Network values (subnets, security groups, key pair) are read from the network state
with `terraform_remote_state`; nothing is copied by hand.

## What it creates
- **Bastion host** (`bankappkim-bastion`): Amazon Linux 2023, t3.micro, public subnet 1
- **IAM role + instance profile** (`bankappkim-ec2-ssm-role`) for SSM Session Manager

## Prerequisites
- `terraform/network` applied (this folder reads its outputs)
- SSH key at `~/.ssh/bankappkim` (permissions 600)
- Your current IP in `terraform/network/terraform.tfvars`

## Deploy
```bash
cd terraform/compute
terraform init -backend-config=backend.hcl
terraform fmt -check
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```
Wait about 2 minutes after apply: the user data script patches the OS and restarts SSH.

## Bastion hardening
| Control | How |
|---|---|
| Restricted SSH source | bastion SG: port 22 from the admin IP `/32` only (validated in Terraform) |
| Key-only login | ed25519 key; `PasswordAuthentication no`, `KbdInteractiveAuthentication no` |
| No root login | `PermitRootLogin no` |
| Key never on the bastion | `AllowAgentForwarding no`; use ProxyJump instead |
| Brute-force limits | `MaxAuthTries 3`, `LoginGraceTime 30`, idle timeout ~10 min |
| Audit logging | `LogLevel VERBOSE` (records the key fingerprint per login); SSM sessions logged in CloudTrail |
| Metadata protection | IMDSv2 required (`http_tokens = "required"`) |
| Disk | encrypted gp3 root volume |
| Patching | `dnf update` at first boot |
| Open ports | only sshd on 22 |

Hardening is applied by `bastion-userdata.sh` (`/etc/ssh/sshd_config.d/00-bastion-hardening.conf`,
named `00-` because sshd uses the first value it reads).

## How to connect
**SSH to the bastion**
```bash
ssh -i ~/.ssh/bankappkim ec2-user@<BASTION_IP>
```
Get the IP with `terraform output bastion_public_ip`.

**SSH to a private server through the bastion (ProxyJump)**
```bash
ssh -i ~/.ssh/bankappkim -J ec2-user@<BASTION_IP> ec2-user@<PRIVATE_IP>
```
The private key stays on the laptop; the bastion only forwards the connection.

**SSM Session Manager (no SSH, no open port, no IP rule)**
AWS console → EC2 → Instances → select the instance → Connect → Session Manager → Connect.

## If your IP changes
SSH times out. Update `bastion_ssh_cidr` in `terraform/network/terraform.tfvars`
(`curl -s https://checkip.amazonaws.com`), then in `terraform/network`:
`terraform plan -out=tfplan` → `terraform apply tfplan`. SSM still works while SSH is locked out.

## Verification tests
| # | Test | Command | Expected |
|---|---|---|---|
| 1 | Key login | `ssh -i ~/.ssh/bankappkim ec2-user@<BASTION_IP>` | Logged in |
| 2 | Hardening active | `sudo sshd -T \| grep -Ei "passwordauthentication\|permitrootlogin\|..."` | all `no`, `maxauthtries 3`, `loglevel VERBOSE` |
| 3 | Open ports | `sudo ss -tulpn` | only sshd on 22 (others localhost / DHCP client) |
| 4 | Login logged | `sudo journalctl -u sshd \| grep Accepted` | user, source IP, key fingerprint |
| 5 | IMDSv2 | `curl -s -o /dev/null -w "%{http_code}" http://169.254.169.254/latest/meta-data/` | `401` |
| 6 | Password refused | `ssh -o PubkeyAuthentication=no -o PreferredAuthentications=password ec2-user@<BASTION_IP>` | `Permission denied (publickey,...)` |
| 7 | SSM | `aws ssm describe-instance-information` | Ping `Online` |
| 8 | Bastion → private server | ProxyJump command above | *(tested once the first private server exists)* |

## Design decisions
- **Separate state from the network:** smaller blast radius; network outputs read via remote state.
- **AMI from the SSM parameter** (latest AL2023), with `ignore_changes = [ami]` so new AMI releases don't rebuild the bastion.
- **Bastion and SSM:** the ticket requires a bastion, and Ansible/Jenkins use SSH. SSM is enabled as the alternative
  (no inbound port, IAM-controlled, CloudTrail-logged). In production, SSM-only would be preferred.
- **Single bastion, no Elastic IP:** cost. The public IP changes if the instance is stopped; use `terraform output`.

## Destroy
```bash
terraform plan -destroy -out=destroy.tfplan   # review
terraform apply destroy.tfplan
```
Destroy compute **before** network (security groups in use can't be deleted).