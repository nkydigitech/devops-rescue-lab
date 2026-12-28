# DevOps Rescue Lab

**AWS EC2 · Terraform · Ansible · Nginx**  
Nkechi Anna Ahanonye · June 2026

I wanted to see what it takes to go from an empty AWS network to a page I could open in my browser.

I used Terraform to create a VPC, two subnets and an Ubuntu EC2 instance. I then ran an Ansible playbook to install and start Nginx. When I opened the instance’s public IP address, I saw the default Nginx welcome page. I ran `terraform destroy` when I finished.

That was the scope of my original lab. This version makes it easier to repeat the exercise with your own IP address and key. It also adds a local HTTP check to the playbook and mock tests for Terraform.

## How it fits together

```mermaid
flowchart LR
  TF[Terraform] -->|provisions| VPC
  subgraph VPC[AWS VPC in us-east-1]
    IGW[Internet gateway] --- RT[Public route table]
    RT --- PUB[Public subnet]
    PUB --- EC2[Ubuntu 22.04 EC2 running Nginx]
    PRIV[Private subnet - unused]
  end
  A[Ansible controller] -->|SSH from one IPv4 address| EC2
  B[Browser] -->|HTTP on port 80| IGW
```

The private subnet has no workload. The site serves the Nginx welcome page over HTTP. There is no custom application or TLS configuration.

- [Infrastructure and network rules](terraform/main.tf)
- [Ansible playbook](ansible/install-nginx.yml)
- [Lab notes and troubleshooting](docs/lab-notes.md)

## Check the code without creating AWS resources

Use Bash, Terraform 1.7 or later and Ansible Core on Linux or macOS. Run from the repository root. Initialisation downloads the AWS provider. The tests use a mock provider and do not need AWS credentials.

```bash
terraform -chdir=terraform fmt -check -recursive
terraform -chdir=terraform init -backend=false -lockfile=readonly
terraform -chdir=terraform validate
terraform -chdir=terraform test
ansible-playbook -i ansible/inventory.example.ini ansible/install-nginx.yml --syntax-check
```

## Run the lab on AWS

**Cost warning:** EC2, storage, public IPv4 and data transfer can incur charges. Use a sandbox account and keep the same working directory and state until cleanup. The lab uses fixed resource names. Run one copy per account and region.

### 1. Prepare your inputs

Use an authenticated AWS session with permissions for the resources in [main.tf](terraform/main.tf). Check the account with `aws sts get-caller-identity` if you use the AWS CLI. Use an existing SSH key pair. Keep the private key outside the repository.

```bash
export LAB_KEY="$HOME/.ssh/id_rsa"
export TF_VAR_public_key_path="${LAB_KEY}.pub"
export TF_VAR_ssh_cidr="192.0.2.1/32"
```

Replace the example address with the public IPv4 address of the machine running Ansible, keeping the /32 suffix. Adjust LAB_KEY if necessary. The default instance type is t3.micro. Check its availability and price in us-east-1 first.

### 2. Review and provision

```bash
terraform -chdir=terraform init -lockfile=readonly
terraform -chdir=terraform plan -out=lab.tfplan
terraform -chdir=terraform apply lab.tfplan
```

### 3. Configure and check the server

Check the output IP against the EC2 console. Verify the SSH host key fingerprint against the instance console output before accepting it on first connection.

```bash
HOST_IP="$(terraform -chdir=terraform output -raw ec2_public_ip)"
printf '[web]\nnginx_lab ansible_host=%s ansible_user=ubuntu\n' "$HOST_IP" > ansible/inventory.ini
ssh -i "$LAB_KEY" "ubuntu@$HOST_IP" 'cloud-init status --wait'
ansible -i ansible/inventory.ini web --private-key "$LAB_KEY" -m ping
ansible-playbook -i ansible/inventory.ini ansible/install-nginx.yml --private-key "$LAB_KEY"
curl --fail --show-error "http://$HOST_IP/"
```

The playbook checks HTTP from inside the server. Open the same HTTP address in your browser to check the public route. The expected result is **Welcome to nginx!**

### 4. Clean up, even if configuration fails

```bash
terraform -chdir=terraform destroy
terraform -chdir=terraform state list
```

Review the destruction plan before confirming. Check that the state lists no remaining resources and verify termination in AWS. Keep credentials, state files and your generated inventory out of Git.
