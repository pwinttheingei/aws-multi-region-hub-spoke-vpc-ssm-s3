# Multi-Region Hub-and-Spoke AWS VPC Architecture with Private SSM & S3 Connectivity

## Overview

This repository provisions a private, zero-public-IP multi-region **Hub-and-Spoke AWS VPC architecture** spanning **Asia Pacific (Singapore) (`ap-southeast-1`)** and **Asia Pacific (Tokyo) (`ap-northeast-1`)** using Terraform. Private spoke EC2 instances boot from a custom Ubuntu image (`owner_id = 597869553021`), resolve AWS service endpoints privately through **Route 53 Private Hosted Zones (PHZs)** and **VPC Interface Endpoints**, retrieve/install `amazon-ssm-agent` over **VPC Peering** (including cross-region peering from Tokyo Spoke to Singapore Hub), and are managed securely via **AWS Systems Manager (SSM) Session Manager**.

### Key Architectural Highlights

* **Zero Public Exposure:** Spoke EC2 instances reside in private subnets without public IP addresses, internet gateways, or NAT gateways.
* **Hub-and-Spoke Peering:** Intra-region peering connects Singapore Spoke (`172.16.0.0/16`) to Singapore Hub (`10.1.0.0/16`), while cross-region peering (`pcx-0b311073788f7e10b`) connects Tokyo Spoke (`172.17.0.0/16`) to Singapore Hub (`10.1.0.0/16`) alongside Tokyo Hub (`192.168.0.0/16`).
* **Private DNS & Endpoints:** Route 53 PHZs map service DNS names (`s3`, `ssm`, `ssmmessages`, `ec2messages`) to Interface VPC Endpoint ENIs in the hub (`10.1.1.0/24`), stripping wildcard prefixes (`*.`) from alias targets so Route 53 does not emit octal-escaped `\052.` records.
* **Least-Privilege Security Groups:** Hub and spoke security groups enforce `TCP/443` traffic flows for endpoint communication and cross-region S3/SSM access.

---

## Architecture & Workflow Diagrams

### 1. Multi-Region Hub-and-Spoke Topology

```text
+---------------------------------------------------------------------------------------------------+
|                                   TOKYO REGION (ap-northeast-1)                                   |
|                                                                                                   |
|  +-------------------------------------------+           +-------------------------------------+  |
|  | Tokyo Spoke VPC                           |           | Tokyo Hub VPC                       |  |
|  | VPC ID:  vpc-0be8bd47f33aa3db1            |           | VPC ID:  vpc-0c67a29efc0bbbef8      |  |
|  | CIDR:    172.17.0.0/16                    |           | CIDR:    192.168.0.0/16             |  |
|  |                                           |           |                                     |  |
|  |  Private Subnet: subnet-0808cff507585e876 |           |  Private Subnet:                    |  |
|  |   EC2: i-073cf58e405248449               |           |   subnet-05c616faa7d93c357          |  |
|  |   Private IP: 172.17.1.51                 |           |                                     |  |
|  |   SG: tokyo-spoke-sg                      |           |  PHZs: ec2_messages, ssm,           |  |
|  |       (sg-01f5539cc4acf0725)              |           |        ssm_messages                 |  |
|  +-------------------------------------------+           +-------------------------------------+  |
+---------------------------------------------------------------------------------------------------+
                         ||                                                    ^
                         || Cross-Region VPC Peering: pcx-0b311073788f7e10b  |
                         || Outbound TCP 443 (Tokyo Spoke -> Singapore Hub)   | Cross-Region /
                         \/                                                  | Peering Routes
+---------------------------------------------------------------------------------------------------+
|                                   SINGAPORE REGION (ap-southeast-1)                               |
|                                                                                                   |
|  +-------------------------------------------+   Peering  +-------------------------------------+  |
|  | Singapore Spoke VPC                       | <========> | Singapore Hub VPC                   |  |
|  | VPC ID:  vpc-0cd944fef6eb5cd73            | pcx-0eca1  | VPC ID:  vpc-0bd445fd5aeca3825      |  |
|  | CIDR:    172.16.0.0/16                    | 6883729b4  | CIDR:    10.1.0.0/16                |  |
|  |                                           | cd7        |                                     |  |
|  |  Private Subnet: subnet-022db47bfb217d380 |            |  Private Subnet:                    |  |
|  |   EC2: i-0311da7b6278bf059               |            |   subnet-028efa4084d87cd75          |  |
|  |   Private IP: 172.16.1.62                 |            |   SG: singapore-hub-sg              |  |
|  |   SG: singapore-spoke-sg                  |            |       (sg-097604f8fddf5500c)        |  |
|  |       (sg-072d78b21b10fd812)              |            |                                     |  |
|  +-------------------------------------------+            |  Interface VPC Endpoints (10.1.1.x):|  |
|                                                           |   - S3           (10.1.1.193)       |  |
|                                                           |   - SSM          (10.1.1.231)       |  |
|                                                           |   - SSM Messages (10.1.1.246)       |  |
|                                                           |   - EC2 Messages (10.1.1.165)       |  |
|                                                           |                                     |  |
|                                                           |  Route 53 PHZs:                     |  |
|                                                           |   - S3: Z016941320IYCWW5RTYTP       |  |
|                                                           |   - SSM: Z0046628CPSU6LBMJZ5O       |  |
|                                                           |   - SSMMsg: Z01694882LQDUUKIWDABC   |  |
|                                                           |   - EC2Msg: Z00475893E6J57PZMY6Q4   |  |
|                                                           +-------------------------------------+  |
+---------------------------------------------------------------------------------------------------+



## End-to-End Workflow / လုပ်ငန်းစဉ် အဆင့်ဆင့်

1. **VPC & Private Subnet Provisioning:** Creates Hub and Spoke VPCs (`singapore-hub` `10.1.0.0/16`, `singapore-spoke` `172.16.0.0/16`, `tokyo-hub` `192.168.0.0/16`, `tokyo-spoke` `172.17.0.0/16`) with DNS support/hostnames enabled, private subnets in the first available AZ per region, and route tables (`singapore_vpcs.tf`, `tokyo_vpcs.tf`).
2. **Peering & Route Propagation:** Establishes intra-region peering (`singapore_spoke` ↔ `singapore_hub`, `tokyo_spoke` ↔ `tokyo_hub`) and cross-region peering (`tokyo_spoke` ↔ `singapore_hub` with explicit accepter resource) and adds route table entries (`peering.tf`).
3. **IAM & Interface VPC Endpoints:** Attaches `AmazonSSMManagedInstanceCore` to EC2 instance profiles and creates Interface VPC Endpoints (`s3`, `ssm`, `ssmmessages`, `ec2messages` in Singapore Hub; `ssm`, `ssmmessages`, `ec2messages` in Tokyo Hub) with `private_dns_enabled = false` (`s3_interface_endpoint.tf`, `session_manager_singapore.tf`, `session_manager_tokyo.tf`).
4. **Route 53 Private Hosted Zones:** Creates PHZs (`s3.<region>.amazonaws.com`, `ssm.<region>.amazonaws.com`, `ssmmessages.<region>.amazonaws.com`, `ec2messages.<region>.amazonaws.com`) with Alias `A` records pointing to the interface endpoints and associates them with the target VPCs (`phz_rotue53.tf`).
5. **Security Groups & EC2 Bootstrap:** Applies SG rules allowing HTTPS (`TCP/443`) to endpoints and launches private Ubuntu EC2 instances whose `user_data` downloads `amazon-ssm-agent.deb` from `s3.ap-southeast-1.amazonaws.com` via PrivateLink, installs it via `dpkg`, and starts `amazon-ssm-agent` (`security_group.tf`, `singapore_private_instances.tf`, `tokyo_private_instances.tf`).

---

## Step-by-Step Deployment / တည်ဆောက်ပုံ အဆင့်ဆင့်

### Step 1 — Verify Terraform & AWS Credentials / AWS Credential နှင့် Terraform စစ်ဆေးခြင်း
```bash
terraform version
aws sts get-caller-identity --region ap-southeast-1
aws sts get-caller-identity --region ap-northeast-1
```

### Step 2 — Initialize, Format & Validate / စတင်ပြင်ဆင်ခြင်းနှင့် စစ်ဆေးခြင်း
```bash
terraform init
terraform fmt -check
terraform validate
```

### Step 3 — Plan & Apply Infrastructure / အစီအစဉ်ကြည့်ခြင်းနှင့် တည်ဆောက်ခြင်း
```bash
terraform plan -out=tfplan
terraform apply tfplan
```

### Step 4 — Inspect Outputs / Output များ ပြန်ကြည့်ခြင်း
```bash
terraform output
terraform output -json singapore_spoke_private_instance
terraform output -json tokyo_spoke_private_instance
```

### Step 5 — Destroy Lab Resources / ဖျက်သိမ်းခြင်း
```bash
terraform destroy
```

---

## Connecting via SSM Session Manager & Verification Commands / SSM Session Manager ဖြင့် ချိတ်ဆက်ခြင်းနှင့် စစ်ဆေးခြင်း Command များ

### 1. Start an SSM Session (AWS CLI) / Session Manager ဖြင့် Instance ထဲ ဝင်ခြင်း
*(Requires the Session Manager plugin installed on your local workstation.)*

```bash
# Connect to Singapore Spoke private instance
aws ssm start-session --region ap-southeast-1 --target i-(instance_id)

# Connect to Tokyo Spoke private instance
aws ssm start-session --region ap-northeast-1 --target i-(instance_id)
```
*(Or replace `$(...)` directly with the instance ID, e.g., `i-0123456789abcdef0`.)*

### 2. Check Managed Instance Status via AWS CLI / SSM Instance Connection Status စစ်ဆေးခြင်း
```bash
# Singapore instances managed by SSM
aws ssm describe-instance-information \
  --region ap-southeast-1 \
  --query "InstanceInformationList[].{InstanceId:InstanceId,PingStatus:PingStatus,PlatformName:PlatformName,IPAddress:IPAddress}" \
  --output table

# Tokyo instances managed by SSM
aws ssm describe-instance-information \
  --region ap-northeast-1 \
  --query "InstanceInformationList[].{InstanceId:InstanceId,PingStatus:PingStatus,PlatformName:PlatformName,IPAddress:IPAddress}" \
  --output table
```

### 3. Inside the EC2 Instance — Agent, Service, Network & DNS Checks / EC2 ထဲတွင် စစ်ဆေးရမည့် Command များ
Run these commands inside an active SSM session on the private instance:

```bash
# Check SSM Agent service status and recent logs
systemctl status amazon-ssm-agent --no-pager
journalctl -u amazon-ssm-agent -n 50 --no-pager

# Check user-data execution log
cat /var/log/cloud-init-output.log

# Check private IP and routing table
ip -br addr show
ip route show

# Verify DNS resolution for S3 and SSM endpoints (should resolve to private IPs)
dig +short s3.ap-southeast-1.amazonaws.com
dig +short ssm.ap-southeast-1.amazonaws.com
dig +short ssmmessages.ap-southeast-1.amazonaws.com
dig +short ec2messages.ap-southeast-1.amazonaws.com

# Verify HTTPS connectivity (port 443) to endpoint
curl -I --max-time 5 [https://s3.ap-southeast-1.amazonaws.com](https://s3.ap-southeast-1.amazonaws.com)
```

### 4. Inspect VPC Peering, Endpoints & Route 53 via AWS CLI / Peering, Endpoint နှင့် Route 53 စစ်ဆေးခြင်း
```bash
# List VPC peering connections
aws ec2 describe-vpc-peering-connections --region ap-southeast-1 --output table
aws ec2 describe-vpc-peering-connections --region ap-northeast-1 --output table

# List Interface VPC Endpoints
aws ec2 describe-vpc-endpoints --region ap-southeast-1 --output table
aws ec2 describe-vpc-endpoints --region ap-northeast-1 --output table

# List Route 53 Private Hosted Zones
aws route53 list-hosted-zones --query "HostedZones[?Config.PrivateZone==\`true\`].[Id,Name,ResourceRecordSetCount]" --output table
```

---

## Important Notes & Troubleshooting / သတိပြုရန် အချက်များနှင့် စစ်ဆေးရန်များ
- **CIDR Allocation:** `singapore-spoke` uses `172.16.0.0/16` (private subnet `172.16.1.0/24`) and `tokyo-spoke` now uses `172.17.0.0/16` (private subnet `172.17.1.0/24`), avoiding CIDR overlap across hub and spoke VPCs.
- **CIDR ခွဲဝေမှု:** `singapore-spoke` တွင် `172.16.0.0/16` (subnet `172.16.1.0/24`) နှင့် `tokyo-spoke` တွင် `172.17.0.0/16` (subnet `172.17.1.0/24`) ဟူ၍ သီးခြားခွဲခြားထားသဖြင့် CIDR ထပ်နေမှု မရှိတော့ပါ။
- **AMI Region Availability:** `singapore_private_instances.tf` and `tokyo_private_instances.tf` use region-specific AMI IDs (`ami-051d5285810ff5525` and `ami-00c860d2d7bc19aa8`); ensure both AMIs exist and are available in their respective regions (`ap-southeast-1` and `ap-northeast-1`).
- **Filename Consistency:** In your file list, `phz_rotue53.tf` vs `phz_route53.tf` has a minor spelling difference—keep the filename consistent across your working directory.