# Terraform AWS Fundamentals Lab

A hands-on learning project built resource-by-resource to practice core
Terraform syntax against real AWS infrastructure a VPC, subnet, internet
gateway, route table, security group, and a single EC2 web server.

This is a fundamentals exercise, not a production architecture. The goal
was to understand each resource, its required/optional arguments, and how
Terraform wires resources together via implicit dependencies before moving
on to more advanced topics like remote state, modules, and multi-tier infra.

## Architecture

<p align="center">
  <img src="docs/architecture.png" alt="Architecture Diagram" width="700">
</p>

A single public subnet inside a custom VPC. The route table sends all
outbound-facing traffic (`0.0.0.0/0`) to the Internet Gateway. The security
group controls what's allowed in  HTTP open to the world, SSH restricted to
a single trusted IP.

---

## Terraform Resources

| Concept | Where |
|---|---|
| VPC | `vpc.tf` |
| Internet Gateway attachment | `vpc.tf` |
| Public subnet + route table + association | `vpc.tf` |
| Security Group  least-privilege inbound rules | `security_groups.tf` |
| Dynamic AMI lookup | `ec2.tf` |
| EC2 startup automation via external script | `ec2.tf` + `install_httpd.sh` |
| Outputs for retrieving resource attributes | `outputs.tf` |
| Variables instead of hardcoded values	| `variables.tf` |
---

## Prerequisites

- Terraform >= 1.5
- AWS CLI configured (`aws configure`)
- AWS account with Free Tier available

---

## How to Run

```bash
git clone https://github.com/ravigoyal106/terraform-aws-fundamentals-lab.

cd terraform-aws-fundamentals-lab

# Find your own IPv4 address for the SSH rule
curl -4 ifconfig.me

terraform init
terraform plan -var="my_ip=<your-ip>/32"
terraform apply -var="my_ip=<your-ip>/32"
```

Once applied, copy the `instance_public_ip` output into a browser you
should see a simple page confirming the deploy.

### Destroy when done (avoid ongoing charges)

```bash
terraform destroy -var="my_ip=<your-ip>/32"
```

---

## SSH

- SSH access is restricted to a single IP via a
`my_ip` variable, passed in as `<your-ip>/32` at apply time never
hardcoded, never open to the world.

```hcl
variable "my_ip" {
  description = "Trusted IP for SSH access, in CIDR notation"
  type        = string
}
```

**Known limitation:** if your IP is dynamic (changes over time via your
ISP), you'll need to re-run `curl ifconfig.me` and re-apply with the new
value. A cleaner long-term fix would be replacing SSH entirely with AWS
Systems Manager Session Manager noted as a possible next step below.

---

## Cost Notes

Everything here is **Free Tier eligible**  `t3.micro`, VPC, IGW, subnet,
route table, and security group all carry no cost. No NAT Gateway, no RDS,
no Load Balancer intentionally left out to avoid any surprise charges.

---

## AWS Infra

<details>
<summary><b>Terraform apply output</b></summary>
<br>

![Apply Success](docs/screenshots/01-apply-success.png)

</details>

<details>
<summary><b>AWS Console  VPC</b></summary>
<br>

![VPC Console](docs/screenshots/02-vpc-console.png)

</details>

<details>
<summary><b>AWS Console  Subnet</b></summary>
<br>

![Subnet Console](docs/screenshots/03-subnet-console.png)

</details>

<details>
<summary><b>AWS Console  Route Table</b></summary>
<br>

![Route Table](docs/screenshots/04-route-table.png)

</details>

<details>
<summary><b>AWS Console  Security Group</b></summary>
<br>

![Security Group](docs/screenshots/05-security-group.png)

</details>

<details>
<summary><b>AWS Console  EC2 Instance</b></summary>
<br>

![EC2 Instance](docs/screenshots/06-ec2-instance.png)

</details>

<details>
<summary><b>Browser  live web page output</b></summary>
<br>

![Browser Output](docs/screenshots/07-browser-output.png)

</details>

<details>
<summary><b>Terraform destroy  clean teardown</b></summary>
<br>

![Destroy Complete](docs/screenshots/08-destroy-complete.png)

</details>

---

## What I'd Do Differently at Production Scale

Being upfront about this project's limits, on purpose:

- **No remote state**  state is currently local, a real team setup needs S3 + DynamoDB for shared state and locking (next on my learning list).
- **No IAM role on the instance**  left out intentionally to keep this lab focused on networking a production instance would assume a role instead of relying on default permissions.
- **SSH-based access**  production environments increasingly prefer
AWS Systems Manager Session Manager over open SSH ports entirely.
- **Single AZ, no redundancy**  fine for a learning lab, not for anything
that needs to stay up.
- **No modules**  resources are flat, one-off block reusable modules are the next step once the fundamentals are solid.

---

## Next Steps in My Learning Path

- [ ] Remote state with S3 + DynamoDB locking
- [ ] Terraform modules (reusable VPC/EC2 building blocks)
- [ ] Private subnet + RDS (true multi-tier design)
- [ ] Replace SSH with SSM Session Manager
- [ ] Multi-environment setup (dev/prod) via `.tfvars`

---