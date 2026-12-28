# Offline plan tests. No AWS credentials, key pair or real resources required.
mock_provider "aws" {
  mock_data "aws_ami" {
    defaults = {
      id = "ami-0123456789abcdef0"
    }
  }
}

variables {
  ssh_cidr = "192.0.2.1/32"
  # The mock never registers this placeholder file with AWS.
  public_key_path = "tests/mock-key.txt"
}

run "network_and_access" {
  command = plan

  assert {
    condition     = aws_subnet.public.map_public_ip_on_launch && !aws_subnet.private.map_public_ip_on_launch
    error_message = "Only the public subnet should assign public IPs."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.allow_ssh.cidr_ipv4 == var.ssh_cidr && aws_vpc_security_group_ingress_rule.allow_ssh.from_port == 22 && aws_vpc_security_group_ingress_rule.allow_ssh.to_port == 22
    error_message = "SSH must be limited to the configured controller address on port 22."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.allow_http.from_port == 80 && aws_vpc_security_group_ingress_rule.allow_http.to_port == 80 && aws_vpc_security_group_ingress_rule.allow_http.cidr_ipv4 == "0.0.0.0/0"
    error_message = "The demo page should be publicly accessible on port 80."
  }
}

run "reject_unrestricted_ssh" {
  command = plan
  variables {
    ssh_cidr = "0.0.0.0/0"
  }
  expect_failures = [var.ssh_cidr]
}
