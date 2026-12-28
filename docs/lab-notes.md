# Lab notes

## AWS and infrastructure

### What is EC2?

EC2 (Elastic Compute Cloud) is a virtual server in AWS used to run applications — just like a physical computer, but hosted in the cloud.

### What is a VPC?

A Virtual Private Cloud (VPC) is an isolated network in AWS for resources such as subnets and EC2 instances.

### What is a subnet, and why does EC2 need one?

A subnet defines the network location of an instance inside a VPC, and its route table determines whether it has a direct route to an internet gateway. EC2 needs a subnet so AWS knows where to place it on the network.

### What is an Internet Gateway?

It allows communication between resources inside a VPC and the internet.

### What is a Route Table?

It controls traffic flow inside a VPC and decides where network traffic should go.

### What's the difference between an AMI and an Instance Type?

- **AMI (Amazon Machine Image)** — the template used to launch an EC2 instance (the operating system image)
- **Instance Type** — defines the hardware resources, like CPU, RAM, and performance level

### What is a Key Pair, and why is it needed?

A Key Pair is a private/public key used for SSH authentication into EC2, allowing you to securely log in without a password.

## Security Groups & Networking

### What is a Security Group?

A virtual firewall that controls inbound and outbound traffic to an instance.

### Why do we still need a Security Group if we already have a VPC and Subnet?

Each layer plays a different role:
- **VPC** → network boundary
- **Subnet** → placement zone
- **Security Group** → traffic control (who can enter, on which port)

The Security Group is the final access layer before the instance.

### What are ports 22, 80, and 443 used for?

- **22 (SSH)** — remote access to manage the server securely
- **80 (HTTP)** — normal web browsing traffic
- **443 (HTTPS)** — encrypted web traffic. This HTTP lab does not use port 443.

### Why is outbound traffic usually left open?

Because servers need to:
- download updates
- install packages
- access external APIs

## Terraform Concepts

### What is Terraform, and why use it over manual AWS setup?

Terraform is a tool for defining and managing infrastructure as code. Compared to manual setup, it provides:
- repeatability
- automation
- version control
- consistency across environments

### Why is Terraform syntax split into many blocks?

Because Terraform is declarative — each block represents one resource, each resource has its own configuration, and dependencies are resolved automatically.

### Why did `terraform init` take time or sometimes hang?

Usually due to provider plugin downloads (the AWS SDK for Terraform), slow network latency, or a first-time plugin install.

### Why do we add `.terraform/` to `.gitignore`?

Because it contains downloaded provider plugins and large cached binaries (sometimes hundreds of MB) that GitHub will reject and that should never be committed.

## Troubleshooting

### Terraform cannot find credentials during cleanup

Check the active AWS identity and refresh the session for the original account. Run destroy from the same Terraform directory with the original state. If the state is missing, check the AWS console before doing anything else. An empty state does not prove the resources are gone.

### The instance is running but SSH fails

Check the public IP against the current Terraform output. Check that the controller's outbound IPv4 address still matches the SSH rule and that the private key matches the registered public key. Verify host fingerprints through a trusted channel before accepting a new one.

### Ansible connects but the browser times out

Ansible uses SSH. The browser uses HTTP. Check the Nginx service and the local HTTP check separately from the public IPv4 address, route and port 80 rule. Use an explicit http:// URL.

### Why are there no AWS CLI files here?

I ran into an AWS CLI installation issue in Codespaces. Install the CLI separately if needed. Terraform downloads its own provider during init. A large provider binary once caused a Git push to fail, so the download directory is ignored and the dependency lock file stays in Git.

### What does a second playbook run tell me?

Ansible checks whether Nginx is installed, running and enabled. A second run should leave an already configured service alone. Refreshing an expired package cache can still count as a change.
